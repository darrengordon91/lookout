import CoreLocation
import MapKit

/// Places all over Scotland that are looked up by name, like the castles. A name with no position is left off the map.
struct Listed: Hashable {
    let name: String
    let wiki: String
    let category: Category
    init(_ name: String, _ category: Category, wiki: String? = nil) {
        self.name = name
        self.wiki = wiki ?? name
        self.category = category
    }
}

enum Wider {
    static let all: [Listed] = birds + gardens

    private static let birds: [Listed] = [
        Listed("Bass Rock", .bird), Listed("Isle of May", .bird), Listed("Handa Island", .bird, wiki: "Handa, Scotland"), Listed("Abernethy Forest", .bird),
        Listed("Fowlsheugh", .bird), Listed("Troup Head", .bird), Listed("Noss", .bird), Listed("Hermaness", .bird), Listed("Montrose Basin", .bird),
        Listed("St Abb's Head", .bird), Listed("Forvie", .bird, wiki: "Forvie National Nature Reserve"), Listed("Loch of Strathbeg", .bird), Listed("Aberlady Bay", .bird),
        Listed("Loch Leven", .bird, wiki: "Loch Leven (Kinross)"), Listed("Ailsa Craig", .bird), Listed("Staffa", .bird), Listed("Loch of the Lowes", .bird),
        Listed("The Flow Country", .bird, wiki: "Flow Country"), Listed("Insh Marshes", .bird), Listed("Duncansby Head", .bird), Listed("Marwick Head", .bird), Listed("Mousa", .bird),
        Listed("Mersehead", .bird), Listed("Caerlaverock", .bird, wiki: "Caerlaverock National Nature Reserve"), Listed("Loch Garten", .bird)
    ]

    private static let gardens: [Listed] = [
        Listed("Royal Botanic Garden Edinburgh", .flower), Listed("Dawyck Botanic Garden", .flower), Listed("Benmore Botanic Garden", .flower), Listed("Logan Botanic Garden", .flower),
        Listed("Inverewe Garden", .flower), Listed("Crarae Garden", .flower), Listed("Arduaine Garden", .flower), Listed("Branklyn Garden", .flower), Listed("Pitmedden Garden", .flower),
        Listed("Glasgow Botanic Gardens", .flower), Listed("St Andrews Botanic Garden", .flower), Listed("Cruickshank Botanic Garden", .flower), Listed("Little Sparta", .flower),
        Listed("Greenbank Garden", .flower), Listed("Geilston Garden", .flower), Listed("Ben Lawers", .flower), Listed("Keen of Hamar", .flower), Listed("Corrieshalloch Gorge", .flower), Listed("Beinn Eighe", .flower)
    ]
}

extension Region {
    /// The middle of the country, for leaving out a wrong place with the same name
    static func inScotland(_ c: CLLocationCoordinate2D) -> Bool { c.latitude > 54.6 && c.latitude < 61 && c.longitude > -8.8 && c.longitude < -0.6 }

    static func area(at c: CLLocationCoordinate2D) -> String { Areas.scotland.first { $0.contains(c) }?.name ?? "Scotland" }
}

extension Place {
    init?(listed: Listed, entry: World.Entry) {
        let point = CLLocationCoordinate2D(latitude: entry.latitude, longitude: entry.longitude)
        guard Region.inScotland(point) else { return nil }
        self.init(
            id: "wide-" + listed.wiki, category: listed.category, name: listed.name,
            kind: (listed.category == .bird ? "Good for birds, " : "Flowers and plants, ") + Region.area(at: point), symbol: listed.category.symbol,
            latitude: point.latitude, longitude: point.longitude, gridRef: "", intro: entry.intro, facts: [], model: nil,
            sources: entry.page.map { [Source(title: "Wikipedia: " + listed.name + " (CC BY-SA 4.0)", url: $0.absoluteString)] } ?? [],
            wiki: listed.wiki, photoRadius: 1500, story: [], reach: 500)
    }

    /// A beach, from Apple Maps
    init(beach name: String, latitude: Double, longitude: Double, id: String? = nil) {
        let point = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        self.init(
            id: id ?? String(format: "beach-%.3f,%.3f", latitude, longitude), category: .beach, name: name, kind: "Beach, " + Region.area(at: point), symbol: Category.beach.symbol,
            latitude: latitude, longitude: longitude, gridRef: "", intro: "Go when the tide is out. That's when there is most to find.", facts: [], model: nil,
            sources: [Source(title: "Position from Apple Maps", url: "https://maps.apple.com")], photoRadius: 500, story: [], reach: 250)
    }
}

/// Finds the beaches around whatever part of the map you are looking at.
final class BeachFinder {
    private var asked: [MKMapPoint] = []

    func near(_ centre: CLLocationCoordinate2D, metres: Double) async -> [Place] {
        let point = MKMapPoint(centre), span = min(40_000, max(12_000, metres))
        guard Region.inScotland(centre), !asked.contains(where: { $0.distance(to: point) < span * 0.35 }) else { return [] }
        asked.append(point)
        let request = MKLocalPointsOfInterestRequest(center: centre, radius: span)
        request.pointOfInterestFilter = MKPointOfInterestFilter(including: [.beach])
        guard let reply = try? await MKLocalSearch(request: request).start() else { return [] }
        return reply.mapItems.compactMap { item in
            guard let name = item.name, Region.inScotland(item.placemark.coordinate) else { return nil }
            return Place(beach: name, latitude: item.placemark.coordinate.latitude, longitude: item.placemark.coordinate.longitude)
        }
    }
}
