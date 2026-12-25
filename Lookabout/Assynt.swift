import CoreLocation

// Twelve more places in and around Assynt. Every fact comes from a source listed with it.
enum Assynt {
    static let more: [Place] = [p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11]

    private static let p0 = Place(
        id: "Suilven", category: .hill, name: "Suilven", kind: "Mountain, 731 metres", symbol: "mountain.2",
        latitude: 58.115, longitude: -5.13707, gridRef: "",
        intro: "The mountain that stands over Lochinver. From the village it looks like a single great dome. From the side it is a ridge two kilometres long.",
        facts: [
            "The highest top is called Caisteal Liath.",
            "The usual walk starts near Glencanisp Lodge and is about 25 kilometres there and back."
        ],
        lookFor: [
            "The round end, from Lochinver",
            "How the shape changes as you move",
            "Red rock above and grey rock below",
            "Where you would choose to walk up"
        ],
        care: "This is a long, serious mountain day with cliffs near the top. Looking at it from the road counts too.",
        model: nil,
        sources: [
            Source(title: "Wikipedia: Suilven", url: "https://en.wikipedia.org/wiki/Suilven")
        ], wiki: "Suilven", photoRadius: 700, story: Stories.suilven, reach: nil)

    private static let p1 = Place(
        id: "Quinag", category: .hill, name: "Quinag", kind: "Mountain with three tops, 808 metres", symbol: "mountain.2",
        latitude: 58.21506, longitude: -5.05053, gridRef: "NC 209 292",
        intro: "A long mountain in the shape of a Y, between Loch Assynt and Kylesku. The pin marks its highest top, Sàil Gharbh.",
        facts: [
            "The three main tops are Sàil Gharbh, Sàil Ghorm and Spidean Còinich.",
            "The John Muir Trust has looked after it since 2005."
        ],
        lookFor: [
            "Three separate tops",
            "Pale rock on the highest parts",
            "Trees hiding in the gullies",
            "Whether it looks like a bucket to you"
        ],
        care: "A big hill day with steep ground. Check the weather first and tell someone where you are going.",
        model: nil,
        sources: [
            Source(title: "Wikipedia: Quinag", url: "https://en.wikipedia.org/wiki/Quinag")
        ], wiki: "Quinag", photoRadius: 700, story: Stories.quinag, reach: nil)

    private static let p2 = Place(
        id: "Stac Pollaidh", category: .hill, name: "Stac Pollaidh", kind: "Mountain, 612 metres", symbol: "mountain.2",
        latitude: 58.044, longitude: -5.20881, gridRef: "NC 107 106",
        intro: "A small mountain with a wild, broken top, just south of Assynt. You say it 'Stack Polly'.",
        facts: [
            "A path from the car park at Loch Lurgainn goes right round it, about three kilometres.",
            "The true top is at the western end and needs hard scrambling."
        ],
        lookFor: [
            "Faces and animals in the rocks on top",
            "Smooth slopes below and jagged rock above",
            "The path climbing up from the loch"
        ],
        care: "The path round is steep. The rocks along the top are for experienced scramblers.",
        model: nil,
        sources: [
            Source(title: "Wikipedia: Stac Pollaidh", url: "https://en.wikipedia.org/wiki/Stac_Pollaidh")
        ], wiki: "Stac Pollaidh", photoRadius: 600, story: Stories.stac, reach: nil)

    private static let p3 = Place(
        id: "Ben More Assynt", category: .hill, name: "Ben More Assynt", kind: "Mountain, 998 metres", symbol: "mountain.2",
        latitude: 58.13831, longitude: -4.85815, gridRef: "",
        intro: "The highest mountain in Assynt, hidden behind its neighbour Conival. It is also a place of remembrance.",
        facts: [
            "Six airmen who died here in 1941 are buried on the mountain.",
            "They are also remembered at the old churchyard in Inchnadamph."
        ],
        lookFor: [
            "Conival, standing in front",
            "Pale, broken stone on the high ground",
            "The memorial at Inchnadamph churchyard"
        ],
        care: "A remote and serious mountain. The crash site is a war grave. If you ever go there, leave everything as it is.",
        model: nil,
        sources: [
            Source(title: "GOV.UK: memorial for a remote war grave", url: "https://www.gov.uk/government/news/new-granite-memorial-for-uks-remotest-war-grave"),
            Source(title: "Highland HER: MHG30817", url: "https://her.highland.gov.uk/Monument/MHG30817"),
            Source(title: "Peak District Air Accident Research: Anson N9857", url: "https://www.peakdistrictaircrashes.co.uk/crash_sites/scotland/avro-anson-n9857-ben-more-assynt/")
        ], wiki: "Ben More Assynt", photoRadius: 900, story: Stories.benmore, reach: nil)

    private static let p4 = Place(
        id: "bonecaves", category: .rock, name: "The Bone Caves", kind: "Caves near Inchnadamph", symbol: "pawprint",
        latitude: 58.10834, longitude: -4.94156, gridRef: "NC 2678 1704",
        intro: "Small caves high on a crag, where people found the bones of bears, reindeer and a lynx.",
        facts: [
            "More than a thousand pieces of reindeer antler have been found here.",
            "The walk starts from a car park on the A837, south of Inchnadamph."
        ],
        lookFor: [
            "The dark mouths of the caves, high on the crag",
            "Pale limestone, different from the rock by the sea",
            "Where the stream goes",
            "Somewhere a bear might have slept"
        ],
        care: "The last part is steep and can be slippery. Do not dig, and leave anything you find where it is.",
        model: nil,
        sources: [
            Source(title: "Highland HER: MHG11410", url: "https://her.highland.gov.uk/Monument/MHG11410"),
            Source(title: "Britain Express: the Bone Caves", url: "https://www.britainexpress.com/attractions.htm?attraction=5098"),
            Source(title: "Canmore: site 4615", url: "https://canmore.org.uk/site/4615"),
            Source(title: "The Hazel Tree: the Bone Caves", url: "https://thehazeltree.co.uk/2026/06/23/the-bone-caves-of-inchnadamph/"),
            Source(title: "Scottish Geology Trust: Bone Caves", url: "https://geoguide.scottishgeologytrust.org/p/assynt/bgs_assynt_04_bonecaves")
        ], wiki: nil, photoRadius: 350, story: Stories.bonecaves, reach: nil)

    private static let p5 = Place(
        id: "knockan", category: .rock, name: "Knockan Crag", kind: "Nature reserve", symbol: "square.3.layers.3d",
        latitude: 58.03887, longitude: -5.06212, gridRef: "",
        intro: "A cliff where the rocks are the wrong way round. Working out why changed what people know about the whole planet.",
        facts: [
            "Trails start at the Rock Room. The Thrust Trail takes about 30 minutes.",
            "There are sculptures of the two geologists, Peach and Horne."
        ],
        lookFor: [
            "The line where two different rocks meet",
            "A place to put one hand on each",
            "The two geologists",
            "The view to the mountains"
        ],
        care: "The higher trails are steep, with drops. Keep children close.",
        model: nil,
        sources: [
            Source(title: "NatureScot: Knockan Crag", url: "https://www.nature.scot/visit-knockan-crag-nnr-tadhail-creag-chnocain-tearmann-nadair-naiseanta"),
            Source(title: "NatureScot: reserve leaflet", url: "https://nature.scot/doc/knockan-crag-nnr-visiting-reserve-leaflet"),
            Source(title: "Scottish Geology Trust: Knockan Crag", url: "https://scottishgeologytrust.org/geology/51-best-places/knockan-crag/"),
            Source(title: "Wikipedia: Knockan Crag", url: "https://en.wikipedia.org/wiki/Knockan_Crag")
        ], wiki: "Knockan Crag", photoRadius: 400, story: Stories.knockan, reach: nil)

    private static let p6 = Place(
        id: "oldman", category: .rock, name: "The Old Man of Stoer", kind: "Sea stack", symbol: "mountain.2",
        latitude: 58.26139, longitude: -5.3825, gridRef: "NC 016 352",
        intro: "A tower of rock, 60 metres high, standing alone in the sea.",
        facts: [
            "It is Torridonian sandstone, the same kind of red rock as Suilven.",
            "You can walk to see it from Stoer Head Lighthouse."
        ],
        lookFor: [
            "A face, or a figure, in the rock",
            "Birds nesting on the ledges",
            "The gap between the tower and the cliff",
            "Layers in the rock"
        ],
        care: "There are high cliffs with no barriers. Stay well back, hold hands, and do not go in strong wind.",
        model: nil,
        sources: [
            Source(title: "Wikipedia: Old Man of Stoer", url: "https://en.wikipedia.org/wiki/Old_Man_of_Stoer"),
            Source(title: "Trove: Old Man of Stoer", url: "https://www.trove.scot/place/296143"),
            Source(title: "Walking Britain: Point of Stoer", url: "https://www.walkingbritain.co.uk/walk-1266-introduction")
        ], wiki: "Old Man of Stoer", photoRadius: 500, story: Stories.oldman, reach: nil)

    private static let p7 = Place(
        id: "calda", category: .built, name: "Calda House", kind: "Ruined mansion", symbol: "house",
        latitude: 58.16398, longitude: -4.98685, gridRef: "NC 24387 23348",
        intro: "The grand house that replaced Ardvreck Castle. It lasted about eleven years.",
        facts: [
            "It is described as having 14 bedrooms, and fireplaces to go with them.",
            "Historic Assynt finished making the ruin safe in 2004."
        ],
        lookFor: [
            "How many windows you can count",
            "Where the fireplaces were",
            "Ardvreck Castle along the shore",
            "Two pointed gables, side by side"
        ],
        care: "Look from outside and keep off the walls.",
        model: nil,
        sources: [
            Source(title: "Historic Environment Scotland: SM6533", url: "https://portal.historicenvironment.scot/designation/SM6533"),
            Source(title: "Canmore: site 4661", url: "https://canmore.org.uk/site/4661"),
            Source(title: "Historical Marker Database: Calda House sign", url: "https://www.hmdb.org/m.asp?m=127938")
        ], wiki: nil, photoRadius: 200, story: Stories.calda, reach: nil)

    private static let p8 = Place(
        id: "crofters", category: .built, name: "The Crofters' Land", kind: "Thirteen crofting townships", symbol: "figure.2.and.child.holdinghands",
        latitude: 58.24031, longitude: -5.22994, gridRef: "NC 10 32 (middle of the estate)",
        intro: "The coast from Achmelvich round past Stoer and Drumbeg. In 1993 the people who lived and worked here bought it. The pin marks roughly the middle.",
        facts: [
            "It covers about 21,300 acres.",
            "It is now called the North Assynt Estate."
        ],
        lookFor: [
            "Small fields near the houses, and open hill beyond",
            "Sheep on the road",
            "The names of the townships as you pass"
        ],
        care: "People live and work here. Close gates, and keep dogs on a lead near animals.",
        model: nil,
        sources: [
            Source(title: "Open University: Assynt Crofters' Trust", url: "https://www.open.edu/openlearn/mod/oucontent/view.php?id=72116&section=6.4"),
            Source(title: "Scottish Community Alliance: Realisation of the Dream", url: "https://scottishcommunityalliance.org.uk/?p=2658"),
            Source(title: "Press and Journal: 30 years on", url: "https://pressandjournal.co.uk/fp/news/highlands-islands/5318674/historic-assynt-land-buyout-marks-30th-anniversary"),
            Source(title: "Wikipedia: Assynt", url: "https://en.wikipedia.org/wiki/Assynt")
        ], wiki: nil, photoRadius: 2500, story: Stories.crofters, reach: nil)

    private static let p9 = Place(
        id: "lochinver", category: .built, name: "Lochinver", kind: "Fishing village", symbol: "ferry",
        latitude: 58.15016, longitude: -5.24046, gridRef: "NC 094 225",
        intro: "The harbour village at the heart of Assynt, with Suilven standing behind it.",
        facts: [
            "In 2020 it was the fourth largest port in Scotland for whitefish.",
            "Boats from Spain and France land fish here."
        ],
        lookFor: [
            "Suilven, from the shore road",
            "Names and home ports painted on the boats",
            "Ropes, creels and nets",
            "Where the River Inver meets the sea"
        ],
        care: "It is a working harbour. Stay back from the edge, the ropes and the forklifts.",
        model: nil,
        sources: [
            Source(title: "Wikipedia: Lochinver", url: "https://en.wikipedia.org/wiki/Lochinver")
        ], wiki: "Lochinver", photoRadius: 700, story: Stories.lochinver, reach: 1200)

    private static let p10 = Place(
        id: "eas", category: .rock, name: "Eas a' Chual Aluinn", kind: "Waterfall, 200 metres", symbol: "drop",
        latitude: 58.20537, longitude: -4.92711, gridRef: "NC 281 278",
        intro: "The tallest waterfall in the United Kingdom, hidden at the head of a sea loch.",
        facts: [
            "Its fall is 200 metres.",
            "You can see it from a boat from Kylesku in good weather, or by a long, boggy walk."
        ],
        lookFor: [
            "The white line of water from far away",
            "How many steps the water falls in",
            "How the wind moves the water"
        ],
        care: "The top is a sheer drop. The boat is the gentler way to see it. Check that it is running first.",
        model: nil,
        sources: [
            Source(title: "Wikipedia: Eas a' Chual Aluinn", url: "https://en.wikipedia.org/wiki/Eas_a%27_Chual_Aluinn")
        ], wiki: "Eas a' Chual Aluinn", photoRadius: 800, story: Stories.eas, reach: nil)

    private static let p11 = Place(
        id: "kylesku", category: .built, name: "Kylesku", kind: "Bridge and wartime memorial", symbol: "water.waves",
        latitude: 58.25738, longitude: -5.02737, gridRef: "",
        intro: "A curving bridge over deep, dark water. In the war, something secret was going on underneath.",
        facts: [
            "The bridge is 276 metres long. It opened in 1984 and replaced a ferry.",
            "A stone cairn at the north end remembers the submarine crews."
        ],
        lookFor: [
            "The curve of the bridge",
            "The cairn and the picture on its plaque",
            "Quinag, from the far side",
            "How deep the water looks"
        ],
        care: "Use the car park, and take care crossing the road.",
        model: nil,
        sources: [
            Source(title: "Submarine Family: Operation Source board", url: "https://submarinefamily.uk/wp-content/uploads/Operation-Source-Information-Board_V6_LR.pdf"),
            Source(title: "Gazetteer for Scotland: flotilla memorial", url: "https://www.scottish-places.info/features/featurefirst19400.html"),
            Source(title: "Northern Times: memorial plaque", url: "https://northern-times.co.uk/news/x-craft-memorial-plaque-at-kylesku-bridge-refurbished-in-tim-360745"),
            Source(title: "Wikipedia: Kylesku Bridge", url: "https://en.wikipedia.org/wiki/Kylesku_Bridge")
        ], wiki: "Kylesku Bridge", photoRadius: 400, story: Stories.kylesku, reach: nil)
}
