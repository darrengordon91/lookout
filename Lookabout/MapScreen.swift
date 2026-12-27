import MapKit
import SwiftUI

struct MapScreen: View {
    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var world: World
    @EnvironmentObject private var around: Around
    @StateObject private var driver = MapDriver()
    @State private var card: Place?
    @State private var open: Place?
    @State private var satellite = false
    @State private var showHorizon = false
    @State private var searching = false
    @State private var spotting = false
    @State private var photo: Find?
    @State private var area: Area?
    @State private var centre: CLLocationCoordinate2D?
    @State private var height = 1_250_000.0
    @State private var placed = false
    @State private var barHeight: CGFloat = 76

    private var adventure: Adventure? { Adventures.find(journey.adventure) }
    /// Pick a mountain and the real ground comes up in 3D
    private var real: Bool { satellite || card?.category == .hill }

    var body: some View {
        GameMap(driver: driver, pins: pins, cleared: journey.cleared, misty: journey.misty, real: real, here: area?.id,
                trails: journey.trails, trailCount: journey.steps.count, target: journey.target?.coordinate, covered: barHeight + 96, picked: pick, moved: moved)
            .ignoresSafeArea()
            .grayscale(real ? 0 : 1).brightness(real ? 0 : -0.1).contrast(real ? 1 : 1.35)
            .overlay { MapColour(driver: driver).ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true) }
            .safeAreaInset(edge: .top) { header }
            .safeAreaInset(edge: .bottom) {
                Group {
                    if let card { placeCard(card) } else if let target = journey.target { followBar(target) } else { nextBar }
                }
                .padding(.horizontal, 14).padding(.bottom, 10)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { barHeight = $0 }
            }
            .overlay(alignment: .trailing) { tools }
            .overlay(alignment: .top) {
                if let news = journey.news {
                    Text(news).font(.headline).foregroundStyle(.white).padding(.horizontal, 18).padding(.vertical, 11).background(.black, in: Capsule())
                        .padding(.top, 128).transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.snappy, value: journey.news)
            .onReceive(location.$location) { if let latest = $0 { arrive(at: latest) } }
            .onChange(of: journey.adventure) { _, id in
                card = nil
                driver.follows = false
                if let picked = Adventures.find(id) { frame(picked) } else { nearby() }
            }
            .onAppear {
                if journey.welcomed { location.start() }
                if !placed, location.location == nil, let adventure { frame(adventure) }
            }
            .onChange(of: journey.welcomed) { _, done in if done { location.start() } }
            .onChange(of: journey.look, initial: true) { _, id in
                guard let id, let wanted = Areas.all.first(where: { $0.id == id }) else { return }
                placed = true
                driver.follows = false
                journey.look = nil
                driver.frame(wanted.shapes.flatMap { $0 })
            }
            .onChange(of: journey.show, initial: true) { _, spot in
                guard let spot else { return }
                journey.show = nil
                placed = true
                driver.follows = false
                card = nil
                // Let a change of adventure finish moving first
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { driver.fly(to: spot.coordinate, distance: 26_000) }
            }
            .sensoryFeedback(.success, trigger: journey.visited.count)
            .sensoryFeedback(.impact(weight: .light), trigger: journey.cleared.count)
            .sensoryFeedback(.selection, trigger: area?.id)
            .fullScreenCover(item: $open) { PlacePages(place: $0) }
            .sheet(isPresented: $searching) { SearchScreen(pick: goTo) { name, town in around.look(at: name, town); journey.adventure = nil; journey.show = around.spot } }
            .sheet(isPresented: $spotting) { SpotScreen() }
            .sheet(item: $photo) { FindScreen(find: $0) }
            .fullScreenCover(isPresented: $showHorizon) { HorizonScreen() }
    }

    // MARK: What is on the map

    /// The next one on the day out you picked, or the one you asked to be led to
    private var nextUp: Place? {
        if let target = journey.target { return target }
        guard let adventure, adventure.trip != nil else { return nil }
        return upNext(on: adventure)
    }

    /// In order for a day out. On a long road, the nearest one that you haven't gone past.
    private func upNext(on adventure: Adventure) -> Place? {
        let left = adventure.places.filter { journey.visited[$0.id] == nil }
        guard adventure.id == "trip-road", let spot = around.spot, spot.here else { return left.first }
        let near = left.sorted { spot.metres(to: $0.coordinate) < spot.metres(to: $1.coordinate) }
        return near.first { around.isAhead($0.coordinate) } ?? near.first
    }

    private var pins: [Pin] {
        let today = adventure
        let wanted = Set(today?.places.map(\.id) ?? [])
        var list = Region.places.compactMap { place -> Pin? in
            let saved = journey.saved.contains(place.id), visited = journey.visited[place.id] != nil
            if today != nil, !wanted.contains(place.id), !saved { return nil }
            return Pin(id: place.id, name: place.name, symbol: place.symbol, latitude: place.latitude, longitude: place.longitude,
                       kind: Hills.find(place.id) == nil ? .place : .hill, visited: visited, saved: saved,
                       hidden: journey.misty && !visited && !journey.isClear(place.coordinate), wanted: wanted.contains(place.id) || card?.id == place.id || journey.following == place.id,
                       next: place.id == nextUp?.id, stop: (today?.trip?.stops.firstIndex(of: place.id)).map { $0 + 1 })
        }
        list += Areas.all.map { Pin(id: "area-" + $0.id, name: $0.name, symbol: "", latitude: $0.label.latitude, longitude: $0.label.longitude, kind: .area(level: $0.level)) }
        list += journey.foundAt.compactMap { id, spot in
            guard spot.count == 2, let find = Finds.find(id), journey.photo(of: find) != nil else { return nil }
            return Pin(id: "photo-" + id, name: find.name, symbol: id, latitude: spot[0], longitude: spot[1], kind: .photo)
        }
        return list
    }

    private func pick(_ id: String) {
        driver.follows = false
        if id.hasPrefix("area-"), let item = Areas.all.first(where: { "area-" + $0.id == id }) {
            withAnimation(.snappy) { card = nil }
            driver.frame(item.shapes.flatMap { $0 })
        } else if id.hasPrefix("photo-") {
            photo = Finds.find(String(id.dropFirst(6)))
        } else if let place = Region.places.first(where: { $0.id == id }) {
            goTo(place)
        }
    }

    private func goTo(_ place: Place) {
        driver.follows = false
        placed = true
        let wasReal = real
        withAnimation(.snappy) { card = place }
        // Changing to the real ground stops any movement, so let that happen first
        DispatchQueue.main.asyncAfter(deadline: .now() + (wasReal == (satellite || place.category == .hill) ? 0 : 0.45)) {
        guard card?.id == place.id else { return }
        if place.category == .hill { driver.fly(to: place.coordinate, distance: 6000, pitch: 68, seconds: 1.8) } else { driver.fly(to: place.coordinate, distance: min(height, (place.reach ?? 0) > 400 ? 9000 : 4200)) }
        }
        Task { await world.loadGallery(place) }
    }

    /// Leaving a mountain takes you back up to see where you are
    private func close(_ place: Place) {
        withAnimation(.snappy) { card = nil }
        guard place.category == .hill, !satellite else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            guard card == nil else { return }
            if let adventure { frame(adventure) } else { driver.fly(to: place.coordinate, distance: 50_000) }
        }
    }

    // MARK: Where to look

    private func arrive(at latest: CLLocation) {
        if !placed {
            placed = true
            // A day out you left on at the other end of the country would hide everything here
            if let adventure, adventure.trip != nil, (adventure.metres(from: latest) ?? 0) > 60_000 { journey.adventure = nil }
            if let adventure { frame(adventure) } else { nearby() }
        }
        driver.follow(latest)
    }

    /// Close enough to see the ground round you, far enough to see the nearest few places
    private func nearby() {
        guard let here = location.location else {
            driver.frame(Areas.scotland.flatMap { $0.shapes.flatMap { $0 } })
            return
        }
        let far = Region.places.map { here.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) }.sorted()
        let third = far.count > 2 ? far[2] : 3000
        driver.fly(to: here.coordinate, distance: min(90_000, max(5000, third * 3.4)))
    }

    /// The day you picked. If you are near some of it, those come first.
    private func frame(_ adventure: Adventure) {
        var places = adventure.places
        if let here = location.location {
            func away(_ p: Place) -> Double { here.distance(from: CLLocation(latitude: p.latitude, longitude: p.longitude)) }
            let close = places.filter { away($0) < 60_000 }.sorted { away($0) < away($1) }.prefix(6)
            if !close.isEmpty { driver.frame([here.coordinate] + close.map(\.coordinate)); return }
            // None near enough for today, so show them from here rather than nothing
            if adventure.id == "shore" { nearby(); return }
        }
        if places.isEmpty { places = Region.assynt }
        driver.frame(places.map(\.coordinate))
    }

    private func moved(_ middle: CLLocationCoordinate2D, _ metres: Double, _ byFinger: Bool) {
        if byFinger { driver.follows = false; placed = true }
        centre = middle
        height = metres
        let found = (metres > 95_000 ? nil : Areas.assynt.first { $0.contains(middle) }) ?? Areas.scotland.first { $0.contains(middle) }
        if found?.id != area?.id { withAnimation(.snappy) { area = found } }
        if metres < 45_000, adventure == nil { Task { await world.loadNearby(middle, wide: false) } }
        if metres < 90_000, adventure == nil || adventure?.id == "shore" {
            Task { await world.loadBeaches(near: middle, metres: metres * 0.5) }
        }
    }

    // MARK: Around the map

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(height > 700_000 ? "Scotland" : area?.name ?? "Off the edge").font(.scaled(27, .bold)).lineLimit(1).minimumScaleFactor(0.6).contentTransition(.opacity)
                    Text(height > 700_000 || area == nil ? journey.cleared.count == 1 ? "1 patch clear" : "\(journey.cleared.count) patches clear" : journey.shareText(area?.id ?? "") ?? " ").font(.subheadline.weight(.medium)).foregroundStyle(Paper.quiet).monospacedDigit().contentTransition(.numericText())
                }
                Spacer()
                Button { searching = true } label: { Image(systemName: "magnifyingglass").font(.system(size: 18, weight: .semibold)).frame(width: 46, height: 46).background(Paper.mist, in: Circle()) }
                    .buttonStyle(.plain).accessibilityLabel("Search and save places")
            }
            .padding(.horizontal, 18)
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        chip("Everything", on: journey.adventure == nil) { journey.adventure = nil }
                        ForEach((adventure?.trip == nil ? [] : [adventure].compactMap { $0 }) + Adventures.all(for: journey.party)) { item in
                            chip(item.short, on: journey.adventure == item.id) { journey.adventure = journey.adventure == item.id ? nil : item.id }.id(item.id)
                        }
                    }
                    .padding(.horizontal, 18)
                }
                .onChange(of: journey.adventure, initial: true) { _, id in if let id { withAnimation { reader.scrollTo(id, anchor: .center) } } }
            }
        }
        .padding(.top, 4).padding(.bottom, 10)
        .background(.white)
        .overlay(alignment: .bottom) { Rectangle().fill(Paper.line).frame(height: 1) }
    }

    private func chip(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.snappy) { action() } } label: {
            Text(title).font(.subheadline.weight(.semibold)).padding(.horizontal, 15).frame(minHeight: 36)
                .foregroundStyle(on ? .white : .black)
                .background(on ? .black : Paper.mist, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var tools: some View {
        VStack(spacing: 12) {
            RoundButton(symbol: "camera", label: "I found something") { spotting = true }
            RoundButton(symbol: driver.follows ? "location.fill" : "location", label: "Where I am", on: driver.follows) {
                card = nil
                if driver.follows { driver.follows = false; nearby() } else if let here = location.location { driver.follows = true; driver.fly(to: here.coordinate, distance: 2600) } else { location.start(); nearby() }
            }
            Menu {
                Button { showHorizon = true } label: { Label("Name the hills with the camera", systemImage: "viewfinder") }
                Toggle(isOn: $satellite) { Label("Satellite", systemImage: "globe.europe.africa") }
                Toggle(isOn: $journey.misty) { Label("Mist", systemImage: "cloud.fog") }
                Toggle(isOn: $location.pocket) { Label("Keep clearing in my pocket", systemImage: "iphone") }
                Button { card = nil; driver.follows = false; driver.frame(Areas.scotland.flatMap { $0.shapes.flatMap { $0 } }) } label: { Label("See all of Scotland", systemImage: "map") }
            } label: {
                Image(systemName: "ellipsis").font(.system(size: 18, weight: .semibold)).foregroundStyle(.black).frame(width: 48, height: 48)
                    .background(.white, in: Circle()).shadow(color: .black.opacity(0.14), radius: 8, y: 2)
            }
            .accessibilityLabel("More")
        }
        .padding(.trailing, 14)
    }

    /// The nearest one still to do, and what it clears
    @ViewBuilder private var nextBar: some View {
        let left = (adventure?.places ?? Region.places).filter { journey.visited[$0.id] == nil }
        let from = (around.spot?.here == false ? around.spot.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude) } : location.location) ?? centre.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude) }
        let next = adventure?.trip != nil ? adventure.flatMap { upNext(on: $0) } : from.flatMap { here in left.min { here.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) < here.distance(from: CLLocation(latitude: $1.latitude, longitude: $1.longitude)) } } ?? left.first
        if let next {
            Button { goTo(next) } label: {
                HStack(spacing: 14) {
                    Image(systemName: next.symbol).font(.headline).foregroundStyle(.black).frame(width: 44, height: 44).background(Paper.gorse, in: Circle())
                    VStack(alignment: .leading, spacing: 1) {
                        Text(next.name).font(.headline).lineLimit(1)
                        Text([location.distanceText(to: next.coordinate), "Clears \(Int(next.sight / 1000)) km"].compactMap { $0 }.joined(separator: "  ")).font(.subheadline).opacity(0.8)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.headline).padding(.trailing, 8)
                }
                .foregroundStyle(.white).padding(9)
                .background(.black, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private func placeCard(_ place: Place) -> some View {
        let been = journey.visited[place.id] != nil
        return VStack(spacing: 12) {
            Button { open = place } label: {
                HStack(spacing: 14) {
                    PlacePhoto(url: world.photos(for: place).first?.url).frame(width: 88, height: 88)
                        .overlay { if world.photos(for: place).isEmpty { Image(systemName: place.symbol).font(.title2).foregroundStyle(Paper.quiet) } }
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(place.name).font(.title3.weight(.bold)).multilineTextAlignment(.leading)
                        Text([place.kind, location.distanceText(to: place.coordinate)].compactMap { $0 }.joined(separator: ", ")).font(.subheadline).foregroundStyle(Paper.quiet).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        Text(been ? "You've been here" : "Clears \(Int(place.sight / 1000)) km of map").font(.subheadline.weight(.semibold))
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.headline)
                }
                .contentShape(Rectangle())
            }
            HStack(spacing: 10) {
                let saved = journey.isSaved(place)
                action(saved ? "Saved" : "Save for later", saved ? "bookmark.fill" : "bookmark", on: saved) { withAnimation(.snappy) { journey.toggleSaved(place) } }
                action("Lead me there", "location.north", on: false) { withAnimation(.snappy) { journey.following = place.id; card = nil } }
            }
        }
        .buttonStyle(.plain)
        .padding(12)
        .background(.white, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.16), radius: 16, y: 6)
        .overlay(alignment: .topTrailing) {
            Button { close(place) } label: {
                Image(systemName: "xmark").font(.caption.weight(.bold)).foregroundStyle(.white).frame(width: 26, height: 26).background(.black, in: Circle()).frame(width: 44, height: 44)
            }
            .offset(x: 12, y: -14).accessibilityLabel("Close")
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func action(_ title: String, _ symbol: String, on: Bool, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            Label(title, systemImage: symbol).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(on ? .white : .black).background(on ? .black : Paper.mist, in: Capsule())
        }
    }

    private func followBar(_ place: Place) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "location.north.fill").font(.title3).foregroundStyle(Paper.gorse).rotationEffect(.degrees(location.relativeBearing(to: place.coordinate) ?? 0))
            VStack(alignment: .leading, spacing: 1) {
                Text(place.name).font(.headline)
                Text(location.distanceText(to: place.coordinate) ?? "Finding where you are").font(.subheadline).opacity(0.75)
            }
            Spacer()
            Button("Stop") { journey.following = nil }.font(.headline).frame(minHeight: 44)
        }
        .foregroundStyle(.white).padding(.horizontal, 20).padding(.vertical, 8)
        .background(.black, in: Capsule())
    }
}

struct ArrivedScreen: View {
    let place: Place
    @State private var telling = false
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @Environment(\.dismiss) private var dismiss

    /// What is left of the day out you are on
    private var stops: [Place] {
        guard let day = Adventures.find(journey.adventure), day.trip != nil, day.places.contains(where: { $0.id == place.id }) else { return [] }
        return day.places
    }
    private var after: Place? {
        let at = stops.firstIndex { $0.id == place.id } ?? 0
        return (stops.dropFirst(at + 1) + stops.prefix(at)).first { journey.visited[$0.id] == nil }
    }
    private var finished: Bool { !stops.isEmpty && after == nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Group { if let photo = world.photos(for: place).first { PlacePhoto(url: photo.url) } else { FromAbove(place: place) } }.frame(height: 230)
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("You're here").font(.headline).foregroundStyle(Paper.quiet)
                        Text(place.name).font(.scaled(36, .bold))
                        Text("The mist has gone for \(Int(place.sight / 1000)) km around.").font(.title3)
                    }
                    if finished, let trip = Adventures.find(journey.adventure) { Text("That's all of \(trip.title). It's in your log.").font(.title3.weight(.semibold)) }
                    FindsRow(finds: Finds.at(place.id), title: journey.party == .kids ? "Who finds one first?" : "Look for these")
                    if !place.story.isEmpty { Button { telling = true } label: { Label("Start the story", systemImage: "play.fill") }.buttonStyle(GoButton()) }
                    if let after { Button { journey.following = after.id; journey.tab = .map; dismiss() } label: { Label("Next: \(after.name)", systemImage: "location.north") }.buttonStyle(QuietButton()) }
                    Button("Go and look") { dismiss() }.buttonStyle(QuietButton())
                }
                .padding(.horizontal, 20)
            }
        }
        .fullScreenCover(isPresented: $telling) { TellScreen(place: place, pages: place.story) { _ in } }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

/// White until you have stood there, then black.
struct PlacePin: View {
    let place: Place
    let visited: Bool
    let selected: Bool

    var body: some View {
        Image(systemName: place.symbol).font(.system(size: 15, weight: .semibold))
            .foregroundStyle(visited != selected ? .white : .black)
            .frame(width: 36, height: 36)
            .background(visited != selected ? .black : .white, in: Circle())
            .overlay(Circle().stroke(visited != selected ? .white : .black, lineWidth: 1.5))
            .accessibilityLabel(place.name)
    }
}
