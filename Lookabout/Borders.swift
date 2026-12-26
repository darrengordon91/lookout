import Foundation

// Further out from Peebles. Same rules: a source for everything, legends marked.

extension Region {
    static let borders: [Place] = [
        Place(
            id: "rhymer", category: .built, name: "The Rhymer's Stone", kind: "Where the fairy queen stopped", symbol: "sparkles",
            latitude: 55.59363, longitude: -2.69116, gridRef: "NT 5654 3355",
            intro: "A stone under the Eildon Hills. It marks a tree that has gone, and a man who said he had been to fairyland.",
            facts: ["The Melrose Literary Society put the stone here in 1929.", "There is a viewpoint beside it, looking over the Tweed."],
            model: nil,
            sources: [
                Source(title: "Undiscovered Scotland: Rhymer's Stone", url: "https://www.undiscoveredscotland.co.uk/melrose/rhymersstone/index.html"),
                Source(title: "Canmore: site 55632", url: "https://canmore.org.uk/site/55632/eildontree-plantation"),
                Source(title: "Scotland Starts Here: Rhymer's Stone", url: "https://scotlandstartshere.com/point-of-interest/rhymers-stone/")
            ], photoRadius: 400),
        Place(
            id: "leaderfoot", category: .built, name: "Leaderfoot Viaduct", kind: "Nineteen arches over the Tweed", symbol: "tram",
            latitude: 55.60376, longitude: -2.67563, gridRef: "NT 57530 34668",
            intro: "A railway bridge on legs so thin that it doesn't look possible. The best place to see it is the old bridge next door.",
            facts: ["It opened in 1865, and trains used it for a hundred years.", "You look at this one rather than walk over it. The pin marks the old road bridge beside it."],
            model: nil,
            sources: [
                Source(title: "Historic Environment Scotland: LB15145", url: "https://portal.historicenvironment.scot/designation/LB15145"),
                Source(title: "Railscot: Leaderfoot Viaduct", url: "https://railscot.co.uk/locations/L/Leaderfoot_Viaduct"),
                Source(title: "Britain Express: Leaderfoot Viaduct", url: "https://britainexpress.com/scotland/Borders/properties/leaderfoot-viaduct.htm")
            ], wiki: "Leaderfoot Viaduct", photoRadius: 300, reach: 200),
        Place(
            id: "melrose", category: .built, name: "Melrose Abbey", kind: "Ruined abbey", symbol: "building.columns",
            latitude: 55.59841, longitude: -2.71886, gridRef: "NT 548 341",
            intro: "A king's heart is buried here, and there is a pig on the roof playing the bagpipes.",
            facts: ["There is a charge to go in. Check it's open before you set off in winter.", "King David the First founded it in 1136."],
            model: nil,
            sources: [
                Source(title: "Historic Environment Scotland: Melrose Abbey", url: "https://www.historicenvironment.scot/visit-a-place/places/melrose-abbey/"),
                Source(title: "Undiscovered Scotland: Melrose Abbey", url: "https://www.undiscoveredscotland.co.uk/melrose/melroseabbey/index.html"),
                Source(title: "Wikipedia: Melrose Abbey", url: "https://en.wikipedia.org/wiki/Melrose_Abbey")
            ], wiki: "Melrose Abbey", photoRadius: 150, reach: 120),
        Place(
            id: "wallace", category: .built, name: "The Wallace Statue", kind: "A giant in the woods", symbol: "figure.stand",
            latitude: 55.58619, longitude: -2.64953, gridRef: "NT 59156 32697",
            intro: "Walk through the trees and he is suddenly there: William Wallace, nine metres tall, in red stone.",
            facts: ["The path from the car park takes ten to fifteen minutes and is good all the way.", "It was the first statue of Wallace in Scotland."],
            model: nil,
            sources: [
                Source(title: "Undiscovered Scotland: William Wallace Statue", url: "https://www.undiscoveredscotland.co.uk/stboswells/wallacestatue"),
                Source(title: "Canmore: site 71817", url: "https://canmore.org.uk/site/71817"),
                Source(title: "Historical Marker Database: Wallace statue", url: "https://www.hmdb.org/m.asp?m=85740"),
                Source(title: "Atlas Obscura: Sir William Wallace Statue", url: "https://www.atlasobscura.com/places/sir-william-wallace-statue")
            ], wiki: "Statue of William Wallace, Bemersyde", photoRadius: 150),
        Place(
            id: "scottsview", category: .wild, name: "Scott's View", kind: "The writer's favourite view", symbol: "binoculars",
            latitude: 55.59971, longitude: -2.64747, gridRef: "NT 593 342",
            intro: "The Tweed bends round below you, with the three Eildon Hills behind. You can park right beside it.",
            facts: ["It's at the side of the road, so it's a good one for a wet day or a sleeping child."],
            model: nil,
            sources: [Source(title: "Wikipedia: Scott's View", url: "https://en.wikipedia.org/wiki/Scott%27s_View")], wiki: "Scott's View", photoRadius: 250),
        Place(
            id: "beargates", category: .built, name: "The Bear Gates", kind: "Gates that never open", symbol: "lock",
            latitude: 55.60531, longitude: -3.07094, gridRef: "",
            intro: "Two stone bears guard the front gates of Traquair House. Nobody has driven through them for more than two hundred years.",
            facts: ["You can see them from the road, even when the house is shut.", "In Scots they are called the Steekit Yetts, the stuck gates."],
            model: nil,
            sources: [
                Source(title: "Historic Environment Scotland: LB15430", url: "https://portal.historicenvironment.scot/designation/LB15430"),
                Source(title: "British Listed Buildings: Bear Gates", url: "https://britishlistedbuildings.co.uk/200349026-bear-gates-traquair-house-traquair"),
                Source(title: "Wikipedia: Traquair House", url: "https://en.wikipedia.org/wiki/Traquair_House")
            ], photoRadius: 300, reach: 120),
        Place(
            id: "manorkirk", category: .built, name: "Davie Ritchie's Stone", kind: "Churchyard in the Manor Valley", symbol: "leaf",
            latitude: 55.62904, longitude: -3.23979, gridRef: "NT 22036 37972",
            intro: "In a small churchyard there is a stone for a man people stared at. He built his own world, and a famous writer came to see it.",
            facts: ["The stone is from 1845. Two brothers from Peebles who published books paid for it.", "His cottage is a mile further up the valley. It's on a farm, so look from the road."],
            model: nil,
            sources: [
                Source(title: "British Listed Buildings: Manor Parish Church", url: "https://britishlistedbuildings.co.uk/200348922"),
                Source(title: "Geograph: Black Dwarf's Cottage", url: "https://www.geograph.org.uk/photo/3732732"),
                Source(title: "Wikipedia: Black Dwarf (personage)", url: "https://en.wikipedia.org/wiki/Black_Dwarf_(personage)"),
                Source(title: "Border Telegraph: the Black Dwarf", url: "https://www.bordertelegraph.com/news/16046813.nostalgia-story-sir-walters-black-dwarf/")
            ], photoRadius: 300),
        Place(
            id: "greymare", category: .wild, name: "Grey Mare's Tail", kind: "Waterfall in the hills", symbol: "drop",
            latitude: 55.4175, longitude: -3.2875, gridRef: "",
            intro: "Sixty metres of white water, falling out of a hidden valley. In a cold winter it can freeze.",
            facts: ["The car park is £5, or free for National Trust for Scotland members.", "It's a steep, clear path. Up to the loch and back is 2.7 miles and takes about two hours."],
            model: nil,
            sources: [
                Source(title: "National Trust for Scotland: Grey Mare's Tail", url: "https://www.nts.org.uk/greymarestail"),
                Source(title: "Countryfile: Grey Mare's Tail walk", url: "https://www.countryfile.com/walks/walk-grey-mares-tail-dumfries-and-galloway"),
                Source(title: "Wikipedia: Grey Mare's Tail", url: "https://en.wikipedia.org/wiki/Grey_Mare%27s_Tail,_Moffat_Hills")
            ], wiki: "Grey Mare's Tail, Moffat Hills", photoRadius: 700, reach: 350),
        Place(
            id: "siccar", category: .rock, name: "Siccar Point", kind: "Where time got longer", symbol: "square.3.layers.3d",
            latitude: 55.93219, longitude: -2.29854, gridRef: "NT 813 710",
            intro: "Red rock lies flat on top of grey rock that stands on its end. In 1788 one man looked at that and understood how old the Earth must be.",
            facts: ["It's a ten-minute walk through a field along the clifftop. You can see it all from the top.", "The last bit, down to the rocks, is a very steep grass slope."],
            model: nil,
            sources: [
                Source(title: "James Hutton Institute: Siccar Point", url: "https://james-hutton.hutton.ac.uk/huttontrail/siccarpoint"),
                Source(title: "Geological Society: Siccar Point", url: "https://www.geolsoc.org.uk/GeositesSiccarPoint"),
                Source(title: "British Geological Survey: Siccar Point", url: "https://earthwise.bgs.ac.uk/index.php/Geology_of_Siccar_Point_and_Pease_Bay_-_an_excursion")
            ], wiki: "Siccar Point", photoRadius: 400, reach: 200)
    ].map { place in
        var told = place
        told.story = Stories.borders[place.id] ?? []
        return told
    }
}

extension Stories {
    static let borders: [String: [Page]] = [
        "rhymer": [
            Page(id: 1, kind: .legend, title: "The lady on the grey horse",
                 text: "About 750 years ago a man called Thomas fell asleep here, under a tree. When he woke up, a woman was looking down at him from a grey horse. She was the queen of the fairies. She dared him to kiss her, and he did."),
            Page(id: 2, kind: .legend, title: "Three days, or seven years?",
                 text: "She took him to her own country, inside the hills. He stayed three days. When he came home, seven years had gone by. After that, they say, he could only tell the truth, and he could see what was going to happen."),
            Page(id: 3, kind: .legend, title: "One more thing",
                 text: "Thomas said that one day you would be able to see a bridge over the Tweed from this tree. There was no bridge. Go to the viewpoint and look down the valley. What can you see?")
        ],
        "leaderfoot": [
            Page(id: 1, kind: .known, title: "Legs like a heron",
                 text: "It stands nearly 40 metres above the river, on nineteen arches. The stone legs are so slim that the engineers worried about them while they were building it. The first trains crossed in 1865."),
            Page(id: 2, kind: .known, title: "Three bridges and a fort",
                 text: "You are standing on one of three bridges, side by side, from three different times. And in the field behind the viaduct there was once a huge Roman fort. They named it after the three hills: Trimontium."),
            Page(id: 3, kind: .legend, title: "The bridge in the story",
                 text: "This is the bridge you can see from the Rhymer's Stone. Some people say it's the one Thomas saw, six hundred years before anybody built it.")
        ],
        "melrose": [
            Page(id: 1, kind: .known, title: "A pig with bagpipes",
                 text: "Most of the people who carved this place were showing off. Look up. There are angels playing lutes, cooks with ladles, and goblins. High on the outside of the roof there is a pig, and it is playing the bagpipes. Nobody wrote down why."),
            Page(id: 2, kind: .argued, title: "Whose heart?",
                 text: "King Robert the Bruce wanted his heart buried here. In 1921 somebody found a small lead box under the floor. It was opened by scientists in the 1990s, and there was a human heart inside. No other heart is written down as being buried here. It is almost certainly his. Nobody can prove it."),
            Page(id: 3, kind: .known, title: "Put back",
                 text: "In June 1998 they buried it again, where it had been. There is a round stone over it now.")
        ],
        "wallace": [
            Page(id: 1, kind: .known, title: "A giant in the trees",
                 text: "An earl called David Erskine wanted Scotland to remember William Wallace. So he had this made, out of red stone, and stood it on a cliff above the river. They unveiled it on the 22nd of September 1814."),
            Page(id: 2, kind: .known, title: "He used to be white",
                 text: "When he was new he was painted white, and you could see him for miles. The paint wore off long ago. He has been looking over the Tweed for more than two hundred years.")
        ],
        "scottsview": [
            Page(id: 1, kind: .legend, title: "The horses who stopped",
                 text: "Sir Walter Scott wrote some of the most famous books in the world, and he loved this view. He stopped here so often that his horses learned to do it by themselves. When he died, they pulled his coffin along this road. People say they stopped one last time, so that he could look."),
            Page(id: 2, kind: .argued, title: "What really happened",
                 text: "The funeral did come this way, in 1832, and it did stop here. But somebody who was there said it was because of an accident on the road. Which one would you tell people?")
        ],
        "beargates": [
            Page(id: 1, kind: .legend, title: "Not until a king comes",
                 text: "In 1745 Bonnie Prince Charlie came to Traquair. He was on his way to try to win back the crown. When he left, the earl shut these gates behind him. He said they would never open again until a Stuart was king."),
            Page(id: 2, kind: .argued, title: "Or was it this?",
                 text: "Old records say the gates were really shut in 1796. The earl's wife had died, and he could not bear for anyone else to drive through them. One story is about a prince. The other is about a sad man. Either way, they are still closed."),
            Page(id: 3, kind: .known, title: "Look at the bears",
                 text: "Each one is holding a shield. It has two words on it, very old advice: Judge Nought. The workmen who put the bears up there were given four gallons of ale.")
        ],
        "manorkirk": [
            Page(id: 1, kind: .known, title: "The door that fitted",
                 text: "David Ritchie was about three and a half feet tall. In the city people were unkind to him, so he came here. His cottage had a door just high enough for him, and anyone taller had to bend down to come in."),
            Page(id: 2, kind: .known, title: "The garden",
                 text: "He kept bees and grew vegetables, and he was very good at it. He was also very strong. People still point to a great stone in a wall by the road, and say that he carried it there."),
            Page(id: 3, kind: .known, title: "The visitor",
                 text: "In 1797 a young man bent down and came in. It was Walter Scott. He never forgot it. Years later he put Davie in a book, and changed him into somebody much stranger. The real man was a gardener.")
        ],
        "greymare": [
            Page(id: 1, kind: .known, title: "The hanging valley",
                 text: "The water comes from a loch you can't see from the road. There is another valley up there, high above this one, and the river has nowhere to go but over the edge. It falls 60 metres. From far away it looks like a white horse's tail."),
            Page(id: 2, kind: .known, title: "Who lives here",
                 text: "Look for wild goats on the slopes. Peregrine falcons nest on the cliffs. And in the loch at the top there is a small silver fish called a vendace. It's the rarest freshwater fish in Britain, and it was brought here to keep it safe.")
        ],
        "siccar": [
            Page(id: 1, kind: .known, title: "Two rocks that don't match",
                 text: "Look at the bottom. Those grey layers are standing straight up, like books on a shelf. Now look at the red layers lying across the top. How could that happen?"),
            Page(id: 2, kind: .known, title: "What he worked out",
                 text: "James Hutton was a farmer who thought about rocks. He came here by boat in 1788. The grey rock had been mud on the bottom of a sea. It had turned to stone, tipped up on its end, and been worn flat. Then the red sand had landed on top, and turned to stone as well. All of that takes a very, very long time."),
            Page(id: 3, kind: .known, title: "The world got older",
                 text: "Most people then believed that the Earth was about six thousand years old. Hutton could see that it had to be far older than anyone had imagined. Put a hand across the join, and you are touching millions of missing years.")
        ]
    ]
}
