import Foundation

struct Page: Codable, Hashable, Identifiable {
    enum Kind: String, Codable { case known = "What we know", legend = "A legend", argued = "People disagree" }
    let id: Int
    let kind: Kind
    let title: String
    let text: String
}

/// True stories, written to be read aloud. Sources are listed on each place's page.
/// Legends are marked as legends, and arguments as arguments.
enum Stories {
    static let ardvreck: [Page] = [
        Page(id: 1, kind: .known, title: "The man on the run",
             text: "It is the spring of 1650. A man is hiding in these hills. His name is James Graham, the Marquis of Montrose. He has fought a battle for his king, and lost it. There is a reward for anyone who catches him. He comes here, to this castle, and asks for shelter."),
        Page(id: 2, kind: .argued, title: "Was he betrayed?",
             text: "He did not get away. He was handed over, taken to Edinburgh and put to death. For more than 370 years people have argued about it. Some say Neil MacLeod broke the oldest rule there is: you never harm a guest. Others say Montrose was already caught, and Neil had no real choice. What would you have done?"),
        Page(id: 3, kind: .known, title: "Fourteen days",
             text: "Twenty-two years later, an army came for the castle itself. One old account says there were 2,300 men. The people inside held out for fourteen days. Then the castle fell. Neil escaped, but the MacLeods never ruled Assynt again."),
        Page(id: 4, kind: .known, title: "The house that was too grand",
             text: "The new owners were the Mackenzies. It is said that Frances Mackenzie thought the castle was too grim to live in. So in 1726 they built Calda House, the other ruin along the shore. It was full of parties, and they could not afford it. Eleven years later it was looted and burned. It has been empty ever since."),
        Page(id: 5, kind: .known, title: "Struck by lightning",
             text: "In 1795 a bolt of lightning hit Ardvreck and split it in two. What you can see now is what was left, held up today by people who did not want to lose it. In 1997 local people started a group called Historic Assynt to save places like this one."),
        Page(id: 6, kind: .legend, title: "The girl in the loch",
             text: "People tell another story here. They say a chief's daughter called Eimhir was promised to the Devil. She jumped into the loch to escape him, and became the Mermaid of Assynt. When the water rises, they say, she is crying. Is the loch high today?")
    ]

    static let broch: [Page] = [
        Page(id: 1, kind: .known, title: "The last day",
             text: "It is about 2,000 years ago. There is a fire in the tower. The people inside get out fast. They leave the barley they are pounding in a stone bowl. They leave their tools and their wool. Then the walls come down on top of everything."),
        Page(id: 2, kind: .known, title: "Nobody touched it",
             text: "Hundreds of tonnes of stone landed on that room, and there it stayed. In 2017 archaeologists lifted the stones away. The barley was still in the bowl, burned black. They were the first people to see that floor for about 2,000 years."),
        Page(id: 3, kind: .known, title: "What was for dinner?",
             text: "Beef and lamb, and now and then some venison. Fish, and limpets and winkles from the shore. Milk, butter or cheese, in pots kept just for that. One pot had beeswax in it, so perhaps there was honey. The archaeologists also found fleas and bed bugs. It was a home, not a fort, and a lively one."),
        Page(id: 4, kind: .argued, title: "Where are the fish heads?",
             text: "The archaeologists found plenty of fish bones, but no fish skulls. Not one. Nobody knows why. Were they chopped off on the beach? Fed to something? Used for something? If you have an idea, it might be as good as anyone's."),
        Page(id: 5, kind: .argued, title: "Why did it burn?",
             text: "It could have been an accident. It could have been an attack. To find out how fast it might have happened, a test was done with panels like the ones they used. The first floor caught fire in about seven minutes. Two minutes later the next floor was burning. We will probably never know who, or what, started it.")
    ]

    static let split: [Page] = [
        Page(id: 1, kind: .known, title: "Two very old rocks",
             text: "Find some grey stripy rock. It is called gneiss, and you say it like 'nice'. It is about three billion years old. It is so old that there were no animals to leave fossils in it. Now find the red rock. That is sandstone. It is hundreds of millions of years younger, and still older than any dinosaur."),
        Page(id: 2, kind: .legend, title: "The man who saw it coming",
             text: "Long ago, people say, there was a man called the Brahan Seer who could see the future. He said that one day a great stone arch near Stoer would fall. The noise would be so loud that cattle twenty miles away would get a fright."),
        Page(id: 3, kind: .argued, title: "Did it fall?",
             text: "Local people say it did, and many say it was in 1843. Some books agree that this rock is the end of a fallen arch. But others say it slid down from the cliff in one enormous piece. Look at the slanting layers. Which do you believe?"),
        Page(id: 4, kind: .argued, title: "A name with a hole in it",
             text: "Clachtoll seems to come from Gaelic words for a stone with a hole. But this stone is split, not holed. So is it named after the arch that fell? Or a blowhole in the headland, now blocked with boulders? Even the experts are not sure this is the right rock.")
    ]

    static let stoer: [Page] = [
        Page(id: 1, kind: .known, title: "Count to fifteen",
             text: "Watch the light and start counting when it flashes. You should reach fifteen before the next one. Every lighthouse has its own pattern, so a sailor in the dark can count and know exactly where they are. This one is saying: Stoer Head. Stoer Head. Stoer Head."),
        Page(id: 2, kind: .known, title: "Small tower, tall cliff",
             text: "It is only 14 metres high, which is short for a lighthouse. It does not need to be tall. The cliff does the hard work, and lifts the light 59 metres above the sea. It was built in 1870 by two brothers, David and Thomas Stevenson."),
        Page(id: 3, kind: .known, title: "The people who kept it lit",
             text: "For more than a hundred years, lighthouse keepers lived here with their families. In 1978 the light became automatic and they moved away. Now it is looked after from Edinburgh, on the other side of the country.")
    ]

    static let hermit: [Page] = [
        Page(id: 1, kind: .known, title: "Six months for one weekend",
             text: "In 1950 an architect called David Scott came here from England. He loved this coast. He spent about six months building a tiny castle out of concrete. He made a bed, a fireplace and shelves. Then he stayed for one weekend, and left."),
        Page(id: 2, kind: .argued, title: "Not a hermit",
             text: "A hermit is someone who lives alone and likes it that way. People here remember David Scott as friendly and sociable. So why build it? Somewhere to sleep after a long walk? Somewhere to draw? Or just to see if he could? Nobody is certain."),
        Page(id: 3, kind: .known, title: "Still standing",
             text: "The door and the windows have gone, but the concrete has stood up to more than seventy years of storms. It is less than two metres tall. Could you stand up in it? Could your grown-up?")
    ]
}
