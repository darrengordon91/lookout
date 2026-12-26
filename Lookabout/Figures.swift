import Foundation

struct Figure: Hashable, Identifiable {
    let value: String
    let label: String
    var id: String { label }
}

enum Figures {
    static let all: [String: [Figure]] = [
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
