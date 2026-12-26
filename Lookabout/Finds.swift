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
}

enum FindSet: String, CaseIterable, Identifiable {
    case rock = "Rocks", bird = "Birds", animal = "Animals", plant = "Plants"
    var id: String { rawValue }
    var finds: [Find] { Finds.all.filter { $0.set == self } }
}

enum Finds {
    static func at(_ place: String) -> [Find] { all.filter { $0.places.contains(place) } }

    static let all: [Find] = rocks + birds + animals + plants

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
             look: "Eurasian oystercatcher", places: ["hermit", "broch"])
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
             look: "Common blue", places: ["broch", "crofters"])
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
             look: "Lobaria pulmonaria", places: ["whiteshore"])
    ]
}
