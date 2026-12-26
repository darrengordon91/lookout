import ARKit
import RealityKit
import SwiftUI

/// Places the reconstruction in the real world, small or at full size, facing true north.
struct PlaceModelScreen: View {
    let model: SiteModel
    @Environment(\.dismiss) private var dismiss
    @State private var fullSize = false
    @State private var placed = false

    var body: some View {
        ZStack {
            if ARWorldTrackingConfiguration.isSupported {
                PlacementARView(model: model, fullSize: fullSize, placed: $placed).ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()
                Text("This needs an iPhone camera.").foregroundStyle(.white)
            }
            VStack(spacing: 12) {
                HStack {
                    Spacer()
                    Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).frame(width: 30, height: 34) }
                        .buttonStyle(.bordered).background(.regularMaterial, in: Capsule()).accessibilityLabel("Close")
                }
                Spacer()
                VStack(spacing: 12) {
                    Text(message).font(.subheadline).multilineTextAlignment(.center)
                    if model.canBeFullSize {
                        Picker("Size", selection: $fullSize) {
                            Text("Small").tag(false)
                            Text("Full size").tag(true)
                        }
                        .pickerStyle(.segmented)
                    }
                }
                .padding(16)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(16)
        }
        .onChange(of: fullSize) { _, _ in placed = false }
    }

    private var message: String {
        if !placed {
            return fullSize ? "Stand still in an open space. Tap the ground, and it will stand about 35 metres in front of you."
                            : "Point at flat ground or a table, then tap."
        }
        return fullSize ? "This is its true size, facing the right way. Look up. Stay where you are." : "Turn it with two fingers. Tap to move it."
    }
}

struct PlacementARView: UIViewRepresentable {
    let model: SiteModel
    let fullSize: Bool
    @Binding var placed: Bool

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .ar, automaticallyConfigureSession: false)
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravityAndHeading
        config.planeDetection = [.horizontal]
        config.environmentTexturing = .automatic
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            config.frameSemantics.insert(.personSegmentationWithDepth)
        }
        view.session.run(config)
        let coaching = ARCoachingOverlayView()
        coaching.session = view.session
        coaching.goal = .horizontalPlane
        coaching.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        coaching.frame = view.bounds
        view.addSubview(coaching)
        view.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tap(_:))))
        context.coordinator.view = view
        context.coordinator.load()
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        if context.coordinator.parent.fullSize != fullSize { context.coordinator.remove() }
        context.coordinator.parent = self
    }

    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) { uiView.session.pause() }

    final class Coordinator: NSObject {
        var parent: PlacementARView
        weak var view: ARView?
        private var entity: ModelEntity?
        private var anchor: AnchorEntity?
        private var recognizers: [any EntityGestureRecognizer] = []

        init(_ parent: PlacementARView) { self.parent = parent }

        func load() {
            entity = try? Entity.loadModel(named: parent.model.file)
            entity?.generateCollisionShapes(recursive: true)
        }

        func remove() {
            if let anchor { view?.scene.removeAnchor(anchor) }
            anchor = nil
        }

        @objc func tap(_ gesture: UITapGestureRecognizer) {
            guard let view, let entity else { return }
            guard let hit = view.raycast(from: gesture.location(in: view), allowing: .estimatedPlane, alignment: .horizontal).first else { return }
            let ground = hit.worldTransform.columns.3
            var position = SIMD3<Float>(ground.x, ground.y, ground.z)
            if parent.fullSize {
                let camera = view.cameraTransform
                let back = camera.matrix.columns.2
                let flat = simd_normalize(SIMD3<Float>(-back.x, 0, -back.z))
                position = camera.translation + flat * 35
                position.y = ground.y
            }
            remove()
            let new = AnchorEntity(world: position)
            entity.transform = Transform(scale: SIMD3<Float>(repeating: parent.fullSize ? 1 : parent.model.smallScale))
            new.addChild(entity)
            let sun = DirectionalLight()
            sun.light.intensity = 2200
            sun.shadow = DirectionalLightComponent.Shadow(maximumDistance: parent.fullSize ? 90 : 3, depthBias: 2)
            new.addChild(sun)
            sun.look(at: .zero, from: SIMD3<Float>(-3, 5, 4), relativeTo: new)
            view.scene.addAnchor(new)
            if recognizers.isEmpty { recognizers = view.installGestures([.rotation, .scale], for: entity) }
            recognizers.forEach { $0.isEnabled = !parent.fullSize }
            anchor = new
            parent.placed = true
        }
    }
}
