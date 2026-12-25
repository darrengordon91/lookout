import CoreLocation
import SwiftUI

// Every fact here comes from a named source. Do not add one without its source.
// Coordinates are converted from surveyed OS grid references (OSGB36 to WGS84, about 5 m).

struct Source: Hashable {
    let title: String
    let url: String
}

struct Hotspot: Identifiable, Hashable {
    let id: Int
    let title: String
    let detail: String
    let x: Float
    let y: Float
    let z: Float
}

struct SiteModel: Hashable {
    let file: String
    let title: String
    let evidence: String
    let centreHeight: Float
    let viewDistance: Float
    let startAngle: Float
    let hotspots: [Hotspot]
}

enum Category: String, CaseIterable, Identifiable {
    case castle = "Castles"
    case built = "Old places"
    case rock = "Rock and shore"
    case wild = "Woods and wildlife"
    case hill = "Hills"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .castle: "crown"
        case .built: "building.columns"
        case .rock: "water.waves"
        case .wild: "leaf"
        case .hill: "mountain.2"
        }
    }
    var colour: Color {
        switch self {
        case .castle: Color(red: 0.60, green: 0.18, blue: 0.24)
        case .built: Color(red: 0.72, green: 0.36, blue: 0.16)
        case .rock: Color(red: 0.07, green: 0.42, blue: 0.62)
        case .wild: Color(red: 0.20, green: 0.46, blue: 0.24)
        case .hill: Color(red: 0.36, green: 0.36, blue: 0.40)
        }
    }
}

struct Place: Identifiable, Hashable {
    let id: String
    let category: Category
    let name: String
    let kind: String
    let symbol: String
    let latitude: Double
    let longitude: Double
    let gridRef: String
    let intro: String
    let facts: [String]
    let lookFor: [String]
    let care: String
    let model: SiteModel?
    let sources: [Source]
    var wiki: String? = nil
    var number: Int? = nil
    var photoRadius: Int = 250
    var story: [Page] = []
    /// How close counts as being there, in metres
    var reach: Double? = nil
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
}

struct Peak: Identifiable, Hashable {
    let name: String
    let height: Double
    let latitude: Double
    let longitude: Double
    var id: String { name }
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
}

enum Region {
    /// Filled in once their positions have been looked up.
    static var castles: [Place] = []
    static var places: [Place] { assynt + castles.filter { $0.wiki != "Ardvreck Castle" } }

    static let assynt: [Place] = first + Assynt.more

    private static let first: [Place] = [
        Place(
            id: "ardvreck", category: .castle, name: "Ardvreck Castle", kind: "Tower house", symbol: "crown",
            latitude: 58.16645, longitude: -4.99394, gridRef: "NC 23982 23642",
            intro: "A stronghold of the MacLeods of Assynt, on a rocky point in Loch Assynt. It has been a ruin for centuries. You can stand it back up.",
            facts: [
                "The first tower was probably built around 1500. The part that survives measures about 12 by 10 metres.",
                "Holes for floor beams suggest it had four levels, with a stair tower at the south-east corner.",
                "It was probably rebuilt in the 1590s, when a square upper tower was added on top of the round one."
            ],
            lookFor: [
                "Holes in the wall where wooden floors used to sit",
                "Two stone arches",
                "What is left of the round stair tower",
                "A place where the stonework changes",
                "A low bank across the neck of land"
            ],
            care: "Look from outside. The walls are fragile. Loch levels can cover part of the way out, so check before you cross.",
            model: SiteModel(
                file: "ardvreck", title: "Ardvreck, about 1600",
                evidence: "Known: the 12 by 10 metre plan, four levels, the round stair tower with its square top, the small corbelled turret. Our best guess: the exact height, windows, roof and chimneys.",
                centreHeight: 7.5, viewDistance: 58, startAngle: 0.45,
                hotspots: [
                    Hotspot(id: 1, title: "Stair tower", detail: "The round tower held the stair. Its lower part is what you can still see best today.", x: 7.6, y: 5.5, z: 7.6),
                    Hotspot(id: 2, title: "Square on top of round", detail: "Stones called corbels step outwards so a square room could sit on a round tower.", x: 7.2, y: 12.2, z: 8.0),
                    Hotspot(id: 3, title: "Vaulted ground floor", detail: "The ground floor had stone vaults and narrow openings. It is the part that lasted.", x: -3.0, y: 1.2, z: 5.1),
                    Hotspot(id: 4, title: "Main hall", detail: "Records describe the floor above the vaults as the hall, which was also vaulted.", x: -3.0, y: 4.8, z: 5.1),
                    Hotspot(id: 5, title: "Roof", detail: "No roof survives. This one follows other Scottish tower houses of the time.", x: -2.0, y: 14.0, z: 2.4)
                ]),
            sources: [
                Source(title: "Historic Assynt: Ardvreck Castle", url: "https://historicassynt.org/explore-assynts-heritage/ardvreck-castle/"),
                Source(title: "Highland HER: MHG12103", url: "https://her.highland.gov.uk/monument/MHG12103"),
                Source(title: "Canmore: site 4660", url: "https://canmore.org.uk/site/4660"),
                Source(title: "Countryfile: the legend of Eimhir", url: "https://www.countryfile.com/historic-places/ardvreck-castle-scotland")
            ], wiki: "Ardvreck Castle", number: 1, photoRadius: 200, story: Stories.ardvreck),
        Place(
            id: "broch", category: .built, name: "Clachtoll Broch", kind: "Iron Age tower", symbol: "circle.circle",
            latitude: 58.19555, longitude: -5.34214, gridRef: "NC 03670 27842",
            intro: "A round stone tower where people lived about 2,000 years ago. It burned and fell in, and everything inside was sealed under the rubble until 2017.",
            facts: [
                "It is 16.8 metres across, with walls about 4 metres thick and no mortar.",
                "Most dated finds from the dig fall between 50 BC and AD 50. After that it burned down.",
                "Diggers found stone lamps, an antler comb, spindle whorls and iron tools.",
                "A knocking stone, used for preparing grain, was found still filled with burned grain.",
                "Historic Assynt's chairman has said it may have stood about 13 metres high."
            ],
            lookFor: [
                "The big triangular stone over the door",
                "Small rooms hidden inside the wall, by the entrance",
                "Steps inside the wall",
                "How the stones hold together without any mortar",
                "The side the sea has taken away"
            ],
            care: "It stands on rocks above the sea. Stay off the walls, and keep back from the edge.",
            model: SiteModel(
                file: "broch", title: "Clachtoll, about 2,000 years ago",
                evidence: "Known: the width, wall thickness, north-east door, triangular lintel and rooms inside the wall. Our best guess: the height, the upper floor and the timber. The roof is left off because nobody knows what it looked like. The gap is cut away so you can see in.",
                centreHeight: 4.6, viewDistance: 60, startAngle: -0.55,
                hotspots: [
                    Hotspot(id: 1, title: "Two walls, not one", detail: "Brochs have an inner and an outer wall with a gap between them, tied together by flat stones.", x: -0.3, y: 7.0, z: 6.6),
                    Hotspot(id: 2, title: "Hearth", detail: "The 2017 dig uncovered a hearth inside the tower. This is roughly where it was.", x: 0, y: 0.4, z: 0),
                    Hotspot(id: 3, title: "Ledge", detail: "A stone ledge runs round the inside wall. It probably carried a wooden floor.", x: 2.6, y: 2.7, z: 2.2),
                    Hotspot(id: 4, title: "The door", detail: "The way in faces north-east. A huge triangular stone sits above it and is still there today.", x: 6.1, y: 2.3, z: -6.1)
                ]),
            sources: [
                Source(title: "Historic Environment Scotland: SM1831", url: "https://portal.historicenvironment.scot/designation/SM1831"),
                Source(title: "Current Archaeology: Iron Age glimpse", url: "https://archaeology.co.uk/articles/features/a-unique-glimpse-into-the-iron-age.htm"),
                Source(title: "AOC Archaeology: the finds", url: "https://www.aocarchaeology.com/key-projects/clachtoll-finds"),
                Source(title: "Archaeology Magazine: 2017 dig", url: "https://archaeology.org/news/2017/08/30/170830-scotland-clachtoll-broch/"),
                Source(title: "Megalithic Portal: height estimate", url: "https://www.megalithic.co.uk/article.php?sid=913669681")
            ], photoRadius: 150, story: Stories.broch),
        Place(
            id: "split", category: .rock, name: "The Split Rock", kind: "Sea stack", symbol: "mountain.2",
            latitude: 58.18552, longitude: -5.33876, gridRef: "NC 03813 26716",
            intro: "A huge slab of red sandstone standing on its own at the edge of Clachtoll Beach. Its Gaelic name is A' Chlach Thuill.",
            facts: [
                "The rock is Torridonian sandstone. Beside it on the beach is much older grey Lewisian gneiss.",
                "Nobody is quite sure how it got here. One record says a piece of cliff slid down. Some geology books say it is the end of an arch that fell in.",
                "Next to it are the remains of a fort whose stones were melted by fire. It is called vitrified walling."
            ],
            lookFor: [
                "Red rock and grey rock on the same beach",
                "The slanting layers in the red rock",
                "Cracks in the sandstone that look like dried mud",
                "Which story you believe: did it slide, or was it an arch?"
            ],
            care: "Check the tide. Keep back from the edges, and do not climb on the rock.",
            model: nil,
            sources: [
                Source(title: "The Prophecies of the Brahan Seer", url: "https://www.gutenberg.org/ebooks/57840"),
                Source(title: "Canmore: A' Chlach Thuill", url: "https://canmore.org.uk/site/140944/a-chlach-thuill"),
                Source(title: "Geograph: the arch explanation", url: "https://www.geograph.org.uk/photo/5779527"),
                Source(title: "Assynt Wildlife: place-names of Assynt", url: "https://www.assyntwildlife.org.uk/wp-content/uploads/2022/03/A-rickle-of-stones.-A-name-on-a-map-The-Place-names-of-Assynt-GG-Smith-REDUX-2.0-CALLP.pdf"),
                Source(title: "Eat Sleep Wild: Geopark geotour", url: "https://eatsleepwild.com/geotour-of-the-north-west-highlands-geopark/")
            ], photoRadius: 250, story: Stories.split),
        Place(
            id: "bothy", category: .built, name: "Clachtoll Salmon Bothy", kind: "Old fishing station", symbol: "fish",
            latitude: 58.18717, longitude: -5.33466, gridRef: "NC 04063 26888",
            intro: "A small stone building above the beach where salmon fishermen worked.",
            facts: [
                "Fishermen used it in the 1800s and 1900s. The salmon station closed in 1994.",
                "The catch was kept cold in an ice house a little to the north-east.",
                "There is a display inside about how it worked."
            ],
            lookFor: [
                "The ice house, dug into the ground nearby",
                "Two different beaches, one on each side",
                "A good place to stand and see the sea"
            ],
            care: "Winter opening is not confirmed. Keep back from the rocks at the shore.",
            model: nil,
            sources: [
                Source(title: "Scottish Geology Trust: Clachtoll walk", url: "https://geoguide.scottishgeologytrust.org/page/4236"),
                Source(title: "Undiscovered Scotland: Clachtoll", url: "https://undiscoveredscotland.co.uk/lochinver/clachtoll/index.html"),
                Source(title: "Te Ara: Norman McLeod", url: "https://teara.govt.nz/en/biographies/1m39/mcleod-norman"),
                Source(title: "Gazetteer for Scotland: Norman MacLeod", url: "https://www.scottish-places.info/scotgaz/people/famousfirst1524.html")
            ], photoRadius: 150, story: Stories.bothy),
        Place(
            id: "stoer", category: .built, name: "Stoer Head Lighthouse", kind: "Lighthouse", symbol: "light.beacon.max",
            latitude: 58.24002, longitude: -5.40257, gridRef: "NC 00370 32967",
            intro: "A white lighthouse on the cliffs at the end of a single-track road.",
            facts: [
                "David and Thomas Stevenson built it in 1870.",
                "The tower is only 14 metres high, but the cliff lifts its light to 59 metres above the sea.",
                "Keepers and their families lived here until it became automatic in 1978.",
                "It flashes white once every 15 seconds."
            ],
            lookFor: [
                "The flash. Count to 15 and wait for the next one",
                "The black top and the white tower",
                "Birds sitting out on the cliffs",
                "How far out to sea you can see"
            ],
            care: "There are high cliffs and no barrier in places. Hold hands, stay well back, and do not go in strong wind.",
            model: nil,
            sources: [
                Source(title: "Undiscovered Scotland: Stoer Head Lighthouse", url: "https://www.undiscoveredscotland.co.uk/lochinver/stoerhead/index.html"),
                Source(title: "Highland HER: MHG12216", url: "https://her.highland.gov.uk/Monument/MHG12216"),
                Source(title: "Wikipedia: Stoer Head Lighthouse", url: "https://en.wikipedia.org/wiki/Stoer_Head_Lighthouse"),
                Source(title: "Undiscovered Scotland: Stoer Head", url: "https://undiscoveredscotland.co.uk/lochinver/stoerhead/index.html")
            ], photoRadius: 250, story: Stories.stoer),
        Place(
            id: "hermit", category: .built, name: "Hermit's Castle", kind: "Concrete folly", symbol: "square.stack.3d.up",
            latitude: 58.16858, longitude: -5.31345, gridRef: "NC 05208 24758",
            intro: "A tiny concrete building on the rocks beside Achmelvich Beach. It is often called the smallest castle in Europe.",
            facts: [
                "David Scott, an architect from Norwich, built it in 1950.",
                "He is said to have spent only one weekend in it once it was finished.",
                "It was cast in concrete on the spot. The glass and the door have gone."
            ],
            lookFor: [
                "Small square holes down one side",
                "A very narrow way in",
                "Where the concrete ends and the rock begins",
                "White sand and grey rock side by side"
            ],
            care: "The rocks are uneven and slippery when wet. Go slowly and hold hands.",
            model: nil,
            sources: [
                Source(title: "Highland HER: MHG51109", url: "https://her.highland.gov.uk/monument/MHG51109"),
                Source(title: "Canmore: site 314880", url: "https://canmore.org.uk/site/314880"),
                Source(title: "Undiscovered Scotland: Hermit's Castle", url: "https://www.undiscoveredscotland.co.uk/lochinver/hermitscastle"),
                Source(title: "Countryfile: Hermit's Castle", url: "https://www.countryfile.com/directory/scotland/hermits-castle-achmelvich")
            ], photoRadius: 120, story: Stories.hermit),
        Place(
            id: "whiteshore", category: .wild, name: "The White Shore", kind: "Woodland walk to a pebble beach", symbol: "leaf",
            latitude: 58.14115, longitude: -5.24134, gridRef: "NC 093 215 (car park)",
            intro: "A short walk through Culag Woods to a quiet pebble beach. The pin marks the car park where the walk starts.",
            facts: [
                "The beach is named after its gneiss and quartzite pebbles.",
                "The community has looked after the woods since 1995.",
                "Herons live here. If you are quiet at the shore, you may see an otter hunting in the kelp."
            ],
            lookFor: [
                "Pebbles in as many colours as you can find",
                "A heron",
                "Lichen on the tree trunks",
                "Kelp moving in the water",
                "An otter, if you are very quiet"
            ],
            care: "The paths are narrow in places. Keep back from the water, and leave the pebbles where they are.",
            model: nil,
            sources: [
                Source(title: "Culag Community Woodland Trust", url: "https://culagwoods.org.uk/"),
                Source(title: "Plantlife: Culag Woods walk", url: "https://www.plantlife.org.uk/wp-content/uploads/2023/04/Culag-woods-A4web2021.pdf"),
                Source(title: "Wikipedia: Lochinver", url: "https://en.wikipedia.org/wiki/Lochinver")
            ], photoRadius: 900, story: Stories.whiteshore)
    ]

    static let peaks: [Peak] = [
        Peak(name: "Suilven", height: 731, latitude: 58.11500, longitude: -5.13707),
        Peak(name: "Canisp", height: 847, latitude: 58.12064, longitude: -5.05264),
        Peak(name: "Quinag", height: 809, latitude: 58.21506, longitude: -5.05053),
        Peak(name: "Conival", height: 987, latitude: 58.13536, longitude: -4.88398),
        Peak(name: "Ben More Assynt", height: 998, latitude: 58.13831, longitude: -4.85815),
        Peak(name: "Cùl Mòr", height: 849, latitude: 58.05798, longitude: -5.11680),
        Peak(name: "Stac Pollaidh", height: 612, latitude: 58.04400, longitude: -5.20881)
    ]
}
