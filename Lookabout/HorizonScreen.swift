import ARKit
import Combine
import CoreLocation
import RealityKit
import SwiftUI

/// Names the real hills and places around you, at their true bearing and height.
struct HorizonScreen: View {
    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var journey: Journey
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model = HorizonModel()
    @State private var nudgeStart: Double?

    var body: some View {
        ZStack {
            if ARWorldTrackingConfiguration.isSupported {
                HorizonARView(model: model).ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()
                Text("This needs an iPhone camera.").foregroundStyle(.white)
            }
            GeometryReader { proxy in
                ForEach(model.labels) { label in
                    if label.id == journey.following {
                        LinearGradient(colors: [.white.opacity(0), .white.opacity(0.85)], startPoint: .top, endPoint: .bottom)
                            .frame(width: 26, height: 700).blur(radius: 5)
                            .position(x: label.point.x, y: label.point.y - 350)
                    }
                    VStack(spacing: 0) {
                        VStack(spacing: 2) {
                            Text(label.name).font(.headline)
                            Text(label.detail).font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        Rectangle().fill(.white).frame(width: 1.5, height: label.stem)
                        Circle().fill(.white).frame(width: 7, height: 7)
                    }
                    .fixedSize()
                    .position(x: label.point.x, y: label.point.y - (label.stem + 56) / 2)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            VStack {
                HStack {
                    Spacer()
                    Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).frame(width: 30, height: 34) }
                        .buttonStyle(.bordered).background(.regularMaterial, in: Capsule()).accessibilityLabel("Close")
                }
                Spacer()
                Text(message)
                    .font(.subheadline).multilineTextAlignment(.center)
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(16)
        }
        .contentShape(Rectangle())
        .gesture(DragGesture()
            .onChanged { value in
                if nudgeStart == nil { nudgeStart = model.nudge }
                model.nudge = (nudgeStart ?? 0) + Double(value.translation.width) * 0.06
            }
            .onEnded { _ in nudgeStart = nil })
        .onAppear { model.here = location.location; location.start() }
        .onReceive(location.$location) { model.here = $0 }
    }

    private var message: String {
        if location.status == .denied || location.status == .restricted { return "Turn on location in Settings to name what is around you." }
        guard let here = model.here else { return "Finding where you are." }
        if here.horizontalAccuracy > 100 { return "Still finding where you are. Step into the open if you can." }
        if let target = journey.target { return "Turn until you see the light. It stands over \(target.name), \(location.distanceText(to: target.coordinate) ?? "")." }
        if model.nearby == 0 { return "Nothing named within 40 km yet. Assynt is the first area." }
        return "Stand still and turn slowly. If a name sits beside its hill, drag sideways to line it up."
    }
}

struct HorizonLabel: Identifiable {
    let id: String
    let name: String
    let detail: String
    let point: CGPoint
    let stem: CGFloat
}

final class HorizonModel: ObservableObject {
    @Published var labels: [HorizonLabel] = []
    var here: CLLocation? { didSet { rebuild() } }
    var nudge: Double = 0
    private(set) var nearby = 0

    private struct Target { let id: String; let name: String; let detail: String; let bearing: Double; let elevation: Double; let distance: Double }
    private var targets: [Target] = []

    private func rebuild() {
        guard let here else { targets = []; nearby = 0; return }
        let eye = here.verticalAccuracy > 0 ? here.altitude + 1.5 : 10
        var list: [Target] = []
        func add(_ id: String, _ name: String, _ height: Double?, _ c: CLLocationCoordinate2D) {
            let distance = here.distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude))
            guard distance > 60, distance < 40000 else { return }
            // Earth curvature, reduced by normal refraction
            let drop = distance * distance / (2 * 6_371_000) * 0.87
            let elevation = height.map { atan2($0 - eye - drop, distance) } ?? 0
            let km = distance < 1000 ? "\(Int(distance)) m away" : String(format: "%.1f km away", distance / 1000)
            let detail = height.map { "\(Int($0)) m high, \(km)" } ?? km
            list.append(Target(id: id, name: name, detail: detail, bearing: Self.bearing(here.coordinate, c), elevation: elevation, distance: distance))
        }
        Region.peaks.forEach { add($0.id, $0.name, $0.height, $0.coordinate) }
        Region.places.filter { $0.category != .hill }.forEach { add($0.id, $0.name, nil, $0.coordinate) }
        targets = list.sorted { $0.distance < $1.distance }
        nearby = list.count
    }

    static func bearing(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> Double {
        let r = Double.pi / 180
        let dLon = (b.longitude - a.longitude) * r
        let y = sin(dLon) * cos(b.latitude * r)
        let x = cos(a.latitude * r) * sin(b.latitude * r) - sin(a.latitude * r) * cos(b.latitude * r) * cos(dLon)
        return atan2(y, x)
    }

    /// With .gravityAndHeading, -Z is true north and +X is east.
    func update(in view: ARView) {
        let camera = view.cameraTransform
        let forward = camera.matrix.columns.2
        let look = SIMD3<Float>(-forward.x, -forward.y, -forward.z)
        var taken: [CGRect] = []
        var result: [HorizonLabel] = []
        for target in targets {
            let b = target.bearing + nudge * .pi / 180
            let e = target.elevation
            let direction = SIMD3<Float>(Float(sin(b) * cos(e)), Float(sin(e)), Float(-cos(b) * cos(e)))
            guard simd_dot(direction, look) > 0.3, let point = view.project(camera.translation + direction * 500) else { continue }
            guard point.x > -60, point.x < view.bounds.width + 60, point.y > 40, point.y < view.bounds.height + 200 else { continue }
            var stem: CGFloat = 24
            func frame(_ s: CGFloat) -> CGRect { CGRect(x: point.x - 88, y: point.y - s - 56, width: 176, height: 58) }
            while taken.contains(where: { $0.intersects(frame(stem)) }), stem < 420 { stem += 30 }
            taken.append(frame(stem))
            result.append(HorizonLabel(id: target.id, name: target.name, detail: target.detail, point: point, stem: stem))
        }
        labels = result
    }
}

struct HorizonARView: UIViewRepresentable {
    let model: HorizonModel

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .ar, automaticallyConfigureSession: false)
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravityAndHeading
        view.session.run(config)
        context.coordinator.subscription = view.scene.subscribe(to: SceneEvents.Update.self) { [weak view, weak model] _ in
            guard let view, let model else { return }
            DispatchQueue.main.async { model.update(in: view) }
        }
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {}

    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) {
        coordinator.subscription?.cancel()
        uiView.session.pause()
    }

    final class Coordinator { var subscription: (any Cancellable)? }
}
