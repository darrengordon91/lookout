import MapKit
import SwiftUI

/// One thing on the map.
struct Pin: Equatable {
    enum Kind: Equatable { case place, hill, photo, area(level: Int) }
    let id: String
    let name: String
    let symbol: String
    let latitude: Double
    let longitude: Double
    var kind = Kind.place
    var visited = false
    var saved = false
    /// Still under the mist
    var hidden = false
    /// Part of what you are doing today
    var wanted = false
    /// Where to go now
    var next = false
    /// Which stop it is on a day out
    var stop: Int? = nil
}

/// What the map shows at each height. Far out it is regions, close in it is names.
enum Height: Int, Comparable {
    case country, region, local, close
    static func < (a: Height, b: Height) -> Bool { a.rawValue < b.rawValue }
    init(metres: Double) { self = metres > 260_000 ? .country : metres > 78_000 ? .region : metres > 9500 ? .local : .close }
}

/// Moves the camera. The screen talks to this, not to the map.
final class MapDriver: ObservableObject {
    fileprivate(set) weak var map: MKMapView? { didSet { if map != nil { waiting?(); waiting = nil } } }
    private var waiting: (() -> Void)?
    /// Sits over the map, which is grey, and holds the few things that are in colour
    fileprivate(set) weak var colour: ColourView?
    /// Keeps you in the middle, and pulls back as you speed up
    @Published var follows = false

    private func ready(_ action: @escaping () -> Void) { if map == nil { waiting = action } else { action() } }

    func fly(to centre: CLLocationCoordinate2D, distance: Double, pitch: Double = 0, heading: Double = 0, seconds: Double = 1.3) {
        ready { [weak self] in
            guard let map = self?.map else { return }
            let camera = MKMapCamera(lookingAtCenter: centre, fromDistance: distance, pitch: pitch, heading: heading)
            if UIAccessibility.isReduceMotionEnabled || seconds == 0 { map.camera = camera; return }
            UIView.animate(withDuration: seconds, delay: 0, options: [.curveEaseInOut, .allowUserInteraction]) { map.camera = camera }
        }
    }

    func frame(_ points: [CLLocationCoordinate2D], animated: Bool = true) {
        ready { [weak self] in
            guard let map = self?.map, !points.isEmpty else { return }
            var rect = MKMapRect.null
            for point in points { rect = rect.union(MKMapRect(origin: MKMapPoint(point), size: MKMapSize(width: 1, height: 1))) }
            let least = 2500 * Patches.metre
            if rect.width < least { rect = rect.insetBy(dx: (rect.width - least) / 2, dy: 0) }
            if rect.height < least { rect = rect.insetBy(dx: 0, dy: (rect.height - least) / 2) }
            map.setVisibleMapRect(rect, edgePadding: UIEdgeInsets(top: 30, left: 46, bottom: 26, right: 72), animated: animated && !UIAccessibility.isReduceMotionEnabled)
        }
    }

    /// Close in on foot, further out in a car
    func follow(_ location: CLLocation) {
        guard follows, let map else { return }
        let speed = max(0, location.speed)
        let distance = speed < 2.5 ? 2600.0 : speed < 9 ? 6000 : speed < 18 ? 12_000 : 20_000
        let now = map.camera.centerCoordinateDistance
        // Only change height when the speed really has
        fly(to: location.coordinate, distance: now / distance > 1.7 || now / distance < 0.6 ? distance : now, seconds: 0.9)
    }
}

struct GameMap: UIViewRepresentable {
    let driver: MapDriver
    let pins: [Pin]
    let cleared: Set<Patch>
    let misty: Bool
    let real: Bool
    let here: String?
    let trails: [[CLLocationCoordinate2D]]
    let trailCount: Int
    let target: CLLocationCoordinate2D?
    /// How much of the bottom is covered, so the map's own small print stays in view
    let covered: CGFloat
    let picked: (String) -> Void
    /// Middle of the view, height in metres, and whether a finger did it
    let moved: (CLLocationCoordinate2D, Double, Bool) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView(frame: UIScreen.main.bounds)
        let c = context.coordinator
        map.delegate = c
        map.overrideUserInterfaceStyle = .light
        map.tintColor = .black
        map.showsUserLocation = true
        map.showsCompass = false
        map.showsScale = false
        map.register(PinView.self, forAnnotationViewWithReuseIdentifier: "pin")
        c.build(map)
        c.update(self, on: map)
        map.camera = MKMapCamera(lookingAtCenter: CLLocationCoordinate2D(latitude: 57.2, longitude: -4.4), fromDistance: 1_250_000, pitch: 0, heading: 0)
        // Once it has its real size, or the first view lands in the wrong place
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { driver.map = map }
        #if DEBUG
        map.addGestureRecognizer(UILongPressGestureRecognizer(target: c, action: #selector(Coordinator.pretend(_:))))
        #endif
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) { context.coordinator.update(self, on: map) }

    final class Spot: NSObject, MKAnnotation {
        @objc dynamic var coordinate: CLLocationCoordinate2D
        var pin: Pin
        init(_ pin: Pin) {
            self.pin = pin
            coordinate = CLLocationCoordinate2D(latitude: pin.latitude, longitude: pin.longitude)
        }
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        private var parent: GameMap
        private let mist = MistOverlay()
        private lazy var mistRenderer = MistRenderer(overlay: mist)
        private var spots: [String: Spot] = [:]
        private var lines: [ObjectIdentifier: (renderer: MKOverlayPathRenderer, level: Int, id: String)] = [:]
        private var trails: [MKOverlay] = []
        private var trailCount = -1
        private var way: MKPolyline?
        private var real: Bool?
        private var height = Height.country
        private var byFinger = false
        private var here: String?
        private var lastCover: CGFloat = 0
        private var shade: MKTileOverlayRenderer?

        init(_ parent: GameMap) { self.parent = parent }

        func build(_ map: MKMapView) {
            map.addOverlay(ShadeOverlay(named: "shade"), level: .aboveRoads)
            map.addOverlay(mist, level: .aboveLabels)
            for area in Areas.all {
                let shape = MKMultiPolygon(area.shapes.map { MKPolygon(coordinates: $0, count: $0.count) })
                let renderer = MKMultiPolygonRenderer(multiPolygon: shape)
                renderer.fillColor = nil
                renderer.strokeColor = .black
                renderer.lineWidth = 0.7
                renderer.lineJoin = .round
                lines[ObjectIdentifier(shape)] = (renderer, area.level, area.id)
                map.addOverlay(shape, level: .aboveLabels)
            }
        }

        func update(_ next: GameMap, on map: MKMapView) {
            parent = next
            let margins = UIEdgeInsets(top: 176, left: 10, bottom: next.covered, right: 10)
            if map.layoutMargins != margins, !map.insetsLayoutMarginsFromSafeArea || abs(lastCover - next.covered) > 1 { lastCover = next.covered; map.insetsLayoutMarginsFromSafeArea = false; map.layoutMargins = margins }
            mistRenderer.set(next.cleared)
            if real != next.real {
                real = next.real
                if next.real {
                    map.preferredConfiguration = MKImageryMapConfiguration(elevationStyle: .realistic)
                } else {
                    let plain = MKStandardMapConfiguration(elevationStyle: .flat, emphasisStyle: .default)
                    plain.pointOfInterestFilter = .excludingAll
                    plain.showsTraffic = false
                    map.preferredConfiguration = plain
                }
                for line in lines.values { line.renderer.strokeColor = next.real ? .white : .black; line.renderer.setNeedsDisplay() }
                refresh(map)
                // Some of the mist is not drawn again by itself after this change
                for wait in [0.4, 1.2] { DispatchQueue.main.asyncAfter(deadline: .now() + wait) { [weak self] in self?.mistRenderer.setNeedsDisplay(); self?.shade?.setNeedsDisplay() } }
            }
            if here != next.here {
                here = next.here
                for line in lines.values { line.renderer.lineWidth = line.id == next.here ? 1.1 : 0.7; line.renderer.setNeedsDisplay() }
            }
            let wanted = Dictionary(next.pins.map { ($0.id, $0) }) { first, _ in first }
            let gone = spots.filter { wanted[$0.key] == nil }
            if !gone.isEmpty { map.removeAnnotations(gone.map(\.value)); gone.keys.forEach { spots[$0] = nil } }
            var fresh: [Spot] = []
            for (id, pin) in wanted {
                if let spot = spots[id] {
                    if spot.pin != pin { spot.pin = pin; (map.view(for: spot) as? PinView)?.show(pin, at: height, white: next.real) }
                } else {
                    let spot = Spot(pin)
                    spots[id] = spot
                    fresh.append(spot)
                }
            }
            if !fresh.isEmpty { map.addAnnotations(fresh) }
            if trailCount != next.trailCount {
                trailCount = next.trailCount
                map.removeOverlays(trails)
                trails = next.trails.map { MKPolyline(coordinates: $0, count: $0.count) }
                map.addOverlays(trails, level: .aboveLabels)
            }
            if let way { map.removeOverlay(way); self.way = nil }
            if let target = next.target, let me = map.userLocation.location?.coordinate {
                let line = MKPolyline(coordinates: [me, target], count: 2)
                way = line
                map.addOverlay(line, level: .aboveLabels)
            }
            scale(map)
        }

        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if overlay is MistOverlay { return mistRenderer }
            if let tiles = overlay as? MKTileOverlay {
                let renderer = MKTileOverlayRenderer(tileOverlay: tiles)
                shade = renderer
                return renderer
            }
            if let known = lines[ObjectIdentifier(overlay)] { return known.renderer }
            if let line = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: line)
                renderer.strokeColor = parent.real ? .white : .black
                renderer.lineWidth = line === way ? 2 : 2.5
                renderer.lineCap = .round
                if line !== way { renderer.lineDashPattern = [0.1, 6] }
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let spot = annotation as? Spot else { return nil }
            let view = map.dequeueReusableAnnotationView(withIdentifier: "pin", for: spot) as? PinView
            view?.show(spot.pin, at: height, white: parent.real)
            return view
        }

        func mapView(_ map: MKMapView, didSelect view: MKAnnotationView) {
            guard let spot = view.annotation as? Spot else { return }
            map.deselectAnnotation(spot, animated: false)
            parent.picked(spot.pin.id)
        }

        func mapView(_ map: MKMapView, regionWillChangeAnimated animated: Bool) {
            byFinger = map.subviews.first?.gestureRecognizers?.contains { $0.state == .began || $0.state == .changed || $0.state == .ended } ?? false
        }

        /// Runs on every frame, so it only touches how see-through things are
        func mapViewDidChangeVisibleRegion(_ map: MKMapView) { scale(map) }

        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
            let camera = map.camera
            paint(map)
            parent.moved(camera.centerCoordinate, camera.centerCoordinateDistance, byFinger)
        }

        private func scale(_ map: MKMapView) {
            let d = map.camera.centerCoordinateDistance
            func rise(_ low: Double, _ high: Double) -> CGFloat { CGFloat(min(1, max(0, (d - low) / (high - low)))) }
            let mistAlpha: CGFloat = parent.misty ? (parent.real ? 0.35 : 1 - 0.25 * rise(90_000, 700_000)) : 0
            if abs(mistRenderer.alpha - mistAlpha) > 0.01 { mistRenderer.alpha = mistAlpha }
            let far = rise(150_000, 240_000), near = rise(9000, 20_000) * (1 - rise(130_000, 200_000))
            for line in lines.values {
                let alpha = (line.level == 0 ? far : near) * (line.id == here ? 0.95 : 0.4)
                if abs(line.renderer.alpha - alpha) > 0.01 { line.renderer.alpha = alpha }
            }
            let tint: CGFloat = parent.real ? 0 : 1 - 0.3 * (1 - rise(2500, 9000))
            if let shade, abs(shade.alpha - tint) > 0.01 { shade.alpha = tint }
            let next = Height(metres: d)
            if next != height { height = next; refresh(map) }
            paint(map)
        }

        /// Your photos, and the next place to go
        private func paint(_ map: MKMapView) {
            guard let colour = parent.driver.colour else { return }
            var dots: [ColourView.Dot] = []
            for spot in spots.values where spot.pin.next || spot.pin.kind == .photo {
                guard let view = map.view(for: spot) as? PinView, !view.isHidden, view.alpha > 0.1, let side = view.side, side > 0 else { continue }
                dots.append(ColourView.Dot(id: spot.pin.id, at: map.convert(spot.coordinate, toPointTo: map), side: spot.pin.next ? max(side + 6, 22) : side,
                                           words: spot.pin.next ? spot.pin.stop.map(String.init) ?? "" : nil, symbol: spot.pin.symbol))
            }
            colour.show(dots)
        }

        private func refresh(_ map: MKMapView) {
            for spot in spots.values { (map.view(for: spot) as? PinView)?.show(spot.pin, at: height, white: parent.real) }
            DispatchQueue.main.async { [weak self, weak map] in if let map { self?.paint(map) } }
        }

        #if DEBUG
        /// Pretend to be somewhere, to try the map out in the simulator. From high up, you are in a car going south.
        @objc func pretend(_ press: UILongPressGestureRecognizer) {
            guard press.state == .began, let map = press.view as? MKMapView else { return }
            let spot = map.convert(press.location(in: map), toCoordinateFrom: map)
            NotificationCenter.default.post(name: .init("pretend"), object: CLLocation(coordinate: spot, altitude: 100, horizontalAccuracy: 5, verticalAccuracy: 5, course: 160, speed: map.camera.centerCoordinateDistance > 60_000 ? 25 : 1, timestamp: Date()))
        }
        #endif
    }
}

/// Small and quiet far away, a picture and a name up close.
final class PinView: MKAnnotationView {
    private let body = UIView()
    private let disc = UIView()
    private let icon = UIImageView()
    private let label = UILabel()
    private let hill = CAShapeLayer()
    private var last: (Pin, Height, Bool)?
    /// How wide the round part is, or nothing if it is not showing
    var side: CGFloat? { body.isHidden || disc.isHidden ? nil : disc.bounds.width }

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        addSubview(body)
        body.isUserInteractionEnabled = false
        body.layer.addSublayer(hill)
        body.addSubview(disc)
        disc.isUserInteractionEnabled = false
        icon.contentMode = .scaleAspectFit
        disc.addSubview(icon)
        body.addSubview(label)
        label.textAlignment = .center
        label.numberOfLines = 2
        canShowCallout = false
        collisionMode = .rectangle
    }

    required init?(coder: NSCoder) { nil }

    override func prepareForReuse() { super.prepareForReuse(); last = nil }

    func show(_ pin: Pin, at height: Height, white: Bool) {
        if let last, last.0 == pin, last.1 == height, last.2 == white { return }
        last = (pin, height, white)
        accessibilityLabel = pin.hidden ? "\(pin.name), not reached yet" : pin.name
        let ink: UIColor = white ? .white : .black, paper: UIColor = white ? .black : .white
        icon.image = nil
        hill.path = nil
        icon.layer.cornerRadius = 0
        icon.clipsToBounds = false
        disc.isHidden = false
        label.isHidden = true
        body.isHidden = false
        var side: CGFloat = 0
        var words: String?
        var size: CGFloat = 12
        displayPriority = .defaultLow
        zPriority = .min

        switch pin.kind {
        case .area(let level):
            disc.isHidden = true
            body.isHidden = level == 0 ? height > .region : height != .local && height != .region
            words = pin.name
            size = level == 0 ? 14 : 13
            displayPriority = .init(rawValue: level == 0 ? (height == .country ? 900 : 640) : 600)
        case .photo:
            body.isHidden = height < .local
            side = height == .close ? 50 : 34
            icon.image = UIImage(contentsOfFile: Journey.file(pin.symbol).path)
            icon.frame = CGRect(x: 2.5, y: 2.5, width: side - 5, height: side - 5)
            icon.contentMode = .scaleAspectFill
            icon.layer.cornerRadius = (side - 5) / 2
            icon.clipsToBounds = true
            disc.backgroundColor = .white
            disc.layer.borderWidth = 0
            displayPriority = .defaultHigh
        case .hill where height >= .local && !pin.hidden, .hill where height >= .region && (pin.wanted || pin.saved):
            disc.isHidden = true
            if let shape = Hills.find(pin.id) {
                let box = CGRect(x: 0, y: 0, width: height == .close ? 116 : height == .local ? 70 : 50, height: height == .close ? 40 : height == .local ? 24 : 17)
                hill.path = Outline(hill: shape, fills: true).path(in: box).cgPath
                hill.fillColor = pin.hidden ? ink.withAlphaComponent(0.45).cgColor : ink.cgColor
                words = height == .close ? "\(pin.name)\n\(shape.height) m" : pin.name
                size = height == .close ? 14 : 11
                lay(top: box.size, words: words, size: size, ink: ink, paper: paper)
                displayPriority = .init(rawValue: pin.wanted ? 900 : 760)
                return
            }
        default:
            let strong = pin.saved || pin.wanted
            if pin.hidden && !strong {
                // Something is there. You will have to go and see.
                body.isHidden = height < .local
                side = 7
                disc.backgroundColor = ink.withAlphaComponent(0.4)
                disc.layer.borderWidth = 0
                displayPriority = .init(rawValue: 240)
            } else {
                switch height {
                case .country: side = pin.saved ? 18 : 6; body.isHidden = !strong && !pin.visited
                case .region: side = pin.stop != nil ? 24 : pin.saved ? 22 : strong ? 11 : 8
                case .local: side = strong ? 28 : 22
                case .close: side = 38
                }
                let filled = pin.visited
                disc.backgroundColor = filled ? ink : paper
                disc.layer.borderColor = (filled ? paper : ink).cgColor
                disc.layer.borderWidth = side > 20 ? 1.5 : 1.25
                if side >= 18 {
                    let glyph = UIImage.SymbolConfiguration(pointSize: side * 0.42, weight: .semibold)
                    icon.image = UIImage(systemName: pin.saved && !pin.visited ? "bookmark.fill" : pin.symbol, withConfiguration: glyph)
                    if let stop = pin.stop { icon.image = Self.number("\(stop)", side: side) }
                    icon.tintColor = filled ? paper : ink
                    icon.contentMode = .center
                    icon.frame = CGRect(x: 0, y: 0, width: side, height: side)
                }
                if height == .close || (height == .local && strong && pin.stop == nil) { words = pin.name }
                displayPriority = pin.stop != nil ? .required : .init(rawValue: pin.saved ? 950 : pin.wanted ? 850 : pin.visited ? 700 : 520)
                zPriority = pin.saved ? .max : .defaultUnselected
            }
        }
        disc.layer.cornerRadius = side / 2
        lay(top: CGSize(width: side, height: side), words: words, size: size, ink: ink, paper: paper)
    }

    static func number(_ stop: String, side: CGFloat) -> UIImage {
        let words = NSAttributedString(string: stop, attributes: [.font: UIFont.systemFont(ofSize: side * 0.55, weight: .bold), .foregroundColor: UIColor.black])
        let size = words.size()
        return UIGraphicsImageRenderer(size: size).image { _ in words.draw(at: .zero) }.withRenderingMode(.alwaysTemplate)
    }

    private func lay(top: CGSize, words: String?, size: CGFloat, ink: UIColor, paper: UIColor) {
        // MapKit hides crowded pins itself, so ours go by having no size
        isEnabled = !body.isHidden
        if body.isHidden { bounds = .zero; displayPriority = .init(rawValue: 1); return }
        var text = CGSize.zero
        if let words {
            label.isHidden = false
            let glow = NSShadow()
            glow.shadowColor = paper
            glow.shadowBlurRadius = 3
            label.attributedText = NSAttributedString(string: words, attributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold), .foregroundColor: ink, .shadow: glow])
            text = label.sizeThatFits(CGSize(width: 120, height: 60))
        }
        // Small dots still need room for a finger
        let width = max(top.width, text.width, 14), tall = top.height + (words == nil ? 0 : text.height + 2)
        bounds = CGRect(x: 0, y: 0, width: width, height: max(tall, 14))
        body.frame = bounds
        let y = words == nil ? (bounds.height - top.height) / 2 : 0
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        disc.frame = CGRect(x: (width - top.width) / 2, y: y, width: top.width, height: top.height)
        hill.frame = disc.frame
        CATransaction.commit()
        label.frame = CGRect(x: (width - text.width) / 2, y: top.height + (top.height > 0 ? 2 : 0), width: text.width, height: text.height)
        // Mountains stand on their spot. Everything else sits on it.
        centerOffset = CGPoint(x: 0, y: hill.path != nil ? bounds.height / 2 - top.height : words == nil || top.height == 0 ? 0 : (bounds.height - top.height) / 2)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool { !body.isHidden && bounds.insetBy(dx: -14, dy: -14).contains(point) }
}

struct MapColour: UIViewRepresentable {
    let driver: MapDriver
    func makeUIView(context: Context) -> ColourView {
        let view = ColourView()
        view.isUserInteractionEnabled = false
        driver.colour = view
        return view
    }
    func updateUIView(_ view: ColourView, context: Context) {}
}

final class ColourView: UIView {
    struct Dot { let id: String; let at: CGPoint; let side: CGFloat; let words: String?; let symbol: String }
    private var known: [String: UIImageView] = [:]
    private var drawn: [String: String] = [:]

    func show(_ dots: [Dot]) {
        let wanted = Set(dots.map(\.id))
        for (id, view) in known where !wanted.contains(id) { view.removeFromSuperview(); known[id] = nil; drawn[id] = nil }
        for dot in dots {
            let view = known[dot.id] ?? UIImageView()
            if known[dot.id] == nil { known[dot.id] = view; addSubview(view) }
            let looks = "\(dot.side) \(dot.words ?? "photo") \(dot.symbol)"
            if drawn[dot.id] != looks {
                drawn[dot.id] = looks
                view.bounds = CGRect(x: 0, y: 0, width: dot.side, height: dot.side)
                view.layer.cornerRadius = dot.side / 2
                view.clipsToBounds = true
                if let words = dot.words {
                    view.backgroundColor = UIColor(Paper.gorse)
                    view.layer.borderWidth = 2
                    view.layer.borderColor = UIColor.black.cgColor
                    view.contentMode = .center
                    view.tintColor = .black
                    let size = UIImage.SymbolConfiguration(pointSize: dot.side * 0.42, weight: .bold)
                    view.image = words.isEmpty ? UIImage(systemName: dot.symbol, withConfiguration: size) : PinView.number(words, side: dot.side)
                } else {
                    view.layer.borderWidth = 2.5
                    view.layer.borderColor = UIColor.white.cgColor
                    view.contentMode = .scaleAspectFill
                    view.image = UIImage(contentsOfFile: Journey.file(dot.symbol).path)
                }
            }
            view.center = dot.at
        }
    }
}
