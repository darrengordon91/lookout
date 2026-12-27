import CoreLocation
import MapKit
import SwiftUI

/// The part of the country the app is thinking about: where you are, or somewhere you looked up.
struct Whereabouts: Equatable {
    var name: String
    var latitude: Double
    var longitude: Double
    /// False when you looked it up
    var here: Bool
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
    func metres(to c: CLLocationCoordinate2D) -> Double { CLLocation(latitude: latitude, longitude: longitude).distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude)) }
}

/// Follows you in steps of a mile or so, so that pages don't shuffle while you read them.
final class Around: ObservableObject {
    @Published private(set) var spot: Whereabouts?
    /// Which way you are travelling, while you are in a car or on a train
    @Published private(set) var travelling: Double?
    /// Where you said you are off to
    @Published private(set) var going: Whereabouts?
    /// The road there, a point about every 2 km
    @Published private(set) var route: [CLLocationCoordinate2D] = []
    /// The best of what is along it, in the order you'll reach them
    @Published private(set) var stops: [Place] = []
    private var planning = false
    private var latest: CLLocation?
    private var asked: CLLocation?
    private let geocoder = CLGeocoder()

    func moved(to location: CLLocation) {
        latest = location
        if location.speed > 9, location.course >= 0 {
            let turn = travelling.map { abs(Self.turn($0, location.course)) } ?? 360
            if turn > 35 { travelling = location.course }
        } else if location.speed >= 0, location.speed < 2, travelling != nil, let spot, spot.here, spot.metres(to: location.coordinate) < 400 {
            travelling = nil
        }
        guard spot?.here ?? true else { return }
        if let asked, asked.distance(from: location) < 1800 { return }
        settle(location)
        if let going, going.metres(to: location.coordinate) < 2500 { stopGoing() } else if going != nil, offRoad(location.coordinate) { Task { await plan() } }
    }

    // MARK: Going somewhere

    func go(to name: String, _ c: CLLocationCoordinate2D) {
        going = Whereabouts(name: name, latitude: c.latitude, longitude: c.longitude, here: false)
        route = []
        stops = []
        Task { await plan() }
    }

    func stopGoing() { going = nil; route = []; stops = [] }

    private func offRoad(_ c: CLLocationCoordinate2D) -> Bool {
        guard !route.isEmpty else { return true }
        let here = MKMapPoint(c)
        return !route.contains { MKMapPoint($0).distance(to: here) < 8000 }
    }

    @MainActor private func plan() async {
        guard let going, let spot, !planning else { return }
        planning = true
        defer { planning = false }
        let start = CLLocationCoordinate2D(latitude: (spot.latitude * 100).rounded() / 100, longitude: (spot.longitude * 100).rounded() / 100)
        let ask = MKDirections.Request()
        ask.source = MKMapItem(placemark: MKPlacemark(coordinate: start))
        ask.destination = MKMapItem(placemark: MKPlacemark(coordinate: going.coordinate))
        ask.transportType = .automobile
        var line = [MKMapPoint(start), MKMapPoint(going.coordinate)]
        if let road = try? await MKDirections(request: ask).calculate().routes.first?.polyline {
            line = Array(UnsafeBufferPointer(start: road.points(), count: road.pointCount))
        }
        guard self.going == going else { return }
        var points: [CLLocationCoordinate2D] = []
        for (a, b) in zip(line, line.dropFirst()) {
            let pieces = max(1, Int(a.distance(to: b) / 2000))
            for i in 0..<pieces {
                let t = Double(i) / Double(pieces), p = MKMapPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                if let last = points.last, MKMapPoint(last).distance(to: p) < 1800 { continue }
                points.append(p.coordinate)
            }
        }
        points.append(going.coordinate)
        route = points
    }

    /// The best place in each stretch of the road ahead, close enough to turn off for
    func pickStops(from places: [Place], done: Set<String>) {
        guard let spot, route.count > 1 else { if !stops.isEmpty { stops = [] }; return }
        let road = route.map(MKMapPoint.init), scale = MKMetersPerMapPointAtLatitude(spot.latitude)
        func closest(_ p: MKMapPoint) -> (index: Int, metres: Double) {
            var best = (index: 0, metres: Double.infinity)
            for (i, q) in road.enumerated() { let d = hypot(q.x - p.x, q.y - p.y) * scale; if d < best.metres { best = (i, d) } }
            return best
        }
        let from = closest(MKMapPoint(spot.coordinate)).index
        let stretch = max(5, (road.count - from) / 14 + 1)
        var best: [Int: (place: Place, index: Int, score: Double)] = [:]
        for place in places where !done.contains(place.id) {
            let near = closest(MKMapPoint(place.coordinate))
            guard near.metres < 6000, near.index > from || near.index == road.count - 1 else { continue }
            let score = place.worth - near.metres / 5000, slot = (near.index - from) / stretch
            if score > best[slot]?.score ?? -1 { best[slot] = (place, near.index, score) }
        }
        let picked = best.values.sorted { $0.index < $1.index }.map(\.place)
        if picked.map(\.id) != stops.map(\.id) { stops = picked }
    }

    /// Somewhere else, to see what is there before you go
    func look(at name: String, _ c: CLLocationCoordinate2D) { spot = Whereabouts(name: name, latitude: c.latitude, longitude: c.longitude, here: false) }

    func comeBack() {
        spot = nil
        if let latest { settle(latest) }
    }

    private func settle(_ location: CLLocation) {
        asked = location
        let c = location.coordinate
        spot = Whereabouts(name: spot?.name ?? "Round here", latitude: c.latitude, longitude: c.longitude, here: true)
        geocoder.cancelGeocode()
        // To the nearest kilometre is plenty to get the name of a town
        let rough = CLLocation(latitude: (c.latitude * 100).rounded() / 100, longitude: (c.longitude * 100).rounded() / 100)
        geocoder.reverseGeocodeLocation(rough) { [weak self] marks, _ in
            guard let mark = marks?.first, let name = mark.locality ?? mark.subLocality ?? mark.subAdministrativeArea ?? mark.name else { return }
            DispatchQueue.main.async { if self?.spot?.here == true { self?.spot?.name = name } }
        }
    }

    static func turn(_ a: Double, _ b: Double) -> Double { (b - a + 540).truncatingRemainder(dividingBy: 360) - 180 }

    /// In front of you, if you are on the move
    func isAhead(_ c: CLLocationCoordinate2D) -> Bool {
        guard let travelling, let spot, spot.here else { return true }
        return abs(Self.turn(travelling, HorizonModel.bearing(spot.coordinate, c) * 180 / .pi)) < 70
    }

    /// Is there sea within six miles or so?
    var coastal: Bool {
        guard let spot else { return false }
        return stride(from: 0.0, to: 360, by: 45).contains { angle in
            let up = cos(angle * .pi / 180) * 0.09, across = sin(angle * .pi / 180) * 0.16
            let point = CLLocationCoordinate2D(latitude: spot.latitude + up, longitude: spot.longitude + across)
            return point.latitude > 55.1 && !Areas.scotland.contains { $0.contains(point) }
        }
    }
}

/// A place that Wikipedia has a page about, found by where it is.
struct Near: Codable, Hashable {
    var title: String
    var line: String
    var category: String
    var symbol: String
    /// Best first
    var worth: Int

    private static let sorts: [(words: [String], category: Category, symbol: String, worth: Int)] = [
        (["castle", "fortress", "tower house", "fortification"], .castle, "crown", 9),
        (["waterfall", "falls"], .wild, "drop", 9),
        (["broch", "stone circle", "standing stone", "cairn", "hillfort", "hill fort", "fort", "souterrain", "archaeological", "pictish", "roman", "prehistoric", "henge", "tomb", "barrow", "crannog"], .built, "circle.dashed", 8),
        (["abbey", "priory", "cathedral", "palace", "ruin", "ruined"], .built, "building.columns", 8),
        (["lighthouse"], .built, "light.beacon.max", 8),
        (["museum", "visitor", "observatory", "gallery", "theatre"], .built, "building.columns", 7),
        (["cave", "gorge", "nature reserve", "rock formation", "sea stack", "forest", "woodland", "wood", "tree"], .wild, "leaf", 7),
        (["garden", "arboretum", "park"], .flower, "camera.macro", 7),
        (["beach"], .beach, "beach.umbrella", 7),
        (["viaduct", "bridge", "aqueduct", "canal", "tunnel"], .built, "tram", 6),
        (["monument", "memorial", "statue", "sculpture", "historic", "watermill", "windmill", "ship"], .built, "building.columns", 6),
        (["battle"], .built, "flag", 6),
        (["mountain", "hill", "peak", "munro", "corbett", "graham", "marilyn"], .wild, "mountain.2", 5),
        (["island"], .wild, "water.waves", 5),
        (["loch", "lake", "lochan"], .wild, "water.waves", 4),
        (["church", "chapel", "kirk"], .built, "building.columns", 3)
    ]
    private static let leaveOut = ["murder", "disaster", "massacre", "bombing", "accident", "crash", "prison", "shooting", "killing", "attack", "station", "school", "football", "shinty", "rugby", "stadium", "sports", "constituency", "golf", "hospital", "airport", "airfield", "company", "country house", "hotel", "business", "retail", "railway line", "former county", "political", "power station", "wind farm", "motorway", "road in", "list of", "clan", "surname"]

    /// Nil for anything you wouldn't stop the car for
    init?(title: String, line: String) {
        let whole = " " + (title + " " + line).lowercased() + " "
        guard !Self.leaveOut.contains(where: { whole.contains($0) }) else { return nil }
        // "Ruined castle in a village" is a castle. "Village with a castle" is not.
        var head = line.lowercased()
        for cut in [" in ", " near ", " on ", " at ", " by ", " with ", " to ", ","] { if let end = head.range(of: cut) { head = String(head[..<end.lowerBound]) } }
        let words = head.isEmpty ? title.lowercased() : head
        guard !["village", "hamlet", "town", "city", "parish", "settlement", "suburb", "area", "river", "people"].contains(where: { words.split(separator: " ").contains(Substring($0)) }) else { return nil }
        func has(_ text: String, _ word: String) -> Bool { (" " + text + " ").contains(" " + word + " ") || (" " + text + " ").contains(" " + word + "s ") }
        guard let sort = Self.sorts.first(where: { $0.words.contains { has(words, $0) } }) else { return nil }
        self.title = title
        self.line = line
        category = sort.category.rawValue
        symbol = sort.symbol
        worth = sort.worth
    }
}

extension Place {
    init?(near: Near, entry: World.Entry) {
        guard let category = Category(rawValue: near.category), entry.latitude != 0 else { return nil }
        var name = near.title
        if let end = name.range(of: ", ") { name = String(name[..<end.lowerBound]) }
        if let end = name.range(of: " (") { name = String(name[..<end.lowerBound]) }
        let line = near.line.replacingOccurrences(of: ", Scotland, UK", with: "").replacingOccurrences(of: ", Scotland", with: "").replacingOccurrences(of: " in Scotland", with: "")
        self.init(
            id: "near-" + near.title, category: category, name: name, kind: line.isEmpty ? category.rawValue : line, symbol: near.symbol,
            latitude: entry.latitude, longitude: entry.longitude, gridRef: "", intro: entry.intro, facts: [], model: nil,
            sources: entry.page.map { [Source(title: "Wikipedia: " + near.title + " (CC BY-SA 4.0)", url: $0.absoluteString)] } ?? [],
            wiki: near.title, photoRadius: 200, story: [], reach: 70)
    }

    var isNear: Bool { id.hasPrefix("near-") }
    /// Ours first, then castles and gardens, then what Wikipedia has
    var worth: Double {
        if Region.localIDs.contains(id) { return 3 }
        if isNear { return category == .castle || symbol == "drop" ? 1.6 : symbol == "water.waves" || symbol == "mountain.2" ? 0.7 : 1.2 }
        return category == .beach ? 1.2 : 2
    }
}

/// Where you are, in the words you'd use, with a way to look somewhere else.
struct SpotHeader: View {
    let search: () -> Void
    let choose: () -> Void
    @EnvironmentObject private var around: Around
    @EnvironmentObject private var location: LocationModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    if let spot = around.spot {
                        Text(!spot.here ? "Having a look at" : around.travelling == nil ? "You're near" : "On the road near").font(.headline).foregroundStyle(Paper.quiet)
                        Text(spot.name).font(.scaled(40, .bold)).lineLimit(2).minimumScaleFactor(0.6).contentTransition(.opacity)
                    } else {
                        Text("Where to today?").font(.scaled(40, .bold))
                    }
                }
                Spacer(minLength: 0)
                Button(action: search) { Image(systemName: "magnifyingglass").font(.system(size: 20, weight: .semibold)).foregroundStyle(.black).frame(width: 52, height: 52).background(Paper.mist, in: Circle()) }
                    .buttonStyle(.plain).accessibilityLabel("Look up a town or a place")
            }
            if around.spot != nil {
                if let going = around.going {
                    HStack(spacing: 0) {
                        Button(action: choose) { Label("Going to \(going.name)", systemImage: "road.lanes").font(.headline).lineLimit(1).frame(maxWidth: .infinity, minHeight: 50, alignment: .leading).padding(.leading, 18).contentShape(Rectangle()) }.buttonStyle(.plain)
                        Button { withAnimation(.snappy) { around.stopGoing() } } label: { Image(systemName: "xmark").font(.headline).frame(width: 52, height: 50).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityLabel("Not going there now")
                    }
                    .foregroundStyle(.black).background(Paper.gorse, in: Capsule())
                } else {
                    Button(action: choose) { Label("Where are you going?", systemImage: "road.lanes").font(.headline).foregroundStyle(.black).frame(maxWidth: .infinity, minHeight: 50, alignment: .leading).padding(.horizontal, 18).background(Paper.mist, in: Capsule()).contentShape(Capsule()) }.buttonStyle(.plain)
                }
            }
            if around.spot?.here == false {
                Button { withAnimation(.snappy) { around.comeBack() } } label: { Label(location.location == nil ? "Clear" : "Back to where I am", systemImage: "location.fill").font(.subheadline.weight(.semibold)).foregroundStyle(.black).padding(.horizontal, 16).frame(minHeight: 44).background(.white, in: Capsule()).overlay(Capsule().stroke(.black, lineWidth: 1.5)) }
                    .buttonStyle(.plain)
            } else if around.spot == nil {
                HStack(spacing: 10) {
                    Button("Look up a town", action: search).buttonStyle(GoButton())
                    if location.status == .denied {
                        Button("Use where I am") { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }.buttonStyle(QuietButton())
                    }
                }
            }
        }
    }
}

/// Places in front of you while you are on the move, or round about when you are not.
struct AroundRow: View {
    /// What is along the road, rather than what is near
    var onTheWay = false
    let open: (Place) -> Void
    @EnvironmentObject private var around: Around
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey

    private var moving: Bool { around.travelling != nil && around.spot?.here == true }

    private var list: [Place] {
        if onTheWay { return around.stops }
        // Nowhere to start from, so a few of the best from all over
        guard let spot = around.spot else {
            return ["castle-Eilean Donan", "clava", "castle-Edinburgh Castle", "riverness", "castle-Dunnottar Castle", "siccar", "castle-Stirling Castle", "corrieshalloch", "forthbridge", "castle-Culzean Castle"].compactMap { id in Region.known.first { $0.id == id } }
        }
        let reach = moving ? 60_000.0 : 25_000.0
        let near = Region.places.map { (place: $0, far: spot.metres(to: $0.coordinate)) }.filter { $0.far < reach && (!moving || $0.far > 700 && around.isAhead($0.place.coordinate)) }
        // Going past, a good story twenty miles on beats the next hill
        func pull(_ place: Place) -> Double { moving ? place.worth * place.worth : place.worth }
        let picked = near.sorted { ($0.far + 1500) / pull($0.place) < ($1.far + 1500) / pull($1.place) }.prefix(moving ? 10 : 14)
        // In the order you will come to them
        return (moving ? Array(picked).sorted { $0.far < $1.far } : Array(picked)).map(\.place)
    }

    var body: some View {
        let list = list
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Heading(onTheWay ? "On the way to \(around.going?.name ?? "there")" : around.spot == nil ? "All over Scotland" : moving ? "Coming up" : "Round here")
                Spacer()
                if around.spot != nil, !list.isEmpty {
                    Button { journey.adventure = nil; journey.show = around.spot; journey.tab = .map } label: { Label("Map", systemImage: "map").font(.headline).foregroundStyle(.black).frame(minHeight: 44) }.buttonStyle(.plain)
                }
            }
            if list.isEmpty {
                Text(world.searching || (onTheWay && around.route.isEmpty) ? "Having a look." : "Nothing we know about yet. It looks up more when you have signal.").font(.title3).foregroundStyle(Paper.quiet)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 12) { ForEach(list) { place in Button { open(place) } label: { card(place) }.buttonStyle(.plain) } }
                }
                .frame(height: 290).scrollClipDisabled()
            }
        }
    }

    private func card(_ place: Place) -> some View {
        let far = around.spot.map { $0.metres(to: place.coordinate) }
        let words = far.map { $0 < 1000 ? "Right here" : "\(Int(($0 / 1000).rounded())) km" }
        return Group { if let photo = world.photos(for: place).first { PlacePhoto(url: photo.url) } else { FromAbove(place: place) } }
            .frame(width: 236, height: 290)
            .overlay { LinearGradient(colors: [.clear, .black.opacity(0.88)], startPoint: UnitPoint(x: 0.5, y: 0.3), endPoint: .bottom) }
            .overlay(alignment: .topTrailing) { if journey.visited[place.id] != nil { FoundTick().padding(14) } }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(place.name).font(.scaled(23, .bold)).lineLimit(3).minimumScaleFactor(0.8)
                    Text(place.kind).font(.subheadline).opacity(0.9).lineLimit(2)
                    if let words { Text(words).font(.subheadline.weight(.semibold)) }
                }
                .multilineTextAlignment(.leading).foregroundStyle(.white).padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)).contentShape(Rectangle())
            .task { if place.wiki == nil { await world.loadGallery(place) } }
    }
}
