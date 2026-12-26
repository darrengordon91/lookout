import CoreLocation
import SwiftUI
import UIKit

/// Where you have been. Only kept on this phone.
final class Journey: ObservableObject {
    struct Step: Codable { var latitude: Double; var longitude: Double; var newTrail: Bool; var date: Date }
    private struct Saved: Codable { var visited: [String: Date]; var steps: [Step]; var found: [String: Date]? }

    @Published private(set) var visited: [String: Date] = [:]
    @Published private(set) var steps: [Step] = []
    @Published private(set) var found: [String: Date] = [:]
    private var pictures: [String: UIImage] = [:]
    @Published var following: String?
    enum Tab { case map, adventures, collection }
    @Published var tab = Tab.map
    /// The kind of day you picked
    @Published var adventure: String? { didSet { UserDefaults.standard.set(adventure, forKey: "adventure") } }
    @Published var arrived: Place?
    private let file = URL.documentsDirectory.appending(path: "journey.json")

    init() {
        adventure = UserDefaults.standard.string(forKey: "adventure")
        if let data = try? Data(contentsOf: file), let saved = try? JSONDecoder().decode(Saved.self, from: data) {
            visited = saved.visited
            steps = saved.steps
            found = saved.found ?? [:]
        }
    }

    var target: Place? { Region.places.first { $0.id == following } }

    var trails: [[CLLocationCoordinate2D]] {
        var lines: [[CLLocationCoordinate2D]] = []
        for step in steps {
            let point = CLLocationCoordinate2D(latitude: step.latitude, longitude: step.longitude)
            if step.newTrail || lines.isEmpty { lines.append([point]) } else { lines[lines.count - 1].append(point) }
        }
        return lines.filter { $0.count > 1 }
    }

    func moved(to location: CLLocation) {
        guard location.horizontalAccuracy <= 40 else { return }
        // Walking pace only, so a drive does not count as a trail
        if location.speed < 3 {
            if let last = steps.last {
                let gap = location.distance(from: CLLocation(latitude: last.latitude, longitude: last.longitude))
                if gap > 12 { append(location, newTrail: gap > 250 || location.timestamp.timeIntervalSince(last.date) > 1800) }
            } else {
                append(location, newTrail: true)
            }
        }
        for place in Region.places where visited[place.id] == nil {
            if location.distance(from: CLLocation(latitude: place.latitude, longitude: place.longitude)) < (place.reach ?? (place.category == .castle ? 140 : 90)) {
                visited[place.id] = Date()
                arrived = place
                if following == place.id { following = nil }
                save()
            }
        }
    }

    func setVisited(_ place: Place, _ been: Bool) {
        visited[place.id] = been ? Date() : nil
        save()
    }

    func setFound(_ find: Find, _ yes: Bool) {
        found[find.id] = yes ? Date() : nil
        if !yes {
            pictures[find.id] = nil
            try? FileManager.default.removeItem(at: Self.file(find))
        }
        save()
    }

    /// Your own photo of something you found
    func keep(_ image: UIImage, for find: Find) {
        let scale = min(1, 1600 / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        try? small.jpegData(compressionQuality: 0.85)?.write(to: Self.file(find))
        pictures[find.id] = small
        if found[find.id] == nil { found[find.id] = Date() } else { objectWillChange.send() }
        save()
    }

    func photo(of find: Find) -> UIImage? {
        guard found[find.id] != nil else { return nil }
        if let known = pictures[find.id] { return known }
        guard let image = UIImage(contentsOfFile: Self.file(find).path) else { return nil }
        pictures[find.id] = image
        return image
    }

    private static func file(_ find: Find) -> URL { URL.documentsDirectory.appending(path: "found-\(find.id).jpg") }

    private func append(_ location: CLLocation, newTrail: Bool) {
        steps.append(Step(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, newTrail: newTrail, date: location.timestamp))
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(Saved(visited: visited, steps: steps, found: found)) { try? data.write(to: file, options: .atomic) }
    }
}
