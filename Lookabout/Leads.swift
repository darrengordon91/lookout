import CoreLocation

/// Where one place leads you next.
struct Lead: Hashable, Identifiable {
    let to: String
    let why: String
    var id: String { to }
    var place: Place? { Region.places.first { $0.id == to } }
}

enum Leads {
    static let all: [String: [Lead]] = [
        "stobo": [Lead(to: "altarstone", why: "Where the window says it happened"), Lead(to: "lynekirk", why: "An even smaller church")],
        "altarstone": [Lead(to: "tinnis", why: "The king's fort, just down the valley"), Lead(to: "stobo", why: "The window with Merlin in it")],
        "tinnis": [Lead(to: "merlin", why: "Down by the river, where the story ends"), Lead(to: "altarstone", why: "Back up the valley, a witch's scratches")],
        "merlin": [Lead(to: "tinnis", why: "Now look up at the hill"), Lead(to: "stobo", why: "Find him in the window")],
        "viaduct": [Lead(to: "tunnel", why: "Keep going. Bring a torch"), Lead(to: "castle-Neidpath Castle", why: "The tower you can see from the bridge")],
        "tunnel": [Lead(to: "viaduct", why: "Out into the light, over the river"), Lead(to: "crosskirk", why: "Back in town, something in the ground")],
        "crosskirk": [Lead(to: "viaduct", why: "Up the river, over an old railway"), Lead(to: "lynefort", why: "Older again, and a few miles west")],
        "lynefort": [Lead(to: "lynekirk", why: "Along the ridge, and an unusual stone"), Lead(to: "stobo", why: "A wizard in the window")],
        "lynekirk": [Lead(to: "lynefort", why: "Straight lines in a lumpy field"), Lead(to: "stobo", why: "This church once belonged to that one")],
        "cheesewell": [Lead(to: "polishmap", why: "Find this hill on the giant map"), Lead(to: "crosskirk", why: "Another story about what was in the ground")],
        "polishmap": [Lead(to: "crosskirk", why: "Down the road in Peebles"), Lead(to: "tunnel", why: "Six hundred metres of dark")],
        "ardvreck": [Lead(to: "calda", why: "The grand house that replaced it, along the shore"), Lead(to: "bonecaves", why: "Much older visitors, a few miles down the road")],
        "broch": [Lead(to: "split", why: "Along the shore: a rock with an argument about it"), Lead(to: "bothy", why: "A boy born here took 800 people round the world")],
        "split": [Lead(to: "knockan", why: "The place that explains why the rocks here are so strange"), Lead(to: "oldman", why: "More red rock, standing alone in the sea")],
        "bothy": [Lead(to: "crofters", why: "The people who stayed, and bought the land"), Lead(to: "broch", why: "Another home on this shore, 2,000 years older")],
        "stoer": [Lead(to: "oldman", why: "Walk on along the cliffs"), Lead(to: "kylesku", why: "What was hiding in the lochs to the north")],
        "hermit": [Lead(to: "crofters", why: "Whose land are you standing on?"), Lead(to: "lochinver", why: "Follow the road to the harbour")],
        "whiteshore": [Lead(to: "lochinver", why: "Back to the harbour"), Lead(to: "Suilven", why: "The mountain behind the trees")],
        "Suilven": [Lead(to: "Stac Pollaidh", why: "Its smaller, spikier neighbour"), Lead(to: "knockan", why: "How these mountains got here")],
        "Quinag": [Lead(to: "eas", why: "The tallest waterfall in the country is just behind it"), Lead(to: "kylesku", why: "See it from the other side of the water")],
        "Stac Pollaidh": [Lead(to: "Suilven", why: "The big one to the north"), Lead(to: "knockan", why: "The secret under all these hills")],
        "Ben More Assynt": [Lead(to: "bonecaves", why: "Caves with much older stories"), Lead(to: "kylesku", why: "Another secret from the same war")],
        "bonecaves": [Lead(to: "knockan", why: "Two people who read these hills like a book"), Lead(to: "ardvreck", why: "Skip forward to the castle on the loch")],
        "knockan": [Lead(to: "Suilven", why: "Now look at this one again"), Lead(to: "split", why: "See two of the rocks side by side")],
        "oldman": [Lead(to: "stoer", why: "The light that keeps ships off these cliffs"), Lead(to: "split", why: "Another red rock with a story")],
        "calda": [Lead(to: "ardvreck", why: "The castle she would not live in"), Lead(to: "crofters", why: "What happened to the land in the end")],
        "crofters": [Lead(to: "bothy", why: "The ones who left"), Lead(to: "lochinver", why: "The village next door")],
        "lochinver": [Lead(to: "whiteshore", why: "About a mile on foot, through the woods"), Lead(to: "Suilven", why: "You cannot miss it")],
        "eas": [Lead(to: "kylesku", why: "Where the boat leaves from"), Lead(to: "Quinag", why: "The mountain in between")],
        "kylesku": [Lead(to: "eas", why: "By boat, to the tallest waterfall"), Lead(to: "Ben More Assynt", why: "Six more men to remember")],
        "Canisp": [Lead(to: "Suilven", why: "The famous one next door"), Lead(to: "knockan", why: "Why there is white rock on top")],
        "Conival": [Lead(to: "Ben More Assynt", why: "Along the ridge, to the highest top of all"), Lead(to: "bonecaves", why: "More caves, and who lived in them")],
        "Cùl Mòr": [Lead(to: "knockan", why: "Where the walk begins"), Lead(to: "Stac Pollaidh", why: "Small, spiky and close by")]
    ]
}
