import CoreLocation
import MapKit

/// The map is cut into patches about a mile across. Step into one and all of it clears.
struct Patch: Hashable, Codable { let x: Int32; let y: Int32 }

enum Patches {
    /// Map points in a metre, near enough for anywhere in Scotland
    static let metre = MKMapPointsPerMeterAtLatitude(57.2)
    static let size = 1200 * metre

    /// The middle of a patch. Nudged off the grid, so the edges look like land and not like squares.
    static func seed(_ p: Patch) -> MKMapPoint {
        var n = UInt64(bitPattern: Int64(p.x) &* 73_856_093 ^ Int64(p.y) &* 19_349_663)
        func next() -> Double {
            n = n &+ 0x9E37_79B9_7F4A_7C15
            var z = n
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return Double((z ^ (z >> 31)) >> 11) / Double(1 << 53)
        }
        return MKMapPoint(x: (Double(p.x) + 0.15 + next() * 0.7) * size, y: (Double(p.y) + 0.15 + next() * 0.7) * size)
    }

    static func at(_ point: MKMapPoint) -> Patch {
        let bx = Int32(point.x / size), by = Int32(point.y / size)
        var best = Patch(x: bx, y: by), least = Double.infinity
        for x in bx - 1...bx + 1 {
            for y in by - 1...by + 1 {
                let s = seed(Patch(x: x, y: y)), d = (s.x - point.x) * (s.x - point.x) + (s.y - point.y) * (s.y - point.y)
                if d < least { least = d; best = Patch(x: x, y: y) }
            }
        }
        return best
    }

    static func around(_ coordinate: CLLocationCoordinate2D, metres: Double) -> Set<Patch> {
        let centre = MKMapPoint(coordinate), reach = metres * metre
        var found: Set<Patch> = [at(centre)]
        for x in Int32((centre.x - reach) / size)...Int32((centre.x + reach) / size) {
            for y in Int32((centre.y - reach) / size)...Int32((centre.y + reach) / size) {
                let s = seed(Patch(x: x, y: y))
                if hypot(s.x - centre.x, s.y - centre.y) < reach { found.insert(Patch(x: x, y: y)) }
            }
        }
        return found
    }

    /// The ground nearer to this patch's middle than to any other
    static func outline(_ p: Patch) -> [MKMapPoint] {
        let c = seed(p), far = size * 2.5
        var shape = [MKMapPoint(x: c.x - far, y: c.y - far), MKMapPoint(x: c.x + far, y: c.y - far), MKMapPoint(x: c.x + far, y: c.y + far), MKMapPoint(x: c.x - far, y: c.y + far)]
        for dx in Int32(-2)...2 {
            for dy in Int32(-2)...2 where dx != 0 || dy != 0 {
                let o = seed(Patch(x: p.x + dx, y: p.y + dy))
                let nx = o.x - c.x, ny = o.y - c.y, limit = nx * (o.x + c.x) / 2 + ny * (o.y + c.y) / 2
                func side(_ q: MKMapPoint) -> Double { q.x * nx + q.y * ny - limit }
                var cut: [MKMapPoint] = []
                for i in shape.indices {
                    let a = shape[i], b = shape[(i + 1) % shape.count], sa = side(a), sb = side(b)
                    if sa <= 0 { cut.append(a) }
                    if (sa < 0) != (sb < 0), sa != sb { let t = sa / (sa - sb); cut.append(MKMapPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)) }
                }
                shape = cut
                if shape.count < 3 { return [] }
            }
        }
        return shape
    }

    /// Every patch in an area
    static func inside(_ area: Area) -> [Patch] {
        let points = area.shapes.flatMap { $0 }.map(MKMapPoint.init)
        guard let west = points.map(\.x).min(), let east = points.map(\.x).max(), let north = points.map(\.y).min(), let south = points.map(\.y).max() else { return [] }
        var list: [Patch] = []
        for x in Int32(west / size)...Int32(east / size) {
            for y in Int32(north / size)...Int32(south / size) where area.contains(seed(Patch(x: x, y: y)).coordinate) { list.append(Patch(x: x, y: y)) }
        }
        return list
    }
}

extension Place {
    /// How much of the map clears when you get here, in metres. The higher you stand, the further you see.
    var sight: Double {
        switch category {
        case .hill: 10_000
        case .castle: 5000
        case .bird, .flower: 4000
        case .built where symbol == "light.beacon.max": 9000
        case _ where symbol == "mountain.2": 8000
        default: 3000
        }
    }
}

final class MistOverlay: NSObject, MKOverlay {
    let coordinate = CLLocationCoordinate2D(latitude: 57, longitude: -4)
    let boundingMapRect = MKMapRect.world
}

/// Draws the mist, then takes it away wherever you have been.
final class MistRenderer: MKOverlayRenderer {
    private struct Clear { let bounds: MKMapRect; let path: CGPath }
    private let lock = NSLock()
    private var shapes: [Patch: Clear] = [:]
    private let cloud = UIImage(named: "mist.png")?.cgImage
    private let soft = 420 * Patches.metre

    /// Give it what is clear now. Only the ground that changed is drawn again.
    func set(_ patches: Set<Patch>) {
        lock.lock()
        let old = Set(shapes.keys)
        lock.unlock()
        guard old != patches else { return }
        var changed = MKMapRect.null
        var fresh: [Patch: Clear] = [:]
        for patch in patches.subtracting(old) {
            let outline = Patches.outline(patch)
            guard let first = outline.first else { continue }
            let path = CGMutablePath()
            path.move(to: CGPoint(x: first.x, y: first.y))
            for p in outline.dropFirst() { path.addLine(to: CGPoint(x: p.x, y: p.y)) }
            path.closeSubpath()
            let box = path.boundingBox
            let bounds = MKMapRect(x: box.minX, y: box.minY, width: box.width, height: box.height)
            fresh[patch] = Clear(bounds: bounds, path: path)
            changed = changed.union(bounds)
        }
        lock.lock()
        for gone in old.subtracting(patches) { if let was = shapes.removeValue(forKey: gone) { changed = changed.union(was.bounds) } }
        shapes.merge(fresh) { _, new in new }
        lock.unlock()
        if !changed.isNull { setNeedsDisplay(changed.insetBy(dx: -soft * 3, dy: -soft * 3)) }
    }

    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in context: CGContext) {
        let area = rect(for: mapRect)
        context.setFillColor(gray: 0.85, alpha: 0.84)
        context.fill(area)
        if let cloud {
            let step = 1024 / Double(zoomScale)
            var y = (mapRect.minY / step).rounded(.down) * step
            while y < mapRect.maxY {
                var x = (mapRect.minX / step).rounded(.down) * step
                while x < mapRect.maxX {
                    context.draw(cloud, in: rect(for: MKMapRect(x: x, y: y, width: step, height: step)))
                    x += step
                }
                y += step
            }
        }
        let edge = max(soft, 5 / Double(zoomScale))
        let near = mapRect.insetBy(dx: -edge * 1.5, dy: -edge * 1.5)
        lock.lock()
        let here = shapes.values.filter { $0.bounds.intersects(near) }
        lock.unlock()
        guard !here.isEmpty else { return }
        let all = CGMutablePath()
        let origin = point(for: MKMapPoint(x: 0, y: 0))
        let shift = CGAffineTransform(translationX: origin.x, y: origin.y)
        for item in here { all.addPath(item.path, transform: shift) }
        context.setBlendMode(.destinationOut)
        context.setLineJoin(.round)
        context.setStrokeColor(gray: 0, alpha: 0.24)
        // Wide and faint first, then narrower, so the edge fades
        for width in [2.0, 1.6, 1.25, 0.9, 0.6, 0.3] {
            context.setLineWidth(edge * width)
            context.addPath(all)
            context.strokePath()
        }
        context.setFillColor(gray: 0, alpha: 1)
        context.addPath(all)
        context.fillPath()
    }
}

/// Hill shading, so the shape of the land shows at every zoom.
final class ShadeOverlay: MKTileOverlay {
    private let data: Data
    private let index: [String: [Int]]
    private let start: Int
    private static let empty: Data = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).pngData { _ in }

    init(named name: String) {
        let file = Bundle.main.url(forResource: name, withExtension: "bin").flatMap { try? Data(contentsOf: $0, options: .mappedIfSafe) } ?? Data()
        var length = 0
        if file.count > 4 { length = Int(file[0]) | Int(file[1]) << 8 | Int(file[2]) << 16 | Int(file[3]) << 24 }
        index = length > 0 ? (try? JSONDecoder().decode([String: [Int]].self, from: file.subdata(in: 4..<4 + length))) ?? [:] : [:]
        data = file
        start = 4 + length
        super.init(urlTemplate: nil)
        canReplaceMapContent = false
        minimumZ = 5
        maximumZ = 17
        tileSize = CGSize(width: 256, height: 256)
    }

    override func loadTile(at path: MKTileOverlayPath, result: @escaping (Data?, Error?) -> Void) {
        for up in 0...7 {
            let z = path.z - up
            guard z >= 5, let found = index["\(z)/\(path.x >> up)/\(path.y >> up)"] else { continue }
            let png = data.subdata(in: start + found[0]..<start + found[0] + found[1])
            if up == 0 { result(png, nil); return }
            guard let whole = UIImage(data: png)?.cgImage else { break }
            let side = CGFloat(whole.width) / CGFloat(1 << up)
            let part = CGRect(x: CGFloat(path.x & ((1 << up) - 1)) * side, y: CGFloat(path.y & ((1 << up) - 1)) * side, width: side, height: side)
            guard let cut = whole.cropping(to: part) else { break }
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let size = CGSize(width: 256, height: 256)
            result(UIGraphicsImageRenderer(size: size, format: format).pngData { context in
                context.cgContext.interpolationQuality = .high
                UIImage(cgImage: cut).draw(in: CGRect(origin: .zero, size: size))
            }, nil)
            return
        }
        result(Self.empty, nil)
    }
}
