import CoreLocation
import SwiftUI

/// Parts of the map. Level 0 covers Scotland, level 1 covers Assynt and the Borders valleys.
/// Coasts and council lines come from open boundary data. The lines inside Assynt are ours.
struct Area: Identifiable, Decodable {
    let id: String
    let name: String
    let level: Int
    let lat: Double
    let lon: Double
    let rings: [[[Double]]]

    var centre: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lon) }
    /// Where the name goes, clear of the mountains
    var label: CLLocationCoordinate2D {
        let spots = ["quinag": (58.238, -5.14), "inchnadamph": (58.185, -4.90), "suilven": (58.092, -5.10), "coigach": (58.022, -5.13), "melrose": (55.612, -2.70)]
        guard let spot = spots[id] else { return centre }
        return CLLocationCoordinate2D(latitude: spot.0, longitude: spot.1)
    }
    var shapes: [[CLLocationCoordinate2D]] { rings.map { $0.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) } } }

    var places: [Place] {
        level == 1 ? Region.local.filter { Within.area[$0.id] == id }
                   : Region.places.filter { $0.kind.hasSuffix(id) || (id == "Highlands" && $0.id == "ardvreck") }
    }

    /// The one-of-a-kind finds in this part
    var secrets: [Find] {
        let here = Set(places.map(\.id))
        return FindSet.secret.finds.filter { !here.isDisjoint(with: $0.places) }
    }

    func contains(_ point: CLLocationCoordinate2D) -> Bool {
        rings.contains { ring in
            var inside = false
            var j = ring.count - 1
            for i in ring.indices {
                let a = ring[i], b = ring[j]
                if (a[0] > point.latitude) != (b[0] > point.latitude),
                   point.longitude < (b[1] - a[1]) * (point.latitude - a[0]) / (b[0] - a[0]) + a[1] { inside.toggle() }
                j = i
            }
            return inside
        }
    }
}

enum Areas {
    static let all: [Area] = {
        guard let url = Bundle.main.url(forResource: "areas", withExtension: "json"), let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Area].self, from: data)) ?? []
    }()
    static let scotland = all.filter { $0.level == 0 }
    static let assynt = all.filter { $0.level == 1 }
}
