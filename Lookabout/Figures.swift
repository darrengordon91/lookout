import Foundation

struct Figure: Hashable, Identifiable {
    let value: String
    let label: String
    var id: String { label }
}

enum Figures {
    static let all: [String: [Figure]] = [
        "rhymer": [Figure(value: "3 days", label: "What he thought"), Figure(value: "7 years", label: "What it was")],
        "leaderfoot": [Figure(value: "19", label: "Arches"), Figure(value: "38 m", label: "High"), Figure(value: "1865", label: "First train")],
        "melrose": [Figure(value: "1136", label: "Begun"), Figure(value: "1", label: "Heart"), Figure(value: "1", label: "Pig with bagpipes")],
        "wallace": [Figure(value: "9 m", label: "Tall"), Figure(value: "1814", label: "Unveiled")],
        "beargates": [Figure(value: "1738", label: "Put up"), Figure(value: "200+", label: "Years shut")],
        "manorkirk": [Figure(value: "1.07 m", label: "The height of his door"), Figure(value: "1797", label: "The visit")],
        "greymare": [Figure(value: "60 m", label: "The drop"), Figure(value: "2.7 miles", label: "To the loch and back")],
        "siccar": [Figure(value: "1788", label: "He came by boat"), Figure(value: "2", label: "Rocks that don't match")],
        "polishmap": [Figure(value: "50 m", label: "Long"), Figure(value: "6", label: "Summers to build"), Figure(value: "5x", label: "Taller hills")],
        "merlin": [Figure(value: "3", label: "Ways he died"), Figure(value: "1603", label: "The rhyme came true"), Figure(value: "2022", label: "They dug here")],
        "tinnis": [Figure(value: "1,400", label: "Years ago"), Figure(value: "2022", label: "The dig")],
        "viaduct": [Figure(value: "8", label: "Slanted arches"), Figure(value: "1864", label: "First train"), Figure(value: "10 m", label: "Above the river")],
        "tunnel": [Figure(value: "616 m", label: "Long"), Figure(value: "0", label: "Lights")],
        "crosskirk": [Figure(value: "1261", label: "The cross was found"), Figure(value: "1924", label: "They dug again")],
        "lynefort": [Figure(value: "1,900", label: "Years old, nearly"), Figure(value: "A few", label: "Years they stayed")],
        "lynekirk": [Figure(value: "1712", label: "The carved stone"), Figure(value: "1100s", label: "First church here")],
        "cheesewell": [Figure(value: "5 miles", label: "There and back"), Figure(value: "1965", label: "The carved stones")],
        "ardvreck": [Figure(value: "1500", label: "Built around"), Figure(value: "4", label: "Floors"), Figure(value: "14 days", label: "The siege")],
        "broch": [Figure(value: "2,000", label: "Years old"), Figure(value: "4 m", label: "Thick walls"), Figure(value: "2017", label: "Uncovered")],
        "split": [Figure(value: "2", label: "Kinds of rock"), Figure(value: "3 billion", label: "Years, the grey one")],
        "bothy": [Figure(value: "1994", label: "Last salmon season"), Figure(value: "800+", label: "People who followed Norman")],
        "stoer": [Figure(value: "1870", label: "First lit"), Figure(value: "14 m", label: "Tall"), Figure(value: "15 sec", label: "Between flashes")],
        "hermit": [Figure(value: "1950", label: "Built"), Figure(value: "6 months", label: "To make it"), Figure(value: "1 weekend", label: "Lived in")],
        "whiteshore": [Figure(value: "1847", label: "Planted"), Figure(value: "1 mile", label: "On foot")],
        "bonecaves": [Figure(value: "47,000", label: "Years ago"), Figure(value: "1,000+", label: "Pieces of antler")],
        "knockan": [Figure(value: "70 km", label: "How far the rock moved"), Figure(value: "2", label: "People who worked it out")],
        "oldman": [Figure(value: "60 m", label: "High"), Figure(value: "1966", label: "First climbed"), Figure(value: "11", label: "Youngest leader")],
        "calda": [Figure(value: "1726", label: "Built"), Figure(value: "14", label: "Bedrooms"), Figure(value: "1737", label: "Burned")],
        "crofters": [Figure(value: "21,300", label: "Acres"), Figure(value: "824", label: "People who gave"), Figure(value: "1993", label: "Theirs")],
        "lochinver": [Figure(value: "£14m", label: "Fish landed in 2020"), Figure(value: "4th", label: "Biggest whitefish port")],
        "eas": [Figure(value: "200 m", label: "High"), Figure(value: "1st", label: "Tallest in the UK")],
        "kylesku": [Figure(value: "276 m", label: "Long"), Figure(value: "1943", label: "The secret"), Figure(value: "1984", label: "The bridge")]
    ]
}

/// Which part of Assynt each place is in
enum Within {
    static let area: [String: String] = [
        "rhymer": "melrose", "leaderfoot": "melrose", "melrose": "melrose", "wallace": "melrose", "scottsview": "melrose", "beargates": "traquair", "manorkirk": "manor",
        "polishmap": "eddleston", "stobo": "merlin", "altarstone": "merlin", "tinnis": "merlin", "merlin": "merlin", "viaduct": "peebles", "tunnel": "peebles",
        "crosskirk": "peebles", "lynefort": "lyne", "lynekirk": "lyne", "cheesewell": "traquair",
        "ardvreck": "inchnadamph",
        "broch": "stoer",
        "split": "stoer",
        "bothy": "stoer",
        "stoer": "stoer",
        "hermit": "stoer",
        "whiteshore": "lochinver",
        "Suilven": "suilven",
        "Quinag": "quinag",
        "Stac Pollaidh": "coigach",
        "Ben More Assynt": "inchnadamph",
        "Conival": "inchnadamph",
        "Canisp": "suilven",
        "Cùl Mòr": "coigach",
        "bonecaves": "inchnadamph",
        "knockan": "coigach",
        "oldman": "stoer",
        "calda": "inchnadamph",
        "crofters": "stoer",
        "lochinver": "lochinver",
        "eas": "quinag",
        "kylesku": "quinag"
    ]
}
