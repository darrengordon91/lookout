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
                        Text("\(spot.id)").font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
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
}

struct OrbitView: UIViewRepresentable {
    let model: SiteModel
    let orbit: OrbitModel

    func makeCoordinator() -> Coordinator { Coordinator(model: model, orbit: orbit) }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(UIColor { $0.userInterfaceStyle == .dark
            ? UIColor(red: 0.10, green: 0.12, blue: 0.14, alpha: 1) : UIColor(red: 0.87, green: 0.90, blue: 0.92, alpha: 1) })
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

        init(model: SiteModel, orbit: OrbitModel) {
            self.model = model
            self.orbit = orbit
            angle = model.startAngle
            distance = model.viewDistance
        }

        func setUp(_ view: ARView) {
            self.view = view
            let anchor = AnchorEntity(world: .zero)
            if let entity = try? Entity.loadModel(named: model.file) { anchor.addChild(entity) }
            let sun = DirectionalLight()
            sun.light.intensity = 4200
            sun.light.color = UIColor(red: 1, green: 0.96, blue: 0.89, alpha: 1)
            sun.shadow = DirectionalLightComponent.Shadow(maximumDistance: 130, depthBias: 2)
            anchor.addChild(sun)
            sun.look(at: .zero, from: SIMD3<Float>(-18, 26, 22), relativeTo: anchor)
            camera.camera.fieldOfViewInDegrees = 42
            anchor.addChild(camera)
            view.scene.addAnchor(anchor)
            let pan = UIPanGestureRecognizer(target: self, action: #selector(pan(_:)))
            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(pinch(_:)))
            pan.delegate = self
            pinch.delegate = self
            view.addGestureRecognizer(pan)
            view.addGestureRecognizer(pinch)
            move()
            subscription = view.scene.subscribe(to: SceneEvents.Update.self) { [weak self] _ in
                DispatchQueue.main.async { self?.project() }
            }
        }

        private func move() {
            let target = SIMD3<Float>(0, model.centreHeight, 0)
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
            distance = min(95, max(13, distance / Float(gesture.scale)))
            gesture.scale = 1
            move()
        }

        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
    }
}
