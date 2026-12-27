import Foundation

// Places we have written up in the Highlands and Perthshire, and down to the Forth.
// Same rules: a source for everything, legends marked.

extension Region {
    static let road: [Place] = [
        Place(
            id: "ullapool", category: .built, name: "Ullapool", kind: "A town built for fish", symbol: "sailboat",
            latitude: 57.8965, longitude: -5.1597, gridRef: "NH 125 945",
            intro: "White houses in straight lines, on a point in Loch Broom. Somebody drew this town before anybody lived in it.",
            facts: ["Walk along Shore Street by the harbour. That is the best of it, and it's flat."],
            model: nil,
            sources: [
                Source(title: "Wikipedia: Ullapool", url: "https://en.wikipedia.org/wiki/Ullapool"),
                Source(title: "The Canadian Encyclopedia: Hector", url: "https://thecanadianencyclopedia.ca/en/article/hector"),
                Source(title: "Wikipedia: Hector (immigration ship)", url: "https://en.wikipedia.org/wiki/Hector_(immigration_ship)"),
                Source(title: "History Scotland: 250 years since the Hector", url: "https://www.historyscotland.com/news//descendants-gather-to-mark-250th-anniversary-of-the-sailing-of-the-hec"),
                Source(title: "CTV News: the voyage of the Hector", url: "https://ctvnews.ca/atlantic/article/ship-hector-recounts-voyage-of-first-big-wave-of-scottish-settlers-to-ns"),
                Source(title: "Early Pictou obituaries", url: "https://sites.rootsweb.com/~pictou/obits.htm")
            ], wiki: "Ullapool", photoRadius: 500, reach: 500),
        Place(
            id: "corrieshalloch", category: .wild, name: "Corrieshalloch Gorge", kind: "A crack in the ground", symbol: "drop",
            latitude: 57.7552, longitude: -5.0204, gridRef: "",
            intro: "You don't see it coming. Then the ground opens, sixty metres down, and there is a bridge that moves when you walk on it.",
            facts: ["It's just off the A835, south of Ullapool."],
            model: nil,
            sources: [
                Source(title: "Wikipedia: Corrieshalloch Gorge", url: "https://en.wikipedia.org/wiki/Corrieshalloch_Gorge"),
                Source(title: "Wikipedia: Forth Bridge", url: "https://en.wikipedia.org/wiki/Forth_Bridge")
            ], wiki: "Corrieshalloch Gorge", photoRadius: 700, reach: 500),
        Place(
            id: "rogie", category: .wild, name: "Rogie Falls", kind: "Where salmon jump", symbol: "drop",
            latitude: 57.58939, longitude: -4.60198, gridRef: "NH 446 585",
            intro: "Black water, white falls and a bridge that sways. In late summer the fish try to climb it.",
            facts: ["It's five to ten minutes on foot from the car park on the A835. There is a charge to park.", "August and September are best for salmon."],
            model: nil,
            sources: [
                Source(title: "Forestry and Land Scotland: Rogie Falls", url: "https://www.forestryandland.gov.scot/visit/rogie-falls"),
                Source(title: "Britain Express: Rogie Falls", url: "https://www.britainexpress.com/scotland/Highlands/countryside/rogie-falls.htm"),
                Source(title: "Inverness Courier: a walk to Rogie Falls", url: "https://inverness-courier.co.uk/lifestyle/leaping-for-joy-on-wander-in-the-woods-135325")
            ], photoRadius: 400, reach: 250),
        Place(
            id: "clootie", category: .built, name: "The Clootie Well", kind: "Trees full of rags", symbol: "leaf",
            latitude: 57.55271, longitude: -4.2736, gridRef: "NH 641 537",
            intro: "A wood beside the road where the trees are covered in bits of cloth. Every one was left by somebody with a wish.",
            facts: ["It's about two miles off the main road, from the roundabout at Tore. Parking is free.", "If you leave something, make it small, and cotton or wool, so that it can rot."],
            model: nil,
            sources: [
                Source(title: "Forestry and Land Scotland: Munlochy Clootie Well", url: "https://forestryandland.gov.scot/visit/munlochy-clootie-well"),
                Source(title: "Press and Journal: the Clootie Well", url: "https://pressandjournal.co.uk/fp/past-times/3881538/clootie-offerings-keep-centuries-of-healing-tradition-alive-at-black-isle-well"),
                Source(title: "Atlas Obscura: Clootie Well", url: "https://atlasobscura.com/places/clootie-well"),
                Source(title: "Live Breathe Scotland: the Clootie Well", url: "https://www.livebreathescotland.com/the-clootie-well/")
            ], photoRadius: 300, reach: 200),
        Place(
            id: "riverness", category: .built, name: "The River Ness", kind: "The first monster story", symbol: "water.waves",
            latitude: 57.4775, longitude: -4.2285, gridRef: "",
            intro: "Everyone looks for the monster in the loch. The oldest story about it happened in the river, and the river runs through Inverness.",
            facts: ["Anywhere along the river will do. Nobody knows which bit it was."],
            model: nil,
            sources: [
                Source(title: "Loch Ness Project: The Life of St Columba", url: "https://lochnessproject.org/ARCHIVE%20ROOM/papershtml/columba_loch_ness.htm"),
                Source(title: "University of the Highlands and Islands: Columba and Nessie", url: "https://uhi.ac.uk/en/research-enterprise/cultural/institute-for-northern-studies/blogs--exhibitions/mimirs-well-articles/columba-nessie-and-the-deadly-loathsome-little-creatures.html"),
                Source(title: "Wikipedia: Life of Columba", url: "https://en.wikipedia.org/wiki/Vita_Columbae")
            ], wiki: "River Ness", photoRadius: 500, reach: 500),
        Place(
            id: "clava", category: .built, name: "Clava Cairns", kind: "Older than almost anything", symbol: "circle.dashed",
            latitude: 57.46814, longitude: -4.08237, gridRef: "NH 752 439",
            intro: "Three great rings of stones under old trees. For a few days in the middle of winter, the setting sun points straight at them.",
            facts: ["It's free, and open all year.", "It's close to Culloden Battlefield, a few miles off the A9."],
            model: nil,
            sources: [
                Source(title: "Historic Environment Scotland: Clava Cairns", url: "https://www.historicenvironment.scot/visit/all/clava-cairns/"),
                Source(title: "Historic Environment Scotland: history of Clava Cairns", url: "https://www.historicenvironment.scot/visit/all/clava-cairns/history-and-stories/"),
                Source(title: "Historic Environment Scotland: SM90074", url: "https://portal.historicenvironment.scot/designation/SM90074")
            ], wiki: "Clava cairn", photoRadius: 200, reach: 180),
        Place(
            id: "carrbridge", category: .built, name: "The Coffin Bridge", kind: "Old bridge in Carrbridge", symbol: "point.topleft.down.to.point.bottomright.curvepath",
            latitude: 57.28384, longitude: -3.81585, gridRef: "NH 9063 2292",
            intro: "A thin stone rainbow over a river. It's more than three hundred years old, and most of it is missing.",
            facts: ["Look at it from the new bridge or the river bank. You can't walk over it."],
            model: nil,
            sources: [
                Source(title: "Wikipedia: Carrbridge Packhorse Bridge", url: "https://en.wikipedia.org/wiki/Carrbridge_Packhorse_Bridge"),
                Source(title: "Am Baile: Carr Bridge", url: "https://ambaile.org.uk/asset/32172"),
                Source(title: "Ancient Origins: the coffin bridge", url: "https://www.ancient-origins.net/ancient-places-europe/bridging-living-and-dead-scotlands-300-year-old-coffin-bridge-008300"),
                Source(title: "Wikipedia: Carrbridge", url: "https://en.wikipedia.org/wiki/Carrbridge")
            ], wiki: "Carrbridge Packhorse Bridge", photoRadius: 200, reach: 150),
        Place(
            id: "ruthven", category: .built, name: "Ruthven Barracks", kind: "Ruin on a green mound", symbol: "building.columns",
            latitude: 57.07222, longitude: -4.03944, gridRef: "",
            intro: "You can see it from the A9 at Kingussie: empty walls on top of a perfect little hill. Twelve men once held it against two hundred.",
            facts: ["It's free to go in, and there is plenty of room to run about."],
            model: nil,
            sources: [Source(title: "Wikipedia: Ruthven Barracks", url: "https://en.wikipedia.org/wiki/Ruthven_Barracks")],
            wiki: "Ruthven Barracks", photoRadius: 250, reach: 180),
        Place(
            id: "bruar", category: .wild, name: "Falls of Bruar", kind: "The river that wrote a letter", symbol: "tree",
            latitude: 56.77867, longitude: -3.93271, gridRef: "",
            intro: "A waterfall in a wood. The wood is here because a poet pretended to be the river, and asked nicely.",
            facts: ["The path starts beside the shop at the House of Bruar. The top bridge is about 800 metres up."],
            model: nil,
            sources: [Source(title: "Wikipedia: Falls of Bruar", url: "https://en.wikipedia.org/wiki/Falls_of_Bruar")],
            wiki: "Falls of Bruar", photoRadius: 600, reach: 300),
        Place(
            id: "leap", category: .wild, name: "Soldier's Leap", kind: "A very long jump", symbol: "figure.run",
            latitude: 56.74228, longitude: -3.77556, gridRef: "NN 915 626",
            intro: "Two rocks with a river roaring in between. A man being chased had about a second to decide.",
            facts: ["It's five minutes downhill from the Killiecrankie car park, which is £5.", "Mark out five and a half metres on the grass and see who can jump it."],
            model: nil,
            sources: [
                Source(title: "National Trust for Scotland: Killiecrankie", url: "https://www.nts.org.uk/Visit/Killiecrankie"),
                Source(title: "Gazetteer for Scotland: Soldier's Leap", url: "https://www.scottish-places.info/features/featurefirst7985.html"),
                Source(title: "Britain Express: Killiecrankie", url: "https://www.britainexpress.com/scotland/Tayside/countryside/killiecrankie.htm")
            ], photoRadius: 300, reach: 200),
        Place(
            id: "fishladder", category: .built, name: "The Fish Ladder", kind: "Stairs for salmon", symbol: "stairs",
            latitude: 56.69895, longitude: -3.74018, gridRef: "",
            intro: "Somebody built a dam across a river full of salmon. So they had to build the salmon some stairs.",
            facts: ["Salmon mostly come through from spring to autumn. In winter you still get the dam and the stairs."],
            model: nil,
            sources: [
                Source(title: "Wikipedia: Pitlochry fish ladder", url: "https://en.wikipedia.org/wiki/Pitlochry_fish_ladder"),
                Source(title: "SSE: The famous fish ladder", url: "https://www.sse.com/news-and-views/2015/08/the-famous-fish-ladder/")
            ], wiki: "Pitlochry fish ladder", photoRadius: 300, reach: 250),
        Place(
            id: "birnamoak", category: .wild, name: "The Birnam Oak", kind: "A tree from a play", symbol: "tree",
            latitude: 56.56085, longitude: -3.5766, gridRef: "NO 032 421",
            intro: "An oak so old that its arms have to be held up. It's said to be the last of a wood that went to war.",
            facts: ["It's on the river path in Birnam, across the Tay from Dunkeld."],
            model: nil,
            sources: [Source(title: "Wikipedia: Birnam Oak", url: "https://en.wikipedia.org/wiki/Birnam_Oak")],
            wiki: "Birnam Oak", photoRadius: 250, reach: 150),
        Place(
            id: "forthbridge", category: .built, name: "The Forth Bridge", kind: "Six and a half million rivets", symbol: "tram",
            latitude: 56.0004, longitude: -3.3886, gridRef: "",
            intro: "A red steel monster, a mile and a half long, that has been carrying trains since 1890.",
            facts: ["The best view is from the shore, in South Queensferry or North Queensferry."],
            model: nil,
            sources: [Source(title: "Wikipedia: Forth Bridge", url: "https://en.wikipedia.org/wiki/Forth_Bridge")],
            wiki: "Forth Bridge", photoRadius: 1500, reach: 1600)
    ].map { place in
        var told = place
        told.story = Stories.road[place.id] ?? []
        return told
    }
}

extension Stories {
    static let road: [String: [Page]] = [
        "ullapool": [
            Page(id: 1, kind: .known, title: "A town drawn on paper",
                 text: "In 1788 there were about twenty houses here. Then a company that wanted herring decided to build a whole town for the people who would catch them. An engineer called Thomas Telford planned it. That's why the streets are so straight."),
            Page(id: 2, kind: .known, title: "The ship that didn't come back",
                 text: "Fifteen years before that, in the summer of 1773, a ship called the Hector was waiting in this loch. She was old and small. Nearly 190 people went to Canada on her, and most of them came from round here. A piper went too."),
            Page(id: 3, kind: .known, title: "A new Loch Broom",
                 text: "It took eleven weeks, and it was a hard crossing. Not everybody lived to see the other side. The ones who did landed at Pictou, in Nova Scotia. One of them named his new home after the old one. There is still a Loch Broom in Canada.")
        ],
        "corrieshalloch": [
            Page(id: 1, kind: .known, title: "Cut by melting ice",
                 text: "At the end of the last ice age, an enormous amount of water had to go somewhere. It found a weak line in the rock and cut straight down. The gorge is about sixty metres deep. The waterfall drops forty-six of them in one go."),
            Page(id: 2, kind: .known, title: "The man who built the bridge",
                 text: "The bridge you're standing on is only 25 metres long. It was built by John Fowler. He also helped to design a rather bigger one, a mile and a half long, made of red steel. If you're driving south, you might see it.")
        ],
        "rogie": [
            Page(id: 1, kind: .known, title: "Going home the hard way",
                 text: "Salmon are born in rivers and then swim out to sea. Years later they come back up to have young of their own. Here that means jumping up a waterfall. In August and September you can stand and watch them try."),
            Page(id: 2, kind: .known, title: "The other way up",
                 text: "Look at the side of the falls. There's a staircase for fish, cut into the rock, for when the water is too low to jump. Now go out on the bridge and stand still. Is it moving, or are you?")
        ],
        "clootie": [
            Page(id: 1, kind: .known, title: "What you do",
                 text: "Clootie is Scots for a bit of cloth. If you were ill, you came to the spring, dipped a cloth in the water and tied it to a branch. As the cloth rotted away, people hoped the illness would go too."),
            Page(id: 2, kind: .legend, title: "Don't touch",
                 text: "Whatever you do, leave the other rags alone. It's very bad luck to take one away."),
            Page(id: 3, kind: .known, title: "The mystery tidier",
                 text: "In January 2022 somebody came and took nearly all of them. Thousands. Nobody had asked them to, and nobody was sure who it was. The rags have been coming back ever since.")
        ],
        "riverness": [
            Page(id: 1, kind: .legend, title: "The beast in the water",
                 text: "Nearly 1,500 years ago a monk called Columba came to this river. Some people on the bank were burying a man. They said a beast in the water had bitten him. Columba needed the boat on the other side, so he told his friend Luigne to swim across and get it."),
            Page(id: 2, kind: .legend, title: "Go back",
                 text: "Halfway over, the beast came up with a roar. It was one pole's length away from him. Columba raised his hand and told it to go no further. It stopped, and fled, as if somebody had pulled it back with ropes."),
            Page(id: 3, kind: .argued, title: "So what was it?",
                 text: "A monk called Adomnán wrote that down about a hundred years later. He told a lot of stories about Columba, and not all of them can be true. One idea is that it was a walrus. What do you think?")
        ],
        "clava": [
            Page(id: 1, kind: .known, title: "Four thousand years",
                 text: "People built these to bury their dead, about 4,000 years ago. There were no towns, no roads and no writing. Each cairn has a ring of standing stones round it. The tallest ones are always on the same side."),
            Page(id: 2, kind: .known, title: "The shortest day",
                 text: "Two of the cairns have a stone passage going in. Both passages point to the south-west, where the sun goes down in the middle of winter. Even the colours seem to have been chosen. The stones that catch the sunset are red."),
            Page(id: 3, kind: .argued, title: "Little cups",
                 text: "Some of the stones have small round hollows cut into them. They were carved before the cairns were built, and then used again. Nobody knows what they mean. See if you can find some.")
        ],
        "carrbridge": [
            Page(id: 1, kind: .known, title: "A bridge for the dead",
                 text: "The church was on the other side of the river. When the water was high, nobody could get across, not even for a funeral. So in 1717 they built this. That's why it's called the Coffin Bridge."),
            Page(id: 2, kind: .known, title: "The great flood",
                 text: "In 1829 so much rain fell that rivers all over the north burst out. They called it the Muckle Spate. It tore the sides off the bridge and left the thin arch in the middle. It has stood like that for nearly two hundred years."),
            Page(id: 3, kind: .known, title: "The golden spurtle",
                 text: "Every year people come to this village from all over the world to find out who makes the best porridge. The prize is a golden spurtle. A spurtle is the stick you stir it with.")
        ],
        "ruthven": [
            Page(id: 1, kind: .known, title: "Twelve against two hundred",
                 text: "The government built this to keep an eye on the Highlands. In August 1745 about 200 Jacobites came to take it. Inside there were twelve soldiers and a sergeant called Molloy. He said no, and he held it."),
            Page(id: 2, kind: .known, title: "The Wolf's hill",
                 text: "The mound is much older than the walls. There was a castle on it 800 years ago. One of its lords was a king's son who was so fierce that they called him the Wolf of Badenoch."),
            Page(id: 3, kind: .known, title: "Every man for himself",
                 text: "In April 1746 the Jacobites lost at Culloden. About 1,500 of them came here and waited for their prince to tell them what to do. His message said that each man should look after himself. They set fire to the barracks and went home.")
        ],
        "bruar": [
            Page(id: 1, kind: .known, title: "Dear Duke",
                 text: "Robert Burns came to see this waterfall in 1787. It was bare. There wasn't a tree. So he wrote a poem to the duke who owned it, and he pretended that it was from the river. The river asked, very politely, for some shade."),
            Page(id: 2, kind: .known, title: "Planter John",
                 text: "Burns died in 1796. After that, the duke started to plant. He put in 120,000 trees here, and more than fifteen million on all his land. People called him Planter John. He made the path you're walking on as well.")
        ],
        "leap": [
            Page(id: 1, kind: .known, title: "The wrong side of the river",
                 text: "On the 27th of July 1689 there was a battle up the hill. The government's soldiers lost, and ran. One of them was called Donald MacBean. He came down through these trees with Highlanders right behind him, and then there was no more ground."),
            Page(id: 2, kind: .argued, title: "Eighteen feet",
                 text: "He put down his gun and his hat, and jumped. He wrote about it himself years later, and he said that he lost a shoe. The gap is about five and a half metres. It could be true. Would you have made it?")
        ],
        "fishladder": [
            Page(id: 1, kind: .known, title: "Thirty-four steps",
                 text: "Each step is a pool, half a metre higher than the one before. There are 34 of them. The fish swim through a hole under the water into the next one. Three of the pools are bigger, so that they can have a rest."),
            Page(id: 2, kind: .known, title: "Counted, one by one",
                 text: "It was finished in 1951, and it was the first one like it in Scotland. A counter clicks every time a salmon goes through. In 2015 they said it was about four or five thousand a year, and a quarter of a million since it opened.")
        ],
        "birnamoak": [
            Page(id: 1, kind: .legend, title: "When the wood walked",
                 text: "In Shakespeare's play, Macbeth is told he's safe until Birnam Wood comes to his castle. He laughs. Woods can't walk. Then his enemies cut branches from the trees and hold them up as they march. From the castle wall it looks as if the whole wood is coming."),
            Page(id: 2, kind: .argued, title: "Was this tree there?",
                 text: "It's probably about 600 years old. That's old enough to have been here if Shakespeare ever came, and nobody is sure that he did. It isn't old enough for the real Macbeth, who was king almost a thousand years ago.")
        ],
        "forthbridge": [
            Page(id: 1, kind: .known, title: "Put together by hand",
                 text: "It has about six and a half million rivets, and people put in every one. At the busiest time there were 4,600 of them, high over the water, in all weathers. It opened in March 1890."),
            Page(id: 2, kind: .known, title: "The men in the boats",
                 text: "It was dangerous work, and more than seventy people died. Rowing boats waited in the river underneath in case anybody fell. They pulled eight people out alive."),
            Page(id: 3, kind: .known, title: "Never finished?",
                 text: "People say that painting the Forth Bridge never ends, because by the time you finish one end the other needs doing. It was never quite true. The last time, they used a paint that is meant to last for 25 years.")
        ]
    ]
}
