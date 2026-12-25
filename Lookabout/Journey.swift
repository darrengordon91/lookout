import CoreLocation
import SwiftUI

/// Where you have been. Only kept on this phone.
final class Journey: ObservableObject {
    struct Step: Codable { var latitude: Double; var longitude: Double; var newTrail: Bool; var date: Date }
    private struct Saved: Codable { var visited: [String: Date]; var steps: [Step] }

    @Published private(set) var visited: [String: Date] = [:]
    @Published private(set) var steps: [Step] = []
    @Published var following: String?
    @Published var arrived: Place?
    private let file = URL.documentsDirectory.appending(path: "journey.json")

    init() {
        if let data = try? Data(contentsOf: file), let saved = try? JSONDecoder().decode(Saved.self, from: data) {
            visited = saved.visited
            steps = saved.steps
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

    private func append(_ location: CLLocation, newTrail: Bool) {
        steps.append(Step(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, newTrail: newTrail, date: location.timestamp))
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(Saved(visited: visited, steps: steps)) { try? data.write(to: file, options: .atomic) }
    }
}
