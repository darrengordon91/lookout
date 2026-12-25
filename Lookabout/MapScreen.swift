import MapKit
import SwiftUI

struct MapScreen: View {
    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var world: World
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var camera: MapCameraPosition = .camera(MapScreen.opening)
    @State private var selection: String?
    @State private var card: Place?
    @State private var open: Place?
    @State private var category: Category?
    @State private var satellite = true
    @State private var showHorizon = false
    @State private var showNotebook = false
    @State private var showCollection = false
    @State private var far = false
    @State private var flying = false
    @State private var landed: Place?

    // Low over the coast at Clachtoll, looking inland to the hills
    private static let opening = MapCamera(centerCoordinate: CLLocationCoordinate2D(latitude: 58.1895, longitude: -5.3340), distance: 4300, heading: 118, pitch: 75)

    var body: some View {
        Map(position: $camera, selection: $selection) {
            ForEach(Array(journey.trails.enumerated()), id: \.offset) { _, line in
                MapPolyline(coordinates: line).stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round, dash: [1, 8]))
            }
            if let here = location.location, let target = journey.target {
                MapPolyline(coordinates: [here.coordinate, target.coordinate]).stroke(target.category.colour, lineWidth: 3)
            }
            ForEach(Region.places.filter { category == nil || $0.category == category }) { place in
                Annotation(place.name, coordinate: place.coordinate, anchor: .center) {
                    PlacePin(place: place, visited: journey.visited[place.id] != nil, selected: card?.id == place.id, small: far)
                }
                .annotationTitles(far ? .hidden : .automatic)
                .tag(place.id)
            }
            if category == nil || category == .hill {
                ForEach(Region.peaks.filter { peak in !Region.assynt.contains { $0.id == peak.id } }) { peak in
                    Annotation("\(peak.name) \(Int(peak.height)) m", coordinate: peak.coordinate, anchor: .bottom) {
                        Image(systemName: "triangle.fill").font(.caption).foregroundStyle(.white).shadow(radius: 2)
                    }
                    .tag("peak-" + peak.id)
                }
            }
            UserAnnotation()
        }
        .mapStyle(satellite ? .imagery(elevation: .realistic) : .standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .excludingAll))
        .mapControls {
            MapCompass()
            MapUserLocationButton()
        }
        .safeAreaInset(edge: .top) { categories }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                if let card { placeCard(card) } else if let target = journey.target { followBar(target) } else if category == nil || category == .hill { flightButton }
                bar
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 6)
        }
        .onMapCameraChange { change in
            let distant = change.camera.distance > 250_000
            if distant != far { withAnimation(.snappy) { far = distant } }
        }
        .onChange(of: selection) { _, id in select(id) }
        .onReceive(location.$location) { if let latest = $0 { journey.moved(to: latest) } }
        .onAppear { location.start() }
        .task { await world.load() }
        .sheet(isPresented: $showCollection) { CollectionScreen { select($0.id) } }
        .sensoryFeedback(.success, trigger: journey.visited.count)
        .sheet(item: $open) { PlaceScreen(place: $0) }
        .sheet(isPresented: $showNotebook) { NotebookScreen() }
        .sheet(item: $journey.arrived) { ArrivedScreen(place: $0) }
        .fullScreenCover(isPresented: $showHorizon) { HorizonScreen() }
        .fullScreenCover(isPresented: $flying, onDismiss: { open = landed; landed = nil }) { FlightScreen { landed = $0 } }
    }

    private func select(_ id: String?) {
        guard let id else { return }
        if let place = Region.places.first(where: { $0.id == id }) {
            withAnimation(.snappy) { card = place }
            fly(to: place.coordinate, distance: place.category == .hill ? 6000 : (place.reach ?? 0) > 500 ? 4000 : place.category == .rock ? 900 : 1100)
            Task { await world.loadGallery(place) }
        } else if let peak = Region.peaks.first(where: { "peak-" + $0.id == id }) {
            withAnimation(.snappy) { card = nil }
            fly(to: peak.coordinate, distance: 6000)
        }
        selection = nil
    }

    private func fly(to coordinate: CLLocationCoordinate2D, distance: Double) {
        let view = MapCamera(centerCoordinate: coordinate, distance: distance, heading: 95, pitch: 68)
        if reduceMotion { camera = .camera(view) } else { withAnimation(.easeInOut(duration: 2.2)) { camera = .camera(view) } }
    }

    private var categories: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("All", symbol: "square.grid.2x2", on: category == nil) {
                    category = nil
                    withAnimation(.easeInOut(duration: 1.6)) { camera = .camera(Self.opening) }
                }
                ForEach(Category.allCases) { item in
                    chip(item.rawValue, symbol: item.symbol, on: category == item) {
                        category = category == item ? nil : item
                        card = nil
                        withAnimation(.easeInOut(duration: 1.6)) { camera = category == nil ? .camera(Self.opening) : .automatic }
                    }
                }
            }
            .padding(.horizontal, 14)
        }
        .padding(.vertical, 6)
    }

    private func chip(_ title: String, symbol: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.snappy) { action() } } label: {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14).frame(minHeight: 40)
                .foregroundStyle(on ? Color.white : Color.primary)
                .background(on ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.regularMaterial), in: Capsule())
        }
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func placeCard(_ place: Place) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                if let photo = world.photos(for: place).first {
                    PlacePhoto(url: photo.url).frame(width: 84, height: 64).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(place.name).font(.title2.weight(.semibold))
                    Text([place.kind, location.distanceText(to: place.coordinate), journey.visited[place.id] != nil ? "You've been here" : nil].compactMap { $0 }.joined(separator: ", "))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    withAnimation(.snappy) { card = nil }
                    if reduceMotion { camera = .camera(Self.opening) } else { withAnimation(.easeInOut(duration: 1.8)) { camera = .camera(Self.opening) } }
                } label: { Image(systemName: "xmark").font(.headline).frame(width: 44, height: 44) }
                    .accessibilityLabel("Close")
            }
            HStack(spacing: 10) {
                Button { open = place } label: { Text("Explore").font(.headline).frame(maxWidth: .infinity, minHeight: 36) }
                    .buttonStyle(.borderedProminent)
                Button {
                    journey.following = journey.following == place.id ? nil : place.id
                    withAnimation(.snappy) { card = nil }
                } label: {
                    Text(journey.following == place.id ? "Stop following" : "Follow").font(.headline).frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func followBar(_ place: Place) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "location.north.fill")
                .font(.title3).foregroundStyle(place.category.colour)
                .rotationEffect(.degrees(location.relativeBearing(to: place.coordinate) ?? 0))
            VStack(alignment: .leading, spacing: 1) {
                Text(place.name).font(.headline)
                Text(location.distanceText(to: place.coordinate) ?? "Finding where you are").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Stop") { journey.following = nil }.font(.headline).frame(minHeight: 44)
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var flightButton: some View {
        Button { flying = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "play.fill").font(.title3).frame(width: 46, height: 46).background(.white.opacity(0.18), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Fly through Assynt").font(.headline)
                    Text("Three billion years in three minutes").font(.subheadline).opacity(0.85)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(.white)
            .padding(14)
            .background(Color("StoryColour"), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var bar: some View {
        HStack(spacing: 12) {
            Button { showHorizon = true } label: {
                Label("Look", systemImage: "viewfinder").font(.headline).frame(maxWidth: .infinity, minHeight: 34)
            }
            .buttonStyle(.borderedProminent)
            Button { showCollection = true } label: { Image(systemName: "list.bullet").font(.headline).frame(minWidth: 30, minHeight: 34) }
                .buttonStyle(.bordered).accessibilityLabel("All places")
            Button { showNotebook = true } label: { Image(systemName: "book.closed").font(.headline).frame(minWidth: 30, minHeight: 34) }
                .buttonStyle(.bordered).accessibilityLabel("Notebook")
            Button { satellite.toggle() } label: { Image(systemName: satellite ? "map" : "globe.europe.africa").font(.headline).frame(minWidth: 30, minHeight: 34) }
                .buttonStyle(.bordered).accessibilityLabel(satellite ? "Show drawn map" : "Show satellite")
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

/// Hollow until you have stood there, then solid.
struct PlacePin: View {
    let place: Place
    let visited: Bool
    let selected: Bool
    var small = false

    var body: some View {
        if small && !selected {
            Circle()
                .fill(visited ? place.category.colour : .white)
                .overlay(Circle().stroke(visited ? .white : place.category.colour, lineWidth: 3))
                .frame(width: 15, height: 15)
                .padding(7)
                .contentShape(Rectangle())
                .accessibilityLabel(visited ? "\(place.name), visited" : place.name)
        } else {
            pin
        }
    }

    private var pin: some View {
        Image(systemName: place.symbol)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(visited ? Color.white : place.category.colour)
            .frame(width: 38, height: 38)
            .background(visited ? place.category.colour : .white, in: Circle())
            .overlay(Circle().stroke(visited ? .white : place.category.colour, lineWidth: 3))
            .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
            .scaleEffect(selected ? 1.25 : 1)
            .accessibilityLabel(visited ? "\(place.name), visited" : place.name)
    }
}

struct ArrivedScreen: View {
    let place: Place
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("You're at \(place.name)").font(.title.weight(.semibold))
            Text(place.care).font(.body)
            if let first = place.lookFor.first {
                Text("Can you find this?").font(.headline)
                Text(first).font(.title2)
            }
            Spacer(minLength: 0)
            Button { dismiss() } label: { Text("Go and look").font(.headline).frame(maxWidth: .infinity, minHeight: 40) }.buttonStyle(.borderedProminent)
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
