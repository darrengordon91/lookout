import Combine
import RealityKit
import SwiftUI

/// The reconstruction without the camera: works anywhere, with no signal.
struct ModelViewerScreen: View {
    let model: SiteModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var orbit = OrbitModel()
    @State private var chosen: Hotspot?

    var body: some View {
        ZStack {
            OrbitView(model: model, orbit: orbit).ignoresSafeArea()
            ForEach(model.hotspots) { spot in
                if let point = orbit.points[spot.id] {
                    Button { chosen = spot } label: {
                        Text("\(spot.id)").font(.subheadline.weight(.semibold)).foregroundStyle(.black)
                            .frame(width: 32, height: 32)
                            .background(.regularMaterial, in: Circle())
                            .overlay(Circle().stroke(chosen == spot ? Color.accentColor : .white, lineWidth: 2))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(spot.title)
                    .position(point)
                }
            }
            .ignoresSafeArea()
            VStack {
                HStack(alignment: .top) {
                    Text(model.title).font(.title2.weight(.semibold))
                    Spacer()
                    Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).frame(width: 30, height: 34) }
                        .buttonStyle(.bordered).accessibilityLabel("Close")
                }
                Spacer()
                VStack(alignment: .leading, spacing: 6) {
                    if let chosen {
                        Text(chosen.title).font(.headline)
                        Text(chosen.detail).font(.body)
                    } else {
                        Text("Drag to walk round it. Pinch to go closer. Tap a number.").font(.body)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(16)
        }
    }
}

final class OrbitModel: ObservableObject {
    @Published var points: [Int: CGPoint] = [:]
    fileprivate var travel: ((Pose) -> Void)?
    func take(_ pose: Pose) { travel?(pose) }
}

struct OrbitView: UIViewRepresentable {
    let model: SiteModel
    let orbit: OrbitModel
    var dark = false
    var start: Pose?

    func makeCoordinator() -> Coordinator { Coordinator(model: model, orbit: orbit, start: start) }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(UIColor(white: dark ? 0.06 : 0.955, alpha: 1))
        context.coordinator.setUp(view)
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {}

    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) { coordinator.subscription?.cancel() }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        let model: SiteModel
        let orbit: OrbitModel
        var subscription: (any Cancellable)?
        private weak var view: ARView?
        private let camera = PerspectiveCamera()
        private var angle: Float
        private var tilt: Float = 0.24
        private var distance: Float
        private var height: Float
        private var pose: Pose?
        private var night: Float = 0
        private var fire: Float = 0
        private var clock: Float = 0
        private let sun = DirectionalLight()
        private var flames: [PointLight] = []
        private var building: ModelEntity?
        private var daylight: [any RealityKit.Material] = []
        private var painted: Float = 0
        private let reports: Bool

        init(model: SiteModel, orbit: OrbitModel, start: Pose?) {
            self.model = model
            self.orbit = orbit
            angle = model.startAngle
            reports = start == nil
            distance = start?.distance ?? model.viewDistance
            height = start?.height ?? model.centreHeight
            if let start { angle = start.angle; tilt = start.tilt; night = start.night; fire = start.fire }
        }

        func setUp(_ view: ARView) {
            self.view = view
            let anchor = AnchorEntity(world: .zero)
            if let entity = try? Entity.loadModel(named: model.file) { anchor.addChild(entity); building = entity; daylight = entity.model?.materials ?? [] }
            sun.light.intensity = 4200
            sun.light.color = UIColor(red: 1, green: 0.96, blue: 0.89, alpha: 1)
            sun.shadow = DirectionalLightComponent.Shadow(maximumDistance: 130, depthBias: 2)
            anchor.addChild(sun)
            sun.look(at: .zero, from: SIMD3<Float>(-18, 26, 22), relativeTo: anchor)
            for spot in [SIMD3<Float>(-11, 3, 5), SIMD3<Float>(-11, 4, -4), SIMD3<Float>(-3, 13, 0), SIMD3<Float>(2, 3, 12)] {
                let flame = PointLight()
                flame.light.color = UIColor(red: 1, green: 0.32, blue: 0.04, alpha: 1)
                flame.light.intensity = 0
                flame.light.attenuationRadius = 26
                flame.position = spot
                anchor.addChild(flame)
                flames.append(flame)
            }
            camera.camera.fieldOfViewInDegrees = 42
            anchor.addChild(camera)
            view.scene.addAnchor(anchor)
            let pan = UIPanGestureRecognizer(target: self, action: #selector(pan(_:)))
            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(pinch(_:)))
            pan.delegate = self
            pinch.delegate = self
            view.addGestureRecognizer(pan)
            view.addGestureRecognizer(pinch)
            orbit.travel = { [weak self] in self?.pose = $0 }
            light()
            move()
            subscription = view.scene.subscribe(to: SceneEvents.Update.self) { [weak self] event in
                self?.travel(Float(event.deltaTime))
                if self?.reports == true { DispatchQueue.main.async { self?.project() } }
            }
        }

        private func travel(_ time: Float) {
            clock += time
            guard let pose else { return }
            let share = min(1, time * 0.5)
            angle += (pose.angle - angle) * share
            tilt += (pose.tilt - tilt) * share
            distance += (pose.distance - distance) * share
            height += (pose.height - height) * share
            night += (pose.night - night) * share
            fire += (pose.fire - fire) * share
            light()
            move()
        }

        /// Night, and a fire that flickers
        private func light() {
            sun.light.intensity = 4200 * (1 - 0.88 * night)
            if abs(painted - night) > 0.015 || (night < 0.015 && painted != 0) {
                painted = night < 0.015 ? 0 : night
                // Everything goes dark but the lit windows
                building?.model?.materials = daylight.map { material in
                    guard painted > 0, var dark = material as? PhysicallyBasedMaterial else { return material }
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
                    dark.emissiveColor.color.getRed(&red, green: &green, blue: &blue, alpha: nil)
                    if red + green > 0.3 { dark.emissiveIntensity = 1 + 1.5 * painted; return dark }
                    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
                    dark.baseColor.tint.getRed(&r, green: &g, blue: &b, alpha: nil)
                    let left = CGFloat(1 - 0.8 * painted)
                    dark.baseColor.tint = UIColor(red: r * left, green: g * left, blue: b * left, alpha: 1)
                    return dark
                }
            }
            for (index, flame) in flames.enumerated() {
                let step = Float(index)
                let flicker = 0.72 + 0.18 * sin(clock * 9 + step * 2) + 0.1 * sin(clock * 23 + step * 5)
                flame.light.intensity = 2_600_000 * fire * flicker
            }
        }

        private func move() {
            let target = SIMD3<Float>(0, height, 0)
            let offset = SIMD3<Float>(sin(angle) * cos(tilt), sin(tilt), cos(angle) * cos(tilt)) * distance
            camera.look(at: target, from: target + offset, relativeTo: nil)
        }

        private func project() {
            guard let view else { return }
            var points: [Int: CGPoint] = [:]
            for spot in model.hotspots { points[spot.id] = view.project(SIMD3<Float>(spot.x, spot.y, spot.z)) }
            if points != orbit.points { orbit.points = points }
        }

        @objc func pan(_ gesture: UIPanGestureRecognizer) {
            let t = gesture.translation(in: gesture.view)
            angle -= Float(t.x) * 0.008
            tilt = min(1.2, max(0.03, tilt + Float(t.y) * 0.006))
            gesture.setTranslation(.zero, in: gesture.view)
            move()
        }

        @objc func pinch(_ gesture: UIPinchGestureRecognizer) {
            distance = min(95, max(min(13, model.viewDistance * 0.5), distance / Float(gesture.scale)))
            gesture.scale = 1
            move()
        }

        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
    }
}
