import Foundation

/// Things to find in the real world.
struct Find: Identifiable, Hashable {
    let id: String
    let set: FindSet
    let name: String
    let note: String
    let text: String
    /// Wikipedia article, or for rocks, what to search Wikimedia Commons for
    let look: String
    let places: [String]
    /// Rocks and castle parts have no one article with a good picture, so those photos are searched for
    var searched: Bool { self.set == .rock || self.set == .secret || look.contains(" | ") }
    /// The months it is about. Empty means all year.
    var months: ClosedRange<Int>? { Finds.months[id] }
    var isAbout: Bool {
        guard let months else { return true }
        let now = Calendar.current.component(.month, from: Date())
        return months.contains(now) || months.contains(now + 12)
    }
}

enum FindSet: String, CaseIterable, Identifiable {
    case secret = "Secrets", rock = "Rocks", bird = "Birds", animal = "Animals", plant = "Plants", castle = "Castle parts", shore = "Beach finds"
    var id: String { rawValue }
    var finds: [Find] { Finds.all.filter { $0.set == self } }
}

enum Finds {
    /// What to look for in one place. Anywhere of the same sort shares a set.
    static func at(_ place: String) -> [Find] {
        let own = all.filter { $0.places.contains(place) }
        let shared: [Find] = switch Region.places.first(where: { $0.id == place })?.category {
        case .castle: castleParts
        case .beach: shore + [find("oystercatcher"), find("seal")].compactMap { $0 }
        case .bird: birds.filter(\.isAbout)
        case .flower: plants.filter(\.isAbout)
        case .rock where ["split"].contains(place), .built where ["hermit", "bothy", "broch"].contains(place), .wild: Array(shore.prefix(5))
        default: []
        }
        return own + shared.filter { !own.contains($0) }
    }

    static func find(_ id: String) -> Find? { all.first { $0.id == id } }

    /// First month to last. Past twelve runs into the next year.
    static let months: [String: ClosedRange<Int>] = [
        "skua": 4...8, "diver": 4...8, "lapwing": 3...6, "dolphin": 5...9, "salmon": 6...11, "blue": 6...8,
        "avens": 5...6, "purplesax": 3...4, "yellowsax": 6...8, "globeflower": 6...7, "burnet": 6...7, "heather": 8...9, "rowan": 8...10, "aspen": 9...11,
        "puffin": 4...7, "gannet": 3...10, "osprey": 4...8, "barnacle": 10...16, "snowdrop": 1...3, "primrose": 3...5, "bluebell": 4...6, "thrift": 4...7, "harebell": 7...9
    ]

    static let all: [Find] = secrets + rocks + birds + animals + plants + castleParts + shore

    /// One of a kind. Each is in one place only. Better no photo than a photo of something else.
    private static let secrets: [Find] = [
        Find(id: "home", set: .secret, name: "Where you live", note: "On the giant map",
             text: "Start at the coast you know best and work your way in. Take a photo of the spot.",
             look: "Great Polish Map of Scotland | Mapa Scotland", places: ["polishmap"]),
        Find(id: "highest", set: .secret, name: "The highest hill", note: "On the giant map",
             text: "Ben Nevis is on the west side, about half way up. It's five times too tall here, so it should stand out.",
             look: "Great Polish Map of Scotland Barony | Great Polish Map of Scotland", places: ["polishmap"]),
        Find(id: "merlinglass", set: .secret, name: "Merlin in glass", note: "Inside Stobo Kirk",
             text: "Two men in one coloured window. One has a saint's halo. The other is the wild man of the woods.",
             look: "Merlin Kentigern Stobo Kirk | Stobo Kirk window", places: ["stobo"]),
        Find(id: "jougs", set: .secret, name: "The iron collar", note: "In the porch at Stobo Kirk",
             text: "It's called the jougs. Think about how cold it would be in December.",
             look: "Jougs Stobo Kirk | Jougs", places: ["stobo"]),
        Find(id: "scratches", set: .secret, name: "The hare's scratches", note: "On top of the Altar Stone",
             text: "Long marks across the top of the rock. A grown-up may need to lift you.",
             look: "Altar Stone Altarstone Farm | Altarstone Farm boulder", places: ["altarstone"]),
        Find(id: "twowaters", set: .secret, name: "Where the waters meet", note: "Near Merlin's Grave",
             text: "The little burn runs into the Tweed near here. Look for it from the bank.",
             look: "Powsail Burn Drumelzier | Drumelzier Burn Tweed", places: ["merlin"]),
        Find(id: "twist", set: .secret, name: "The twisted arch", note: "Under Neidpath Viaduct",
             text: "Stand below an arch and look up. The rows of stone turn like a screw.",
             look: "Neidpath Viaduct arch | Neidpath Viaduct", places: ["viaduct"]),
        Find(id: "darkest", set: .secret, name: "The darkest part", note: "Inside Neidpath Tunnel",
             text: "Where you can't see either end. Torches off, and count to ten. This one doesn't need a photo.",
             look: "Neidpath Tunnel portal | Neidpath railway tunnel", places: ["tunnel"]),
        Find(id: "door", set: .secret, name: "The door with a date", note: "At Cross Kirk",
             text: "Look over a doorway at the east end. Somebody carved 1656 above it.",
             look: "Cross Kirk Peebles", places: ["crosskirk"]),
        Find(id: "ditch", set: .secret, name: "A Roman ditch", note: "At Lyne Roman Fort",
             text: "Long, straight dips in the grass. March the whole way round and count your steps.",
             look: "Lyne Roman Fort | Lyne fort Peebles", places: ["lynefort"]),
        Find(id: "adam", set: .secret, name: "Adam and Eve", note: "In the churchyard at Lyne",
             text: "Two people, a tree and a snake. It's at the east end of the churchyard.",
             look: "Lyne Kirk Adam Eve | Lyne Kirk gravestone", places: ["lynekirk"]),
        Find(id: "thistlestone", set: .secret, name: "The thistle stone", note: "At the Cheese Well",
             text: "There are two carved stones by the spring. Only one has a thistle.",
             look: "Cheese Well Minch Moor | Cheese Well Traquair", places: ["cheesewell"]),
        Find(id: "heathercircles", set: .secret, name: "Circles in the heather", note: "On the way up Minch Moor",
             text: "Find the sculpture called Point of Resolution, then look through it at the circles on the hillside.",
             look: "Point of Resolution Minch Moor | Resolution Point heather", places: ["cheesewell"])
    ]

    private static let rocks: [Find] = [
        Find(id: "gneiss", set: .rock, name: "Lewisian gneiss", note: "Three billion years old",
             text: "Grey, with dark and light stripes, sometimes folded like toffee. It is the oldest rock in Britain.",
             look: "Lewisian gneiss Assynt", places: ["split", "hermit", "whiteshore", "lochinver"]),
        Find(id: "dyke", set: .rock, name: "Scourie dyke", note: "More than two billion years old",
             text: "A dark band that cuts straight across the grey stripes. It was melted rock that squeezed into a crack and set hard.",
             look: "Scourie dyke gneiss", places: ["hermit"]),
        Find(id: "sandstone", set: .rock, name: "Torridonian sandstone", note: "About a billion years old",
             text: "Red-brown and gritty, in thick layers. Rivers dropped it here as sand.",
             look: "Torridonian sandstone Assynt", places: ["split", "oldman", "Suilven", "Quinag", "Stac Pollaidh"]),
        Find(id: "quartzite", set: .rock, name: "Quartzite", note: "About 540 million years old",
             text: "White and very hard. On a mountain top it can look like snow.",
             look: "Quartzite Conival | Quartzite Quinag | Quartzite Scotland", places: ["Canisp", "Quinag", "Conival", "Ben More Assynt"]),
        Find(id: "piperock", set: .rock, name: "Pipe rock", note: "More than 500 million years old",
             text: "White or pink, with pale tubes running down through it. Worms made them, burrowing into the sand under an ancient sea.",
             look: "Pipe Rock Assynt | Pipe Rock Skolithos | Skolithos", places: ["knockan", "ardvreck", "Quinag"]),
        Find(id: "fucoid", set: .rock, name: "Fucoid beds", note: "About 520 million years old",
             text: "Orange-brown and crumbly. People thought the marks in it were seaweed. They are the trails of worms.",
             look: "Fucoid Beds | An t-Sron Formation | Knockan Crag fucoid", places: ["knockan", "ardvreck"]),
        Find(id: "salterella", set: .rock, name: "Salterella grit", note: "About 510 million years old",
             text: "It looks like dirty quartzite. Look closely: it is full of tiny fossils shaped like ice cream cones.",
             look: "Salterella", places: ["knockan"]),
        Find(id: "limestone", set: .rock, name: "Durness limestone", note: "About 500 million years old",
             text: "Pale grey. Rain slowly dissolves it, so it is full of caves, and the grass that grows on it is bright green.",
             look: "Durness limestone Inchnadamph", places: ["bonecaves", "knockan"]),
        Find(id: "moine", set: .rock, name: "Moine schist", note: "Older than the rock beneath it",
             text: "Dark and flaky, and in the wrong place. It was pushed here, over the top of much younger rock.",
             look: "Knockan Crag Moine Thrust", places: ["knockan"])
    ]

    private static let birds: [Find] = [
        Find(id: "seaeagle", set: .bird, name: "White-tailed eagle", note: "All year",
             text: "The biggest bird of prey in Britain. Look for wide, straight wings and a short white tail.",
             look: "White-tailed eagle", places: ["whiteshore", "broch", "lochinver"]),
        Find(id: "peregrine", set: .bird, name: "Peregrine falcon", note: "All year",
             text: "The fastest animal in the world when it dives. Watch the cliffs.",
             look: "Peregrine falcon", places: ["stoer"]),
        Find(id: "skua", set: .bird, name: "Great skua", note: "Spring and summer",
             text: "Big, brown and a thief. It chases other birds until they drop their food. Also called a bonxie.",
             look: "Great skua", places: ["stoer", "oldman"]),
        Find(id: "diver", set: .bird, name: "Black-throated diver", note: "Spring and summer",
             text: "A grey head, a striped neck and a chequered back. It sits very low in the water.",
             look: "Black-throated loon", places: ["crofters", "Suilven"]),
        Find(id: "fulmar", set: .bird, name: "Fulmar", note: "Most of the year",
             text: "It looks like a gull, but it glides on stiff wings. If you get too close to its nest, it spits stinking oil.",
             look: "Northern fulmar", places: ["oldman", "stoer"]),
        Find(id: "shag", set: .bird, name: "Shag", note: "All year",
             text: "Dark, glossy green, with a hooked beak. After fishing, it stands with its wings held out to dry.",
             look: "European shag", places: ["stoer", "lochinver"]),
        Find(id: "heron", set: .bird, name: "Grey heron", note: "All year",
             text: "Tall, grey and very still. It can wait for a fish longer than you can wait for it to move.",
             look: "Grey heron", places: ["whiteshore", "lochinver"]),
        Find(id: "lapwing", set: .bird, name: "Lapwing", note: "Best in spring",
             text: "Round wings and a thin, curly crest. Its call sounds like 'pee-wit'.",
             look: "Northern lapwing", places: ["broch", "crofters"]),
        Find(id: "dipper", set: .bird, name: "Dipper", note: "All year",
             text: "Small and round, with a white front. It bobs on a stone, then walks right under the water.",
             look: "White-throated dipper", places: ["bonecaves", "lochinver"]),
        Find(id: "oystercatcher", set: .bird, name: "Oystercatcher", note: "All year",
             text: "Black and white, with a long orange beak and a very loud voice.",
             look: "Eurasian oystercatcher", places: ["hermit", "broch"]),
        Find(id: "puffin", set: .bird, name: "Puffin", note: "April to July",
             text: "A bright, striped beak in summer. It nests in burrows on grassy cliffs near the sea.",
             look: "Atlantic puffin", places: []),
        Find(id: "gannet", set: .bird, name: "Gannet", note: "March to October",
             text: "Big and white, with black wing tips. It folds its wings back and dives head first into the sea.",
             look: "Northern gannet", places: []),
        Find(id: "osprey", set: .bird, name: "Osprey", note: "April to August",
             text: "It hovers over a loch, then drops feet first and comes up with a fish.",
             look: "Osprey", places: []),
        Find(id: "robin", set: .bird, name: "Robin", note: "All year",
             text: "An orange-red front, and not shy. It sings right through the winter.",
             look: "European robin", places: []),
        Find(id: "curlew", set: .bird, name: "Curlew", note: "All year",
             text: "A long beak that curves down. Its call bubbles and rises.",
             look: "Eurasian curlew", places: []),
        Find(id: "eider", set: .bird, name: "Eider", note: "All year",
             text: "A big sea duck. Its soft feathers were once used to fill quilts, which is where the word eiderdown comes from.",
             look: "Common eider", places: []),
        Find(id: "barnacle", set: .bird, name: "Barnacle goose", note: "October to April",
             text: "Black, white and grey, and never alone. It comes down from the Arctic for the winter.",
             look: "Barnacle goose", places: [])
    ]

    private static let animals: [Find] = [
        Find(id: "otter", set: .animal, name: "Otter", note: "All year",
             text: "Look for a smooth head and a trail of ripples close to the seaweed. Be quiet and it may not notice you.",
             look: "Eurasian otter", places: ["whiteshore", "kylesku"]),
        Find(id: "reddeer", set: .animal, name: "Red deer", note: "All year",
             text: "The largest wild land animal in Britain. Scan the hillside for something that is not a rock.",
             look: "Red deer", places: ["Quinag", "bonecaves", "Conival"]),
        Find(id: "marten", set: .animal, name: "Pine marten", note: "Best at dusk",
             text: "Dark brown, with a creamy yellow bib. It climbs like a squirrel and is as big as a cat.",
             look: "European pine marten", places: ["whiteshore"]),
        Find(id: "seal", set: .animal, name: "Common seal", note: "All year",
             text: "A round head and a face like a puppy. On a rock, it curves up like a banana.",
             look: "Harbor seal", places: ["lochinver", "kylesku"]),
        Find(id: "dolphin", set: .animal, name: "Bottlenose dolphin", note: "Best in summer",
             text: "Grey, with a curved fin. If you see one, keep looking. They are usually together.",
             look: "Common bottlenose dolphin", places: ["hermit", "stoer"]),
        Find(id: "salmon", set: .animal, name: "Atlantic salmon", note: "Best in summer and autumn",
             text: "It is born in a river, swims off to the ocean, and finds its way back to the same river.",
             look: "Atlantic salmon", places: ["bothy", "lochinver"]),
        Find(id: "stoat", set: .animal, name: "Stoat", note: "All year",
             text: "Long, thin and fast, with a black tip to its tail. In a cold winter it can turn white.",
             look: "Stoat", places: ["crofters"]),
        Find(id: "blue", set: .animal, name: "Common blue butterfly", note: "Summer",
             text: "A bright scrap of blue near the ground, in grass with flowers in it.",
             look: "Common blue", places: ["broch", "crofters"]),
        Find(id: "squirrel", set: .animal, name: "Red squirrel", note: "All year",
             text: "Smaller than a grey squirrel, with tufts on its ears in winter. Look for chewed pine cones on the ground.",
             look: "Red squirrel", places: []),
        Find(id: "cow", set: .animal, name: "Highland cow", note: "All year",
             text: "Long horns and a fringe over its eyes. The long coat keeps out wind and rain.",
             look: "Highland cattle", places: []),
        Find(id: "hare", set: .animal, name: "Mountain hare", note: "All year",
             text: "Brown in summer. In winter its coat turns white, or partly white.",
             look: "Mountain hare", places: [])
    ]

    private static let plants: [Find] = [
        Find(id: "avens", set: .plant, name: "Mountain avens", note: "May and June",
             text: "Eight white petals round a yellow centre. It usually lives high on mountains. Here it grows beside the road.",
             look: "Dryas octopetala", places: ["bonecaves", "Conival"]),
        Find(id: "purplesax", set: .plant, name: "Purple saxifrage", note: "March and April",
             text: "One of the first flowers of the year. Tiny, bright and flat against the rock.",
             look: "Saxifraga oppositifolia", places: ["bonecaves", "Conival"]),
        Find(id: "yellowsax", set: .plant, name: "Yellow saxifrage", note: "Summer",
             text: "Little yellow stars in wet places, along the edges of streams.",
             look: "Saxifraga aizoides", places: ["bonecaves"]),
        Find(id: "globeflower", set: .plant, name: "Globeflower", note: "June",
             text: "A yellow ball that never quite opens. Small flies climb inside.",
             look: "Trollius europaeus", places: ["bonecaves"]),
        Find(id: "burnet", set: .plant, name: "Burnet rose", note: "June",
             text: "A small wild rose with cream flowers and a great many thorns.",
             look: "Rosa spinosissima", places: ["bonecaves", "Quinag"]),
        Find(id: "heather", set: .plant, name: "Heather", note: "August",
             text: "It turns whole hillsides purple. Listen for the bees.",
             look: "Calluna", places: ["Suilven", "crofters"]),
        Find(id: "rowan", set: .plant, name: "Rowan", note: "Berries in autumn",
             text: "A small tree with bright red berries. People used to plant one by the door to keep witches away.",
             look: "Sorbus aucuparia", places: ["Quinag", "whiteshore"]),
        Find(id: "aspen", set: .plant, name: "Aspen", note: "Best in autumn",
             text: "Its leaves shake in the lightest wind, even when every other tree is still.",
             look: "Populus tremula", places: ["Quinag"]),
        Find(id: "lungwort", set: .plant, name: "Tree lungwort", note: "All year",
             text: "It looks like a green lettuce growing on a tree. It is a lichen, and it only grows where the air is clean.",
             look: "Lobaria pulmonaria", places: ["whiteshore"]),
        Find(id: "snowdrop", set: .plant, name: "Snowdrop", note: "January to March",
             text: "A small white flower that hangs its head. One of the first signs that winter is ending.",
             look: "Galanthus nivalis", places: []),
        Find(id: "primrose", set: .plant, name: "Primrose", note: "March to May",
             text: "Pale yellow, low to the ground, on banks and in open woods.",
             look: "Primula vulgaris", places: []),
        Find(id: "bluebell", set: .plant, name: "Bluebell", note: "April to June",
             text: "Whole woods turn blue for a few weeks. The stems bend over at the top.",
             look: "Hyacinthoides non-scripta", places: []),
        Find(id: "thrift", set: .plant, name: "Thrift", note: "April to July",
             text: "Round pink heads on short stems, right at the edge of the sea.",
             look: "Armeria maritima", places: []),
        Find(id: "gorse", set: .plant, name: "Gorse", note: "Some all year",
             text: "Bright yellow and very prickly. On a warm day it smells of coconut.",
             look: "Ulex europaeus", places: []),
        Find(id: "harebell", set: .plant, name: "Harebell", note: "July to September",
             text: "A thin blue bell on a stem like a thread. In Scotland it is often called a bluebell too.",
             look: "Campanula rotundifolia", places: []),
        Find(id: "pine", set: .plant, name: "Scots pine", note: "All year",
             text: "The bark near the top is orange. The needles grow in pairs.",
             look: "Scots pine", places: [])
    ]

    private static let castleParts: [Find] = [
        Find(id: "arrowslit", set: .castle, name: "Arrow slit", note: "In thick walls",
             text: "A tall, narrow gap in the wall. An archer could shoot out, and it was very hard to shoot back in.",
             look: "Arrowslit", places: []),
        Find(id: "portcullis", set: .castle, name: "Portcullis", note: "At the way in",
             text: "A heavy gate that dropped from above. It has often gone, but look for the grooves in the stone where it slid.",
             look: "Portcullis", places: []),
        Find(id: "murder", set: .castle, name: "Murder hole", note: "Above the gate",
             text: "A hole in the ceiling of the way in. People above could drop things on anyone who got that far. Look up.",
             look: "Murder hole", places: []),
        Find(id: "machicolation", set: .castle, name: "Machicolation", note: "High on the outside",
             text: "A stone ledge that sticks out near the top, with gaps in its floor. Defenders dropped things through them.",
             look: "Machicolation", places: []),
        Find(id: "garderobe", set: .castle, name: "Garderobe", note: "Upstairs, in the outer wall",
             text: "The toilet. Usually a stone seat with a hole, and a long drop to the ground outside.",
             look: "Garderobe", places: []),
        Find(id: "stair", set: .castle, name: "Spiral stair", note: "In a tower",
             text: "Count the steps. Look how the middle of each one is worn down by feet.",
             look: "Castle spiral staircase stone | Spiral staircase castle", places: []),
        Find(id: "hearth", set: .castle, name: "Fireplace in mid-air", note: "Halfway up a wall",
             text: "A fireplace with no floor in front of it. The floors were made of wood, and they have gone.",
             look: "Castle ruin fireplace Scotland | Ruined castle fireplace", places: []),
        Find(id: "well", set: .castle, name: "Castle well", note: "In or near the courtyard",
             text: "No water, no castle. A good well meant people inside could hold out for longer.",
             look: "Castle well Scotland | Castle well courtyard", places: []),
        Find(id: "arms", set: .castle, name: "Carved arms", note: "Over a door or fireplace",
             text: "A stone shield that told visitors whose house this was. Can you make out an animal?",
             look: "Armorial panel castle Scotland | Coat of arms carved stone castle", places: [])
    ]

    private static let shore: [Find] = [
        Find(id: "limpet", set: .shore, name: "Limpet", note: "All year",
             text: "A little cone stuck hard to a rock. When the tide is in it goes off to feed, then comes back to the same spot.",
             look: "Common limpet", places: []),
        Find(id: "purse", set: .shore, name: "Mermaid's purse", note: "All year",
             text: "A dark, leathery case with a point at each corner. A baby skate or shark grew inside it.",
             look: "Mermaid's purse | Egg case skate beach | Skate egg case", places: []),
        Find(id: "lugworm", set: .shore, name: "Lugworm cast", note: "All year, low tide",
             text: "A curly heap of sand like spaghetti. The worm that made it is just below.",
             look: "Lugworm cast | Arenicola marina cast", places: []),
        Find(id: "hermitcrab", set: .shore, name: "Hermit crab", note: "All year, in rock pools",
             text: "A crab that lives in somebody else's shell. When it grows, it moves house.",
             look: "Pagurus bernhardus", places: []),
        Find(id: "razor", set: .shore, name: "Razor shell", note: "All year",
             text: "Long, thin and slightly curved, like an old-fashioned razor. The animal inside digs straight down.",
             look: "Ensis", places: []),
        Find(id: "anemone", set: .shore, name: "Beadlet anemone", note: "All year, in rock pools",
             text: "Out of the water it is a blob of red jelly. Under the water it opens like a flower.",
             look: "Actinia equina", places: []),
        Find(id: "glass", set: .shore, name: "Sea glass", note: "All year",
             text: "Broken glass that the sea has rubbed smooth and cloudy. It takes years.",
             look: "Sea glass", places: []),
        Find(id: "kelp", set: .shore, name: "Kelp", note: "All year, low tide",
             text: "Big brown seaweed, like a leather belt. It grips the rock with something that looks like a root, and isn't.",
             look: "Laminaria digitata", places: []),
        Find(id: "cowrie", set: .shore, name: "Cowrie", note: "All year",
             text: "A tiny pink shell with ridges and a slit. In the north they are called groatie buckies, and finding one is lucky.",
             look: "Trivia monacha | Groatie buckie | Trivia arctica", places: [])
    ]
}
