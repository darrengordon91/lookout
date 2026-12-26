import Foundation

/// The mountains. Shapes come from EU-DEM height data, stretched slightly so each top meets its surveyed height.
struct Hill: Identifiable, Hashable {
    enum Kind: String { case munro = "Munro", corbett = "Corbett", graham = "Graham" }
    let id: String
    let file: String
    let height: Int
    let kind: Kind
    let start: String?
    let walk: String?
    let ice: String?
    /// Height of the bottom of the model, in metres, and half its width
    let base: Float
    let half: Float
    /// Where the top is on the model
    let top: SIMD3<Float>
    /// The outline seen from the side, in metres
    let outline: [Int]
    let outlineWidth: Double
    var place: Place? { Region.assynt.first { $0.id == id } }
    var model: SiteModel { SiteModel(file: file, title: id, evidence: "", centreHeight: 0.12, viewDistance: 3, startAngle: 0, hotspots: [], smallScale: 0.28, canBeFullSize: false) }
}

enum Hills {
    static let all: [Hill] = [
        Hill(id: "Suilven", file: "suilven", height: 731, kind: .graham, start: "Glencanisp Lodge", walk: "25 km there and back", ice: "The ice was so deep here that it covered the whole mountain.",
             base: 109.1, half: 2000, top: SIMD3<Float>(-0.221, 0.311, -0.150),
             outline: [343, 345, 344, 343, 342, 338, 329, 324, 323, 326, 326, 328, 337, 358, 393, 432, 452, 477, 521, 591, 655, 702, 727, 730, 717, 685, 647, 619, 607, 607, 620, 610, 603, 607, 602, 599, 577, 580, 607, 638, 668, 677, 670, 672, 658, 619, 592, 588, 588, 582, 579, 565, 543, 517, 493, 472, 457, 445, 432, 421, 413, 407, 406, 404], outlineWidth: 3800),
        Hill(id: "Canisp", file: "canisp", height: 847, kind: .corbett, start: "Loch Awe, on the A837", walk: "6 km to the top", ice: "Canisp's top stayed above the ice, like an island.",
             base: 171.4, half: 2500, top: SIMD3<Float>(-0.036, 0.270, -0.057),
             outline: [477, 483, 484, 484, 487, 493, 498, 503, 504, 503, 504, 509, 513, 513, 515, 524, 540, 556, 575, 589, 603, 617, 637, 662, 682, 702, 722, 743, 772, 797, 816, 835, 845, 845, 836, 817, 793, 767, 746, 737, 722, 709, 702, 699, 696, 687, 672, 656, 635, 615, 598, 582, 564, 556, 542, 522, 505, 494, 484, 473, 462, 449, 436, 424], outlineWidth: 4600),
        Hill(id: "Quinag", file: "quinag", height: 808, kind: .corbett, start: nil, walk: nil, ice: nil,
             base: 48.5, half: 3300, top: SIMD3<Float>(-0.050, 0.230, -0.307),
             outline: [312, 338, 359, 384, 426, 498, 578, 652, 710, 726, 707, 679, 650, 623, 652, 707, 737, 740, 746, 762, 784, 796, 808, 800, 774, 736, 735, 720, 692, 649, 606, 596, 636, 678, 696, 684, 671, 688, 718, 748, 730, 687, 641, 625, 611, 579, 538, 505, 479, 447, 405, 363, 343, 317, 289, 258, 235, 222, 214, 205, 194, 179, 165, 176], outlineWidth: 5800),
        Hill(id: "Conival", file: "conival", height: 987, kind: .munro, start: "Inchnadamph", walk: nil, ice: nil,
             base: 245.6, half: 2300, top: SIMD3<Float>(0.017, 0.322, 0.000),
             outline: [808, 811, 815, 819, 827, 838, 849, 857, 864, 869, 869, 859, 835, 805, 793, 789, 785, 794, 815, 843, 872, 899, 921, 938, 946, 953, 959, 966, 972, 980, 982, 986, 980, 958, 937, 922, 950, 960, 936, 899, 843, 782, 747, 716, 683, 648, 622, 602, 582, 571, 557, 547, 542, 543, 546, 555, 574, 594, 609, 621, 632, 644, 660, 674], outlineWidth: 4200),
        Hill(id: "Ben More Assynt", file: "benmore", height: 998, kind: .munro, start: "Inchnadamph, over Conival", walk: nil, ice: nil,
             base: 239.4, half: 2500, top: SIMD3<Float>(0.086, 0.303, -0.036),
             outline: [584, 587, 584, 592, 645, 703, 759, 814, 866, 916, 953, 973, 981, 966, 945, 924, 890, 878, 880, 885, 884, 890, 897, 908, 926, 944, 955, 962, 964, 960, 980, 998, 979, 956, 936, 922, 914, 908, 902, 895, 885, 874, 863, 848, 827, 802, 785, 769, 742, 713, 694, 671, 653, 638, 618, 589, 557, 516, 493, 469, 449, 430, 406, 388], outlineWidth: 4600),
        Hill(id: "Cùl Mòr", file: "culmor", height: 849, kind: .corbett, start: "Knockan Crag", walk: nil, ice: nil,
             base: 76.3, half: 2300, top: SIMD3<Float>(-0.071, 0.336, 0.007),
             outline: [240, 253, 265, 279, 284, 293, 298, 302, 298, 293, 320, 340, 358, 384, 430, 490, 568, 656, 720, 756, 762, 755, 746, 746, 752, 756, 763, 769, 782, 819, 836, 847, 847, 826, 792, 796, 802, 806, 792, 757, 714, 673, 626, 598, 584, 566, 545, 520, 494, 469, 470, 511, 544, 551, 541, 522, 495, 477, 461, 447, 435, 420, 402, 381], outlineWidth: 4600),
        Hill(id: "Stac Pollaidh", file: "stac", height: 612, kind: .graham, start: "Loch Lurgainn", walk: "3 km round", ice: "Stac Pollaidh stuck out above the ice, like an island.",
             base: 47.2, half: 1600, top: SIMD3<Float>(-0.050, 0.353, 0.036),
             outline: [313, 318, 324, 329, 332, 333, 336, 337, 339, 340, 341, 340, 335, 333, 334, 336, 340, 345, 354, 366, 380, 396, 421, 446, 467, 482, 492, 496, 497, 499, 536, 558, 593, 612, 610, 600, 584, 573, 562, 532, 504, 495, 477, 452, 427, 403, 387, 375, 361, 345, 334, 328, 324, 319, 314, 307, 297, 284, 270, 258, 247, 239, 233, 229], outlineWidth: 3400)
    ]
    static func find(_ id: String) -> Hill? { all.first { $0.id == id } }
    static let tallest = 998.0
    static let widest = 5800.0 * 1.4
}
