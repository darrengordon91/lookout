import CoreLocation

/// Where a 3D view is seen from. Angle 0 looks from the south, and goes round through the east.
struct Pose: Hashable {
    var angle: Float
    var tilt: Float
    var distance: Float
    var height: Float = 0.08
    var ice: Double = 0
    /// Nought is day, one is night
    var night: Float = 0
    var fire: Float = 0
}

struct Bar: Hashable {
    let value: Double
    let figure: String
    let label: String
}

struct Spot: Hashable {
    let latitude: Double
    let longitude: Double
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
}

/// What is behind the words in each part of a story.
enum Backdrop: Hashable {
    /// Turn slowly round the real ground
    case ground(Spot, distance: Double, heading: Double, pitch: Double)
    /// Pull right out, and draw where they went
    case voyage([Spot], centre: Spot, distance: Double)
    case photo(Int)
    /// The photo of something you can collect here
    case find(String)
    case relief(Pose, then: Pose?)
    case model(Pose, then: Pose?)
    /// Things side by side, drawn to one scale
    case bars([Bar])
    case lighthouse
    case thrust
    case dots(Int, String)
}

enum Tell {
    static func backdrop(for place: Place, page: Int) -> Backdrop {
        if let set = chosen[place.id], set.indices.contains(page) { return set[page] }
        return page.isMultiple(of: 2) ? around(place, page) : .photo(page / 2 + 1)
    }

    /// The real ground, from a different side each time
    static func around(_ place: Place, _ page: Int) -> Backdrop {
        let far = Double(place.photoRadius > 600 ? 5200 : place.category == .castle ? 700 : 1300)
        return .ground(Spot(latitude: place.latitude, longitude: place.longitude), distance: far, heading: Double(40 + page * 75), pitch: 64)
    }

    private static let west: Float = -1.83
    private static let chosen: [String: [Backdrop]] = [
        "polishmap": [
            .ground(Spot(latitude: 55.71219, longitude: -3.2169), distance: 420, heading: 20, pitch: 50),
            .voyage([Spot(latitude: 50.06, longitude: 19.94), Spot(latitude: 55.712, longitude: -3.217)], centre: Spot(latitude: 53.5, longitude: 8), distance: 3_600_000),
            .bars([Bar(value: 5, figure: "5", label: "Hills on the map"), Bar(value: 1, figure: "1", label: "How tall they should be")]),
            .photo(0)
        ],
        "stobo": [.photo(0), .find("jougs"), .find("merlinglass")],
        "lynekirk": [.find("adam"), .photo(0)],
        "viaduct": [.photo(0), .ground(Spot(latitude: 55.64921, longitude: -3.22061), distance: 700, heading: 200, pitch: 66)],
        "tunnel": [.photo(0), .find("darkest")],
        "crosskirk": [
            .photo(0),
            .voyage([Spot(latitude: 36.26, longitude: 29.98), Spot(latitude: 55.654, longitude: -3.193)], centre: Spot(latitude: 47, longitude: 14), distance: 7_000_000),
            .photo(1)
        ],
        "merlin": [
            .ground(Spot(latitude: 55.59666, longitude: -3.37567), distance: 3200, heading: 150, pitch: 70),
            .ground(Spot(latitude: 55.59666, longitude: -3.37567), distance: 900, heading: 60, pitch: 62),
            .ground(Spot(latitude: 55.59666, longitude: -3.37567), distance: 1800, heading: 300, pitch: 66),
            .photo(1)
        ],
        "ardvreck": [
            .ground(Spot(latitude: 58.16645, longitude: -4.99394), distance: 2600, heading: 110, pitch: 70),
            .photo(1),
            .model(Pose(angle: 0.45, tilt: 0.12, distance: 62, height: 7.5), then: Pose(angle: 1.5, tilt: 0.3, distance: 48, height: 7.5)),
            .ground(Spot(latitude: 58.16398, longitude: -4.98685), distance: 700, heading: 200, pitch: 62),
            .photo(2),
            .ground(Spot(latitude: 58.1690, longitude: -5.0010), distance: 4200, heading: 285, pitch: 76)
        ],
        "broch": [
            .model(Pose(angle: 2.3, tilt: 0.1, distance: 58, height: 4.6), then: Pose(angle: 3.0, tilt: 0.16, distance: 46, height: 4.6)),
            .photo(0),
            .model(Pose(angle: -0.55, tilt: 0.5, distance: 40, height: 3), then: Pose(angle: -0.45, tilt: 0.75, distance: 24, height: 1)),
            .ground(Spot(latitude: 58.19555, longitude: -5.34214), distance: 900, heading: 60, pitch: 66),
            .model(Pose(angle: -0.6, tilt: 0.2, distance: 34, height: 4), then: Pose(angle: 0.4, tilt: 0.4, distance: 44, height: 4.6))
        ],
        "split": [
            .bars([Bar(value: 3000, figure: "3,000 million", label: "Grey gneiss"), Bar(value: 1000, figure: "1,000 million", label: "Red sandstone"), Bar(value: 540, figure: "540 million", label: "White quartzite")]),
            .photo(0),
            .ground(Spot(latitude: 58.18552, longitude: -5.33876), distance: 700, heading: 60, pitch: 66),
            .photo(1)
        ],
        "stoer": [
            .lighthouse,
            .bars([Bar(value: 14, figure: "14 m", label: "The tower"), Bar(value: 59, figure: "59 m", label: "The light, above the sea")]),
            .photo(0)
        ],
        "bothy": [
            .photo(0),
            .voyage([Spot(latitude: 58.187, longitude: -5.335), Spot(latitude: 45.68, longitude: -62.71)], centre: Spot(latitude: 54, longitude: -34), distance: 15_000_000),
            .voyage([Spot(latitude: -34.93, longitude: 138.6), Spot(latitude: -35.98, longitude: 174.45)], centre: Spot(latitude: -34, longitude: 156), distance: 13_000_000),
            .ground(Spot(latitude: 58.18717, longitude: -5.33466), distance: 1400, heading: 300, pitch: 68)
        ],
        "bonecaves": [
            .bars([Bar(value: 47000, figure: "47,000", label: "Reindeer here"), Bar(value: 5000, figure: "Under 5,000", label: "The pyramids"), Bar(value: 4500, figure: "4,500", label: "People buried here")]),
            .photo(0),
            .ground(Spot(latitude: 58.10834, longitude: -4.94156), distance: 1500, heading: 120, pitch: 66),
            .photo(1)
        ],
        "oldman": [
            .bars([Bar(value: 60, figure: "60 m", label: "The Old Man"), Bar(value: 14, figure: "14 m", label: "Stoer lighthouse")]),
            .photo(0)
        ],
        "eas": [
            .bars([Bar(value: 200, figure: "200 m", label: "This waterfall"), Bar(value: 60, figure: "60 m", label: "Old Man of Stoer"), Bar(value: 14, figure: "14 m", label: "Stoer lighthouse")]),
            .photo(0)
        ],
        "kylesku": [
            .model(Pose(angle: 1.0, tilt: 0.05, distance: 21, height: 1.7, night: 0.3), then: Pose(angle: 0.45, tilt: 0.14, distance: 34, height: 1.7, night: 0.3)),
            .voyage([Spot(latitude: 58.257, longitude: -5.027), Spot(latitude: 69.93, longitude: 23.05)], centre: Spot(latitude: 64.8, longitude: 6), distance: 5_500_000),
            .bars([Bar(value: 250, figure: "250 m", label: "The Tirpitz, about"), Bar(value: 15.7, figure: "16 m", label: "One X-craft")]),
            .photo(0)
        ],
        "calda": [
            .model(Pose(angle: -1.15, tilt: 0.13, distance: 50, height: 5.0, night: 0.8), then: Pose(angle: -0.75, tilt: 0.16, distance: 46, height: 5.0, night: 0.8)),
            .model(Pose(angle: -0.5, tilt: 0.3, distance: 54, height: 5.2), then: Pose(angle: 0.3, tilt: 0.34, distance: 50, height: 5.2)),
            .model(Pose(angle: -1.3, tilt: 0.08, distance: 48, height: 5.4, night: 1, fire: 1), then: Pose(angle: -0.9, tilt: 0.12, distance: 52, height: 5.4, night: 1, fire: 1))
        ],
        "knockan": [
            .photo(0),
            .ground(Spot(latitude: 58.03887, longitude: -5.06212), distance: 2200, heading: 60, pitch: 70),
            .thrust
        ],
        "crofters": [
            .ground(Spot(latitude: 58.24031, longitude: -5.22994), distance: 14000, heading: 120, pitch: 66),
            .dots(824, "people sent money"),
            .ground(Spot(latitude: 58.2020, longitude: -5.3300), distance: 5200, heading: 40, pitch: 70),
            .photo(0)
        ],
        "leaderfoot": [.photo(0), .ground(Spot(latitude: 55.60442, longitude: -2.67794), distance: 1100, heading: 20, pitch: 64), .photo(1)],
        "melrose": [.find("pig"), .find("heart"), .photo(0)],
        "beargates": [.find("bears"), .photo(0), .find("bears")],
        "siccar": [.photo(0), .find("join"), .photo(1)],
        "wallace": [.photo(0), .ground(Spot(latitude: 55.58619, longitude: -2.64953), distance: 1500, heading: 250, pitch: 68)],
        "greymare": [.photo(0), .find("goat")],
        "lochinver": [
            .ground(Spot(latitude: 58.1570, longitude: -5.2150), distance: 6500, heading: 80, pitch: 70),
            .ground(Spot(latitude: 58.0, longitude: -4.75), distance: 170000, heading: 0, pitch: 45),
            .ground(Spot(latitude: 49.5, longitude: -5.5), distance: 3_200_000, heading: 0, pitch: 0)
        ],
        "Suilven": [
            .relief(Pose(angle: -1.83, tilt: 0.12, distance: 2.3, height: 0.14), then: Pose(angle: -1.5, tilt: 0.2, distance: 2.1, height: 0.14)),
            .relief(Pose(angle: 0.5, tilt: 0.3, distance: 2.6), then: Pose(angle: 0.9, tilt: 0.3, distance: 2.6, ice: 1)),
            .relief(Pose(angle: -1.83, tilt: 0.09, distance: 2.0, height: 0.16), then: Pose(angle: -3.4, tilt: 0.12, distance: 2.3, height: 0.14)),
            .photo(1)
        ],
        "Canisp": [
            .relief(Pose(angle: 0.6, tilt: 0.16, distance: 2.3, height: 0.12), then: Pose(angle: 0.1, tilt: 0.2, distance: 2.3, height: 0.12)),
            .relief(Pose(angle: -2.0, tilt: 0.25, distance: 2.4), then: Pose(angle: -1.6, tilt: 0.4, distance: 1.7, height: 0.18)),
            .photo(1),
            .ground(Spot(latitude: 58.118, longitude: -5.09), distance: 14000, heading: 100, pitch: 70)
        ],
        "Quinag": [
            .relief(Pose(angle: -1.2, tilt: 0.14, distance: 2.4, height: 0.12), then: Pose(angle: -0.8, tilt: 0.16, distance: 2.2, height: 0.12)),
            .relief(Pose(angle: 0, tilt: 0.5, distance: 2.8), then: Pose(angle: 0, tilt: 1.25, distance: 3.0)),
            .relief(Pose(angle: 2.6, tilt: 0.3, distance: 2.4), then: Pose(angle: 3.2, tilt: 0.3, distance: 1.8, height: 0.12))
        ],
        "Stac Pollaidh": [
            .relief(Pose(angle: 0.2, tilt: 0.28, distance: 2.5), then: Pose(angle: 0.7, tilt: 0.28, distance: 2.5, ice: 1)),
            .photo(1)
        ],
        "Ben More Assynt": [
            .relief(Pose(angle: -0.4, tilt: 0.2, distance: 2.3, height: 0.12), then: nil),
            .photo(0),
            .ground(Spot(latitude: 58.1495, longitude: -4.9790), distance: 2600, heading: 110, pitch: 68)
        ],
        "Conival": [
            .relief(Pose(angle: -1.5, tilt: 0.25, distance: 2.4, height: 0.12), then: Pose(angle: -0.9, tilt: 0.35, distance: 2.4, height: 0.12)),
            .ground(Spot(latitude: 58.05, longitude: -4.6), distance: 260000, heading: 0, pitch: 30),
            .photo(1)
        ],
        "Cùl Mòr": [
            .ground(Spot(latitude: 58.058, longitude: -5.117), distance: 9000, heading: 330, pitch: 72),
            .relief(Pose(angle: 1.9, tilt: 0.16, distance: 2.3, height: 0.14), then: Pose(angle: 1.2, tilt: 0.3, distance: 2.3, height: 0.12))
        ]
    ]
}
