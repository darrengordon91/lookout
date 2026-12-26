import Combine
import RealityKit
import SwiftUI

struct MountainPage: View {
    let place: Place
    let hill: Hill
    let go: (Place) -> Void
    @EnvironmentObject private var world: World
    @EnvironmentObject private var location: LocationModel
    @StateObject private var scene = ReliefModel()
    @State private var ice = 0.0
    @State private var showAR = false
    @State private var telling = false

    private var photos: [Photo] { world.photos(for: place) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 48) {
                VStack(alignment: .leading, spacing: 24) {
                    relief
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(place.name).font(.system(size: 46, weight: .bold)).minimumScaleFactor(0.6)
                            Text(hill.kind.rawValue).font(.title3).foregroundStyle(Paper.quiet)
                        }
                        controls
                        Text(place.intro).font(.system(size: 23, weight: .medium)).lineSpacing(5)
                        FigureRow(figures: figures)
                        climb
                    }
                    .padding(.horizontal, 20)
                }
                if let photo = photos.first { PhotoPlate(photo: photo) }
                Chapters(pages: place.story, photos: Array(photos.dropFirst()))
                compare
                FindsRow(finds: Finds.at(place.id), title: "To collect up here").padding(.horizontal, 20)
                SmallMap(place: place)
                LeadsOn(place: place, go: go).padding(.horizontal, 20)
                SourcesList(place: place).padding(.horizontal, 20)
            }
            .padding(.bottom, 30)
        }
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom) { PlaceBar(place: place, been: "I've stood on top") }
        .task { await world.loadGallery(place) }
        .fullScreenCover(isPresented: $showAR) { PlaceModelScreen(model: hill.model) }
        .fullScreenCover(isPresented: $telling) { TellScreen(place: place, pages: place.story, go: go) }
    }

    private var relief: some View {
        ReliefView(hill: hill, scene: scene)
            .frame(height: 480)
            .overlay {
                if let point = scene.summit {
                    VStack(spacing: 0) {
                        Text("\(hill.height) m").font(.subheadline.weight(.bold)).foregroundStyle(.white).padding(.horizontal, 12).padding(.vertical, 7).background(.black, in: Capsule())
                        Rectangle().fill(.black).frame(width: 1.5, height: 34)
                    }
                    .position(x: point.x, y: point.y - 32)
                    .allowsHitTesting(false)
                }
            }
            .clipped()
            .accessibilityLabel("A 3D model of \(hill.id). Drag sideways to turn it.")
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 22) {
            Button { telling = true } label: { Label("Start the story", systemImage: "play.fill") }.buttonStyle(SolidButton())
            HStack(spacing: 8) {
                ForEach(["North", "East", "South", "West"], id: \.self) { side in
                    Button { scene.look(from: side) } label: {
                        Text(side).font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity, minHeight: 42).background(Paper.mist, in: Capsule())
                    }
                    .buttonStyle(.plain).accessibilityLabel("Look from the \(side.lowercased())")
                }
            }
            if let words = hill.ice {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Bring back the ice").font(.headline)
                    Slider(value: $ice, in: 0...1).tint(.black).onChange(of: ice) { _, value in scene.setIce(value, covers: hill.id == "Suilven") }
                    Text(ice > 0.9 ? words : "Slide to fill the valleys, as they were in the last ice age.").font(.subheadline).foregroundStyle(Paper.quiet)
                }
            }
            Button { showAR = true } label: { Label("Put it on the table", systemImage: "arkit") }.buttonStyle(QuietButton())
        }
    }

    private var figures: [Figure] {
        var list = [Figure(value: "\(hill.height) m", label: "High")]
        if let walk = hill.walk {
            let parts = walk.components(separatedBy: " ")
            list.append(Figure(value: parts.prefix(2).joined(separator: " "), label: parts.dropFirst(2).joined(separator: " ").capitalizedFirst))
        }
        if let start = hill.start { list.append(Figure(value: "Start", label: start)) }
        return list
    }

    /// How far up you are, when you are on it
    @ViewBuilder private var climb: some View {
        if let here = location.location, here.verticalAccuracy > 0, here.distance(from: CLLocation(latitude: place.latitude, longitude: place.longitude)) < 7000 {
            let up = max(0, Int(here.altitude))
            VStack(alignment: .leading, spacing: 14) {
                Heading("You're at \(up) metres")
                Outline(hill: hill, fills: true).fill(Paper.line)
                    .overlay { Outline(hill: hill, fills: true).fill(.black).mask(alignment: .bottom) { GeometryReader { box in
                        Rectangle().frame(height: min(box.size.height, 1.7 * box.size.width / (hill.outlineWidth * 1.4) * Double(up))).frame(maxHeight: .infinity, alignment: .bottom)
                    } } }
                    .frame(height: 110)
                Text(up >= hill.height - 12 ? "You're at the top." : "\(max(0, hill.height - up)) metres to go.").font(.title3)
            }
        }
    }

    private var compare: some View {
        VStack(alignment: .leading, spacing: 14) {
            Heading("Next to the others").padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(Hills.all.sorted { $0.height < $1.height }) { other in
                        Button { if other.id != hill.id, let next = other.place { go(next) } } label: {
                            VStack(spacing: 8) {
                                Outline(hill: other).fill(other.id == hill.id ? .black : Color(white: 0.82)).frame(width: 190, height: 62)
                                Text(other.id).font(.footnote.weight(other.id == hill.id ? .bold : .regular))
                                Text("\(other.height) m").font(.footnote).foregroundStyle(Paper.quiet)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

extension String {
    var capitalizedFirst: String { self.prefix(1).uppercased() + self.dropFirst() }
}

final class ReliefModel: ObservableObject {
    @Published var summit: CGPoint?
    fileprivate var turn: ((Float) -> Void)?
    fileprivate var flood: ((Double, Bool) -> Void)?
    fileprivate var travel: ((Pose) -> Void)?
    /// Move slowly to a new view
    func take(_ pose: Pose) { travel?(pose) }

    func look(from side: String) {
        switch side {
        case "North": turn?(.pi)
        case "East": turn?(.pi / 2)
        case "West": turn?(-.pi / 2)
        default: turn?(0)
        }
    }
    func setIce(_ value: Double, covers: Bool) { flood?(value, covers) }
}

/// The mountain, turned with a finger. Sideways drags turn it, up and down still scrolls the page.
struct ReliefView: UIViewRepresentable {
    let hill: Hill
    let scene: ReliefModel
    var dark = false
    var start: Pose?

    func makeCoordinator() -> Coordinator { Coordinator(hill: hill, scene: scene, start: start) }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(UIColor(white: dark ? 0.06 : 0.955, alpha: 1))
        context.coordinator.setUp(view)
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {}

    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) { coordinator.stop() }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        private let hill: Hill
        private let scene: ReliefModel
        private weak var view: ARView?
        private var bag: Set<AnyCancellable> = []
        private var update: (any Cancellable)?
        private let camera = PerspectiveCamera()
        private var ice: ModelEntity?
        private var angle: Float = -0.75
        private var goal: Float?
        private var tilt: Float = 0.42
        private var distance: Float = 2.9
        private var resting = true
        private var height: Float = 0.08
        private var pose: Pose?
        private let reports: Bool
        private var level = 0.0

        init(hill: Hill, scene: ReliefModel, start: Pose?) {
            self.hill = hill
            self.scene = scene
            reports = start == nil
            if let start { angle = start.angle; tilt = start.tilt; distance = start.distance; height = start.height; resting = false }
        }

        func setUp(_ view: ARView) {
            self.view = view
            let anchor = AnchorEntity(world: .zero)
            Entity.loadModelAsync(named: hill.file)
                .sink(receiveCompletion: { _ in }, receiveValue: { anchor.addChild($0) })
                .store(in: &bag)
            let sun = DirectionalLight()
            sun.light.intensity = 3800
            sun.shadow = DirectionalLightComponent.Shadow(maximumDistance: 7, depthBias: 1.5)
            anchor.addChild(sun)
            sun.look(at: .zero, from: SIMD3<Float>(-2.4, 1.5, -1.0), relativeTo: anchor)
            camera.camera.fieldOfViewInDegrees = 40
            anchor.addChild(camera)
            view.scene.addAnchor(anchor)

            var frost = SimpleMaterial(color: UIColor(white: 1, alpha: 0.82), roughness: 0.6, isMetallic: false)
            frost.color = .init(tint: UIColor(white: 1, alpha: 0.82))
            let sheet = ModelEntity(mesh: .generateBox(width: 1.998, height: 1, depth: 1.998), materials: [frost])
            sheet.isEnabled = false
            anchor.addChild(sheet)
            ice = sheet

            let pan = UIPanGestureRecognizer(target: self, action: #selector(pan(_:)))
            pan.delegate = self
            view.addGestureRecognizer(pan)
            view.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(pinch(_:))))
            scene.turn = { [weak self] in self?.goal = $0; self?.resting = false }
            scene.flood = { [weak self] in self?.flood($0, covers: $1) }
            scene.travel = { [weak self] in self?.pose = $0 }
            move()
            update = view.scene.subscribe(to: SceneEvents.Update.self) { [weak self] event in self?.step(Float(event.deltaTime)) }
        }

        func stop() { update?.cancel(); bag.removeAll() }

        private func step(_ time: Float) {
            if let pose {
                let share = min(1, time * 0.5)
                angle += (pose.angle - angle) * share
                tilt += (pose.tilt - tilt) * share
                distance += (pose.distance - distance) * share
                height += (pose.height - height) * share
                if abs(pose.ice - level) > 0.002 { level += (pose.ice - level) * Double(share); flood(level, covers: hill.id == "Suilven") }
                move()
            } else if let goal {
                let gap = atan2(sin(goal - angle), cos(goal - angle))
                if abs(gap) < 0.003 { self.goal = nil } else { angle += gap * min(1, time * 4) }
                move()
            } else if resting, !UIAccessibility.isReduceMotionEnabled {
                angle += time * 0.06
                move()
            }
            guard reports else { return }
            let point = view?.project(hill.top)
            DispatchQueue.main.async { [weak self] in if self?.scene.summit != point { self?.scene.summit = point } }
        }

        private func flood(_ value: Double, covers: Bool) {
            guard let ice else { return }
            ice.isEnabled = value > 0.01
            // Over the top where the ice covered it, just short of the top where it did not
            let height = max(0.001, Float(value) * hill.top.y * (covers ? 1.12 : 0.86))
            ice.scale = SIMD3<Float>(1, height + 0.05, 1)
            ice.position.y = (height - 0.05) / 2
        }

        private func move() {
            let target = SIMD3<Float>(0, height, 0)
            let offset = SIMD3<Float>(sin(angle) * cos(tilt), sin(tilt), cos(angle) * cos(tilt)) * distance
            camera.look(at: target, from: target + offset, relativeTo: nil)
        }

        @objc private func pan(_ gesture: UIPanGestureRecognizer) {
            resting = false
            goal = nil
            let t = gesture.translation(in: gesture.view)
            angle -= Float(t.x) * 0.008
            tilt = min(1.3, max(0.08, tilt + Float(t.y) * 0.005))
            gesture.setTranslation(.zero, in: gesture.view)
            move()
        }

        @objc private func pinch(_ gesture: UIPinchGestureRecognizer) {
            resting = false
            distance = min(4.2, max(1.1, distance / Float(gesture.scale)))
            gesture.scale = 1
            move()
        }

        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            guard let pan = gesture as? UIPanGestureRecognizer else { return true }
            let v = pan.velocity(in: pan.view)
            return abs(v.x) > abs(v.y)
        }
    }
}
