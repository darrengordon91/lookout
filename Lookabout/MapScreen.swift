import MapKit
import SwiftUI

struct MapScreen: View {
    enum Zoom { case country, region, close }

    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var world: World
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var camera: MapCameraPosition = .camera(MapScreen.opening)
    @State private var selection: String?
    @State private var card: Place?
    @State private var open: Place?
    @State private var satellite = false
    @State private var showHorizon = false
    @State private var flying = false
    @State private var landed: Place?
    @State private var zoom = Zoom.region
    @State private var area: Area?

    private static let opening = MapCamera(centerCoordinate: CLLocationCoordinate2D(latitude: 58.135, longitude: -5.13), distance: 82000, heading: 0, pitch: 35)

    var body: some View {
        Map(position: $camera, selection: $selection) {
            outlines
            trails
            places
            UserAnnotation()
        }
        .mapStyle(real ? .imagery(elevation: .realistic) : .standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .excludingAll))
        .mapControlVisibility(.hidden)
        .grayscale(real ? 0 : 1)
        .onMapCameraChange(frequency: .onEnd) { moved($0.camera) }
        .safeAreaInset(edge: .top) { header }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                if let card { placeCard(card) } else if let target = journey.target { followBar(target) } else if let adventure { questBar(adventure) } else if zoom != .country { flightButton }
            }
            .padding(.horizontal, 14).padding(.bottom, 10)
        }
        .overlay(alignment: .trailing) { tools }
        .onChange(of: selection) { _, id in select(id) }
        .onReceive(location.$location) { if let latest = $0 { journey.moved(to: latest) } }
        .onAppear {
            location.start()
            if area == nil, let adventure { camera = Self.all(of: adventure) }
        }
        .onChange(of: journey.adventure) { _, id in
            card = nil
            if let picked = Adventures.find(id) { withAnimation(.easeInOut(duration: 1.6)) { camera = Self.all(of: picked) } } else { home() }
        }
        .task { await world.load() }
        .sensoryFeedback(.success, trigger: journey.visited.count)
        .sensoryFeedback(.selection, trigger: area?.id)
        .fullScreenCover(item: $open) { PlacePages(place: $0) }
        .sheet(item: $journey.arrived) { ArrivedScreen(place: $0) }
        .fullScreenCover(isPresented: $showHorizon) { HorizonScreen() }
        .fullScreenCover(isPresented: $flying, onDismiss: { open = landed; landed = nil }) { FlightScreen { landed = $0 } }
    }

    // MARK: On the map

    @MapContentBuilder private var outlines: some MapContent {
        ForEach(zoom == .country ? Areas.scotland : Areas.assynt) { item in
            let here = item.id == area?.id
            ForEach(Array(item.shapes.enumerated()), id: \.offset) { _, shape in
                MapPolygon(coordinates: shape)
                    .foregroundStyle(ink.opacity(here || zoom == .close ? 0 : 0.09))
                    .stroke(ink.opacity(here ? 1 : 0.55), lineWidth: here ? 3 : 1.2)
            }
            if zoom != .close, journey.adventure == nil, !(here && zoom == .region) {
                Annotation("", coordinate: item.label, anchor: .center) { AreaLabel(area: item, here: here, light: real) }
                    .tag("area-" + item.id)
            }
        }
    }

    @MapContentBuilder private var trails: some MapContent {
        ForEach(Array(journey.trails.enumerated()), id: \.offset) { _, line in
            MapPolyline(coordinates: line).stroke(ink, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round, dash: [1, 8]))
        }
        if let here = location.location, let target = journey.target {
            MapPolyline(coordinates: [here.coordinate, target.coordinate]).stroke(ink, lineWidth: 3)
        }
    }

    @MapContentBuilder private var places: some MapContent {
        ForEach(shown) { place in
            if let hill = Hills.find(place.id), zoom != .country {
                Annotation("", coordinate: place.coordinate, anchor: hill.id == "Conival" ? .bottomTrailing : hill.id == "Ben More Assynt" ? .bottomLeading : .bottom) {
                    HillMark(hill: hill, climbed: journey.visited[place.id] != nil, light: real, large: zoom == .close || journey.adventure == "mountains")
                }
                .tag(place.id)
            } else {
                Annotation(place.name, coordinate: place.coordinate, anchor: .center) {
                    PlacePin(place: place, visited: journey.visited[place.id] != nil, selected: card?.id == place.id, small: zoom != .close)
                }
                .annotationTitles(zoom == .close ? .automatic : .hidden)
                .tag(place.id)
            }
        }
    }

    /// Pick a mountain and the real ground comes up in 3D
    private var real: Bool { satellite || card?.category == .hill }
    private var ink: Color { real ? .white : .black }

    private var adventure: Adventure? { Adventures.find(journey.adventure) }

    private var shown: [Place] {
        if let adventure { return adventure.places }
        return zoom == .country ? [] : Region.places
    }

    // MARK: Moving

    private func moved(_ view: MapCamera) {
        let next: Zoom = view.distance > 220_000 ? .country : view.distance > 22_000 ? .region : .close
        let found = (next == .country ? Areas.scotland : Areas.assynt).first { $0.contains(view.centerCoordinate) }
        if next != zoom || found?.id != area?.id {
            withAnimation(.snappy) { zoom = next; area = found }
        }
    }

    private func select(_ id: String?) {
        guard let id else { return }
        defer { selection = nil }
        if id.hasPrefix("area-"), let item = Areas.all.first(where: { "area-" + $0.id == id }) {
            withAnimation(.snappy) { card = nil }
            fly(to: item.centre, distance: item.level == 0 ? 210_000 : 21_000, pitch: item.level == 0 ? 20 : 55)
        } else if let place = Region.places.first(where: { $0.id == id }) {
            withAnimation(.snappy) { card = place }
            fly(to: place.coordinate, distance: place.category == .hill ? 4800 : (place.reach ?? 0) > 500 ? 5000 : 1800, pitch: place.category == .hill ? 72 : 62)
            Task { await world.loadGallery(place) }
        }
    }

    private func fly(to coordinate: CLLocationCoordinate2D, distance: Double, pitch: Double, heading: Double = 0) {
        let view = MapCamera(centerCoordinate: coordinate, distance: distance, heading: heading, pitch: pitch)
        if reduceMotion { camera = .camera(view) } else { withAnimation(.easeInOut(duration: 1.8)) { camera = .camera(view) } }
    }

    /// Every place in the adventure, with some room round it
    private static func all(of adventure: Adventure) -> MapCameraPosition {
        let lats = adventure.places.map(\.latitude), lons = adventure.places.map(\.longitude)
        guard adventure.id != "castles", let south = lats.min(), let north = lats.max(), let west = lons.min(), let east = lons.max() else { return .automatic }
        return .region(MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: (south + north) / 2, longitude: (west + east) / 2),
                                          span: MKCoordinateSpan(latitudeDelta: max(0.04, (north - south) * 1.35), longitudeDelta: max(0.08, (east - west) * 1.45))))
    }

    private func home() {
        card = nil
        fly(to: Self.opening.centerCoordinate, distance: Self.opening.distance, pitch: Self.opening.pitch)
    }

    // MARK: Around the map

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Button { home() } label: {
                    Text(area?.name ?? (zoom == .country ? "Scotland" : "Assynt")).font(.system(size: 30, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
                        .contentTransition(.opacity)
                }
                .buttonStyle(.plain)
                Spacer()
                if let list = area?.places, !list.isEmpty {
                    Text("\(list.filter { journey.visited[$0.id] != nil }.count) of \(list.count)").font(.headline).monospacedDigit().foregroundStyle(Paper.quiet)
                }
            }
            .padding(.horizontal, 18)
            ScrollViewReader { reader in ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    chip("Everything", on: journey.adventure == nil) { journey.adventure = nil }
                    ForEach(Adventures.all) { item in
                        chip(item.short, on: journey.adventure == item.id) { journey.adventure = journey.adventure == item.id ? nil : item.id }.id(item.id)
                    }
                }
                .padding(.horizontal, 18)
            }
            .onChange(of: journey.adventure, initial: true) { _, id in if let id { withAnimation { reader.scrollTo(id, anchor: .center) } } }
            }
        }
        .padding(.top, 6).padding(.bottom, 12)
        .background(.white)
        .overlay(alignment: .bottom) { Rectangle().fill(Paper.line).frame(height: 1) }
    }

    private func chip(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.snappy) { action() } } label: {
            Text(title).font(.subheadline.weight(.semibold)).padding(.horizontal, 16).frame(minHeight: 38)
                .foregroundStyle(on ? .white : .black)
                .background(on ? .black : Paper.mist, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var tools: some View {
        VStack(spacing: 12) {
            RoundButton(symbol: "viewfinder", label: "Look around with the camera") { showHorizon = true }
            RoundButton(symbol: "globe.europe.africa", label: "Satellite", on: satellite) { satellite.toggle() }
            RoundButton(symbol: "location", label: "Where I am") { withAnimation { camera = .userLocation(fallback: .camera(Self.opening)) } }
        }
        .padding(.trailing, 14)
    }

    /// What you are doing today, and the nearest one still to do
    private func questBar(_ adventure: Adventure) -> some View {
        let left = adventure.places.filter { journey.visited[$0.id] == nil }
        let next = location.location.flatMap { here in
            left.min { here.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) < here.distance(from: CLLocation(latitude: $1.latitude, longitude: $1.longitude)) }
        } ?? (adventure.id == "mountains" ? left.last : left.first)
        return Button { if let next { select(next.id) } } label: {
            HStack(spacing: 14) {
                Image(systemName: adventure.symbol).font(.headline).foregroundStyle(.black).frame(width: 44, height: 44).background(.white, in: Circle())
                VStack(alignment: .leading, spacing: 1) {
                    Text(next?.name ?? "You've done them all").font(.headline).lineLimit(1)
                    Text([next.flatMap { location.distanceText(to: $0.coordinate) } ?? (next == nil ? nil : "Try this one next"), "\(adventure.places.count - left.count) of \(adventure.places.count)"].compactMap { $0 }.joined(separator: ", ")).font(.subheadline).opacity(0.8)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.headline).padding(.trailing, 8)
            }
            .foregroundStyle(.white).padding(9)
            .background(.black, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var flightButton: some View {
        Button { flying = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "play.fill").font(.headline).foregroundStyle(.black).frame(width: 40, height: 40).background(.white, in: Circle())
                Text("Fly through three billion years").font(.headline)
                Spacer(minLength: 0)
            }
            .foregroundStyle(.white).padding(10)
            .background(.black, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func placeCard(_ place: Place) -> some View {
        Button { open = place } label: {
            HStack(spacing: 14) {
                PlacePhoto(url: world.photos(for: place).first?.url).frame(width: 96, height: 96).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(place.name).font(.title3.weight(.bold)).multilineTextAlignment(.leading)
                    Text([place.kind, location.distanceText(to: place.coordinate)].compactMap { $0 }.joined(separator: ", ")).font(.subheadline).foregroundStyle(Paper.quiet).multilineTextAlignment(.leading)
                    if journey.visited[place.id] != nil { Label("You've been here", systemImage: "checkmark").font(.subheadline.weight(.semibold)) }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.headline)
            }
            .padding(12).padding(.trailing, 8)
            .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.16), radius: 16, y: 6)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            Button { withAnimation(.snappy) { card = nil } } label: {
                Image(systemName: "xmark").font(.caption.weight(.bold)).foregroundStyle(.white).frame(width: 26, height: 26).background(.black, in: Circle()).frame(width: 44, height: 44)
            }
            .offset(x: 12, y: -14).accessibilityLabel("Close")
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func followBar(_ place: Place) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "location.north.fill").font(.title3).rotationEffect(.degrees(location.relativeBearing(to: place.coordinate) ?? 0))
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

struct AreaLabel: View {
    let area: Area
    let here: Bool
    let light: Bool

    var body: some View {
        Text(area.name).font(.system(size: here ? 15 : 13, weight: .bold)).multilineTextAlignment(.center)
            .foregroundStyle(light ? .white : .black)
            .shadow(color: light ? .black : .white, radius: 2).shadow(color: light ? .black : .white, radius: 2)
            .frame(width: 120).fixedSize(horizontal: false, vertical: true)
            .padding(8).contentShape(Rectangle())
    }
}

/// The mountain's own outline, standing on the map.
struct HillMark: View {
    let hill: Hill
    let climbed: Bool
    let light: Bool
    let large: Bool

    var body: some View {
        VStack(spacing: 1) {
            Outline(hill: hill, fills: true)
                .fill(light ? .white : .black)
                .frame(width: large ? 118 : 74, height: large ? 40 : 25, alignment: .bottom)
                .overlay(alignment: .topTrailing) {
                    if climbed { Image(systemName: "checkmark.circle.fill").font(.caption).foregroundStyle(light ? .black : .white, light ? .white : .black).offset(x: 6, y: -6) }
                }
            Text(hill.id).font(large ? .subheadline.weight(.bold) : .caption2.weight(.bold))
            if large {
                Text("\(hill.height) m").font(.caption2.weight(.semibold)).opacity(0.7)
            }
        }
        .foregroundStyle(light ? .white : .black)
        .shadow(color: light ? .black.opacity(0.7) : .white, radius: 2)
        .padding(6).contentShape(Rectangle())
        .accessibilityElement(children: .ignore).accessibilityLabel("\(hill.id), \(hill.height) metres")
    }
}

/// White until you have stood there, then black.
struct PlacePin: View {
    let place: Place
    let visited: Bool
    let selected: Bool
    var small = false

    var body: some View {
        Group {
            if small && !selected {
                Circle().fill(visited ? .black : .white).overlay(Circle().stroke(visited ? .white : .black, lineWidth: 2.5)).frame(width: 13, height: 13).padding(9)
            } else {
                Image(systemName: place.symbol).font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(visited != selected ? .white : .black)
                    .frame(width: 40, height: 40)
                    .background(visited != selected ? .black : .white, in: Circle())
                    .overlay(Circle().stroke(visited != selected ? .white : .black, lineWidth: 2))
                    .shadow(color: .black.opacity(0.25), radius: 5, y: 2)
                    .scaleEffect(selected ? 1.15 : 1)
            }
        }
        .contentShape(Rectangle())
        .accessibilityLabel(visited ? "\(place.name), visited" : place.name)
    }
}

struct ArrivedScreen: View {
    let place: Place
    @State private var telling = false
    @EnvironmentObject private var world: World
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            PlacePhoto(url: world.photos(for: place).first?.url).frame(height: 230)
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("You're here").font(.headline).foregroundStyle(Paper.quiet)
                    Text(place.name).font(.system(size: 36, weight: .bold))
                }
                FindsRow(finds: Finds.at(place.id), title: "Can you find these?")
                if !place.story.isEmpty { Button { telling = true } label: { Label("Start the story", systemImage: "play.fill") }.buttonStyle(SolidButton()) }
                Button("Go and look") { dismiss() }.buttonStyle(QuietButton())
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 0)
        }
        .fullScreenCover(isPresented: $telling) { TellScreen(place: place, pages: place.story) { _ in } }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
