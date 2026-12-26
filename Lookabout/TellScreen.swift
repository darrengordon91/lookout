import MapKit
import SwiftUI

/// A landmark's story, one full screen at a time. The words stay still and the land moves behind them.
struct TellScreen: View {
    let place: Place
    let pages: [Page]
    let go: (Place) -> Void
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var wordsHeight: CGFloat = 330
    @State private var camera: MapCameraPosition
    @StateObject private var relief = ReliefModel()
    @StateObject private var orbit = OrbitModel()

    init(place: Place, pages: [Page], go: @escaping (Place) -> Void) {
        self.place = place
        self.pages = pages
        self.go = go
        _camera = State(initialValue: .camera(MapCamera(centerCoordinate: place.coordinate, distance: 30_000, heading: 0, pitch: 40)))
    }

    private var photos: [Photo] { world.photos(for: place) }
    private var ended: Bool { index >= pages.count }
    private var scene: Backdrop {
        if ended { return .photo(0) }
        let wanted = Tell.backdrop(for: place, page: index)
        if case .photo(let number) = wanted, !photos.indices.contains(number) { return Tell.around(place, index) }
        if case .find(let id) = wanted, Finds.find(id).flatMap({ world.photo(of: $0) }) == nil { return Tell.around(place, index) }
        return wanted
    }

    var body: some View {
        ZStack {
            solid
            ground.opacity(isSolid ? 0 : 1)
            layer.id(index).transition(.opacity)
            LinearGradient(stops: [.init(color: .black.opacity(0.45), location: 0), .init(color: .clear, location: 0.16), .init(color: .clear, location: 0.36), .init(color: .black.opacity(0.82), location: 0.62), .init(color: .black, location: 1)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea().allowsHitTesting(false)
        }
        .overlay(alignment: .top) { top }
        .overlay(alignment: .bottom) { (ended ? AnyView(end) : AnyView(words)).onGeometryChange(for: CGFloat.self) { $0.size.height } action: { wordsHeight = $0 } }
        .background(.black)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 30).onEnded { drag in
            guard abs(drag.translation.width) > abs(drag.translation.height) else { return }
            step(drag.translation.width < 0 ? 1 : -1)
        })
        .preferredColorScheme(.dark)
        .sensoryFeedback(.selection, trigger: index)
        .task(id: index) { await play() }
        .task {
            await world.loadGallery(place)
            for find in Finds.at(place.id) { await world.loadFind(find) }
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func step(_ by: Int) {
        let next = index + by
        guard next >= 0, next <= pages.count else { return }
        withAnimation(.easeInOut(duration: 0.7)) { index = next }
    }

    // MARK: Behind the words

    private var isSolid: Bool {
        switch scene {
        case .relief, .model: true
        default: false
        }
    }

    /// The 3D mountain or building. It stays loaded behind everything, so it is ready when its part comes.
    @ViewBuilder private var solid: some View {
        GeometryReader { box in
            if let hill = Hills.find(place.id) {
                ReliefView(hill: hill, scene: relief, dark: true, start: firstPose).frame(width: box.size.width, height: box.size.height * 0.68)
            } else if let model = place.model {
                OrbitView(model: model, orbit: orbit, dark: true, start: firstPose).frame(width: box.size.width, height: box.size.height * 0.68)
            }
        }
        .background(Color(white: 0.06)).ignoresSafeArea().allowsHitTesting(false)
        .overlay(alignment: .topLeading) {
            if place.model != nil { Text("Built from what is known. Some of it is our best guess.").font(.caption).foregroundStyle(.white.opacity(0.75)).padding(.leading, 22).padding(.top, 52) }
        }
    }

    private var firstPose: Pose? {
        for page in pages.indices {
            switch Tell.backdrop(for: place, page: page) {
            case .relief(let pose, _), .model(let pose, _): return pose
            default: continue
            }
        }
        return nil
    }

    private var ground: some View {
        Map(position: $camera, interactionModes: []) {
            if case .voyage(let line, _, _) = scene {
                MapPolyline(coordinates: line.map(\.coordinate), contourStyle: .geodesic).stroke(.white, lineWidth: 3)
                ForEach(line, id: \.self) { stop in
                    Annotation("", coordinate: stop.coordinate) { Circle().fill(.white).frame(width: 12, height: 12).overlay(Circle().stroke(.black, lineWidth: 2)) }
                }
            }
        }
        .mapStyle(.imagery(elevation: .realistic))
        .mapControlVisibility(.hidden)
        .safeAreaPadding(.bottom, wordsHeight + 40)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    @ViewBuilder private var layer: some View {
        switch scene {
        case .ground, .voyage, .relief, .model:
            Color.clear
        case .photo(let number):
            SlowPhoto(photo: photos.indices.contains(number) ? photos[number] : nil, moves: !reduceMotion)
        case .find(let id):
            SlowPhoto(photo: Finds.find(id).flatMap { world.photo(of: $0) }, moves: !reduceMotion)
        case .bars(let bars):
            VStack { BarsView(bars: bars).frame(height: 300).padding(.horizontal, 24).padding(.top, 70); Spacer() }.background(.black)
        case .thrust:
            VStack { ThrustView().frame(height: 330).padding(.top, 70); Spacer() }.background(.black)
        case .dots(let count, let label):
            VStack { DotsView(count: count, label: label).frame(height: 300).padding(.horizontal, 24).padding(.top, 76); Spacer() }.background(.black)
        case .lighthouse:
            VStack { LighthouseView().frame(height: 330).padding(.top, 40); Spacer() }.background(.black)
        }
    }

    @MainActor private func play() async {
        do {
            switch scene {
            case .ground(let spot, let distance, let heading, let pitch):
                func view(_ turn: Double, _ scale: Double) -> MapCamera { MapCamera(centerCoordinate: spot.coordinate, distance: distance * scale, heading: heading + turn, pitch: pitch) }
                if reduceMotion { camera = .camera(view(0, 1)); return }
                withAnimation(.easeInOut(duration: 3.6)) { camera = .camera(view(0, 1)) }
                try await Task.sleep(for: .seconds(3.7))
                guard distance < 100_000 else { return }
                // Turned a little at a time, because the map hurries a long animation
                let began = Date()
                while !Task.isCancelled {
                    camera = .camera(view(Date().timeIntervalSince(began) * 1.8, 1))
                    try await Task.sleep(for: .milliseconds(33))
                }
            case .voyage(_, let centre, let distance):
                let view = MapCamera(centerCoordinate: centre.coordinate, distance: distance)
                if reduceMotion { camera = .camera(view) } else { withAnimation(.easeInOut(duration: 5)) { camera = .camera(view) } }
            case .relief(let pose, let then):
                relief.take(pose)
                try await Task.sleep(for: .seconds(2.2))
                if let then { relief.take(then) }
            case .model(let pose, let then):
                orbit.take(pose)
                try await Task.sleep(for: .seconds(2.2))
                if let then { orbit.take(then) }
            default: break
            }
        } catch {}
    }

    // MARK: Words

    private var top: some View {
        HStack(spacing: 14) {
            HStack(spacing: 5) {
                ForEach(0...pages.count, id: \.self) { part in Capsule().fill(part <= index ? Paper.gorse : .white.opacity(0.3)).frame(height: 3) }
            }
            .accessibilityElement().accessibilityLabel("Part \(min(index + 1, pages.count)) of \(pages.count)")
            Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).foregroundStyle(.white).frame(width: 44, height: 44).background(.black.opacity(0.45), in: Circle()) }
                .accessibilityLabel("Close")
        }
        .padding(.leading, 20).padding(.trailing, 14)
    }

    private var words: some View {
        let page = pages[min(index, pages.count - 1)]
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                if page.kind != .known {
                    Text(page.kind.rawValue).font(.subheadline.weight(.bold)).foregroundStyle(.black).padding(.horizontal, 12).padding(.vertical, 6).background(.white, in: Capsule())
                }
                Text(page.title).font(.scaled(36, .bold)).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                Text(Self.short(page.text)).font(.scaled(20)).lineSpacing(5).fixedSize(horizontal: false, vertical: true)
                if place.story.isEmpty { Text("Shortened from Wikipedia, CC BY-SA 4.0").font(.caption).opacity(0.7) }
            }
            .id(index)
            .transition(.opacity)
            HStack(spacing: 12) {
                if index > 0 {
                    Button { step(-1) } label: { Image(systemName: "chevron.left").font(.headline).foregroundStyle(.white).frame(width: 54, height: 54).overlay(Circle().stroke(.white.opacity(0.6), lineWidth: 1.5)) }.accessibilityLabel("Back")
                }
                Button { step(1) } label: { Text("Next").font(.headline).foregroundStyle(.black).frame(maxWidth: .infinity, minHeight: 54).background(Paper.gorse, in: Capsule()) }
            }
            .buttonStyle(.plain).padding(.top, 8)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 22).padding(.bottom, 8)
    }

    /// Castle pages come from an encyclopedia, and can run on
    static func short(_ text: String) -> String {
        guard text.count > 340 else { return text }
        var kept = ""
        for part in text.components(separatedBy: ". ") {
            if !kept.isEmpty, kept.count + part.count > 300 { break }
            kept += (kept.isEmpty ? "" : ". ") + part
        }
        return kept.hasSuffix(".") ? kept : kept + "."
    }

    // MARK: The end

    private var next: [(Place, String)] {
        if let leads = Leads.all[place.id] { return leads.compactMap { lead in lead.place.map { ($0, lead.why) } } }
        let here = CLLocation(latitude: place.latitude, longitude: place.longitude)
        func far(_ p: Place) -> Double { here.distance(from: CLLocation(latitude: p.latitude, longitude: p.longitude)) }
        return Region.places.filter { $0.category == .castle && $0.id != place.id && journey.visited[$0.id] == nil }.sorted { far($0) < far($1) }.prefix(2)
            .map { ($0, "\(Int((far($0) / 1000).rounded())) km from here") }
    }

    private var end: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                Text(journey.visited[place.id] == nil ? "Now go and stand there" : "You've stood here").font(.scaled(36, .bold)).fixedSize(horizontal: false, vertical: true)
                if let far = location.distanceText(to: place.coordinate) { Text(far).font(.title3).opacity(0.8) }
            }
            VStack(alignment: .leading, spacing: 10) {
                Text("Or carry on").font(.headline).opacity(0.8)
                ForEach(next, id: \.0.id) { item, why in
                    Button { go(item); dismiss() } label: {
                        HStack(spacing: 14) {
                            PlacePhoto(url: world.photos(for: item).first?.url).frame(width: 76, height: 76).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name).font(.title3.weight(.bold))
                                Text(why).font(.subheadline).opacity(0.8)
                            }
                            .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").font(.headline)
                        }
                        .contentShape(Rectangle())
                    }
                }
            }
            Button { dismiss() } label: { Text("See what's here").font(.headline).foregroundStyle(.black).frame(maxWidth: .infinity, minHeight: 54).background(.white, in: Capsule()) }
        }
        .buttonStyle(.plain).foregroundStyle(.white)
        .padding(.horizontal, 22).padding(.bottom, 8)
        .transition(.opacity)
    }
}

/// A photo that fills the screen and moves in very slowly.
struct SlowPhoto: View {
    let photo: Photo?
    let moves: Bool
    @State private var close = false

    var body: some View {
        GeometryReader { box in
            PlacePhoto(url: photo?.url)
                .frame(width: box.size.width, height: box.size.height * 0.68)
                .scaleEffect(close ? 1.14 : 1, anchor: .center)
                .frame(width: box.size.width, height: box.size.height * 0.68).clipped()
                .mask { LinearGradient(stops: [.init(color: .black, location: 0.6), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom) }
                .overlay(alignment: .topLeading) {
                    if let photo { Text("\(photo.credit), \(photo.licence)").font(.caption2).foregroundStyle(.white.opacity(0.8)).lineLimit(1).padding(.leading, 22).padding(.trailing, 80).padding(.top, 104) }
                }
        }
        .background(.black)
        .ignoresSafeArea()
        .onAppear { if moves { withAnimation(.linear(duration: 22)) { close = true } } }
    }
}

/// Columns, all drawn to one scale.
struct BarsView: View {
    let bars: [Bar]
    @State private var up = false

    var body: some View {
        let most = bars.map(\.value).max() ?? 1
        HStack(alignment: .bottom, spacing: 18) {
            ForEach(Array(bars.enumerated()), id: \.offset) { index, bar in
                VStack(spacing: 8) {
                    Spacer(minLength: 0)
                    Text(bar.figure).font(.headline.monospacedDigit()).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    RoundedRectangle(cornerRadius: 6, style: .continuous).fill(index == 0 ? Paper.gorse : Color(white: 0.55))
                        .frame(height: up ? max(3, 190 * bar.value / most) : 3)
                        .animation(.easeOut(duration: 1.4).delay(Double(index) * 0.25), value: up)
                    Text(bar.label).font(.subheadline).multilineTextAlignment(.center).frame(height: 40, alignment: .top)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white)
        .onAppear { up = true }
    }
}

/// Stoer Head's own pattern: one white flash every fifteen seconds.
struct LighthouseView: View {
    @State private var count = 1
    @State private var lit = false

    var body: some View {
        ZStack {
            RadialGradient(colors: [.white, .white.opacity(0.25), .clear], center: .center, startRadius: 4, endRadius: 210).opacity(lit ? 1 : 0)
            Circle().fill(.white).frame(width: 14, height: 14).opacity(lit ? 1 : 0.25)
            Text("\(count)").font(.scaled(60, .bold)).monospacedDigit().contentTransition(.numericText()).foregroundStyle(.white).offset(y: 110)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement().accessibilityLabel("A light that flashes once every fifteen seconds")
        .task {
            while !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.35)) { lit = true }
                try? await Task.sleep(for: .seconds(0.45))
                withAnimation(.easeIn(duration: 0.9)) { lit = false }
                try? await Task.sleep(for: .seconds(0.55))
                for number in 2...15 {
                    if Task.isCancelled { return }
                    withAnimation { count = number }
                    try? await Task.sleep(for: .seconds(1))
                }
                count = 1
            }
        }
    }
}
