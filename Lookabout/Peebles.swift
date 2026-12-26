import Foundation

// The Tweed and the valleys round it. Same rules as Assynt: every fact and story has a source on its place.
// Positions are converted from the grid references in those sources.

extension Region {
    static let tweed: [Place] = [
        Place(
            id: "polishmap", category: .built, name: "The Giant Map", kind: "All of Scotland, in a hotel garden", symbol: "map",
            latitude: 55.71219, longitude: -3.2169, gridRef: "NT 236 471",
            intro: "Scotland, made of concrete, 50 metres long. It's called the Great Polish Map of Scotland, and it sits in the trees behind a hotel.",
            facts: [
                "It's in the grounds of Barony Castle Hotel in Eddleston. It's free to see, and there is parking at the hotel.",
                "It took six summers to build, from 1974 to 1979.",
                "There is a viewing tower, so you can look down on the whole country."
            ],
            model: nil,
            sources: [
                Source(title: "Wikipedia: Great Polish Map of Scotland", url: "https://en.wikipedia.org/wiki/Great_Polish_Map_of_Scotland"),
                Source(title: "Historic Environment Scotland: LB51957", url: "https://portal.historicenvironment.scot/designation/LB51957")
            ], wiki: "Great Polish Map of Scotland", photoRadius: 300, reach: 120),
        Place(
            id: "stobo", category: .built, name: "Stobo Kirk", kind: "Very old church", symbol: "building.columns",
            latitude: 55.62554, longitude: -3.29938, gridRef: "NT 182 376",
            intro: "One of the oldest churches in Scotland that is still standing. There is an iron collar by the door and a wizard in the window.",
            facts: ["The church is normally open in daylight. It's still used, so go in quietly.", "There isn't much room to park."],
            model: nil,
            sources: [
                Source(title: "Wikipedia: Stobo Kirk", url: "https://en.wikipedia.org/wiki/Stobo_Kirk"),
                Source(title: "Canmore: site 49854", url: "https://canmore.org.uk/site/49854"),
                Source(title: "National Churches Trust: Stobo Kirk", url: "https://www.nationalchurchestrust.org/node/1317")
            ], wiki: "Stobo Kirk"),
        Place(
            id: "altarstone", category: .rock, name: "The Altar Stone", kind: "A boulder with two legends", symbol: "circle.bottomhalf.filled",
            latitude: 55.60806, longitude: -3.33955, gridRef: "NT 15710 35754",
            intro: "A boulder beside a quiet road, nearly as high as a ten-year-old. People say a wizard and a witch both left their story on it.",
            facts: ["It's across the road from the track to Altarstone Farm, about a mile along the road from Stobo to Dreva.", "It has also been called Merlin's Stone and Arthur's Stane."],
            model: nil,
            sources: [
                Source(title: "The Northern Antiquarian: Altar Stone, Stobo", url: "https://www.thenorthernantiquarian.org/tag/hares/"),
                Source(title: "Britain Express: Stobo Kirk", url: "https://www.britainexpress.com/scotland/Borders/churches/stobo-church.htm")
            ], photoRadius: 300),
        Place(
            id: "tinnis", category: .built, name: "Tinnis Castle", kind: "Hill fort above Drumelzier", symbol: "mountain.2",
            latitude: 55.59599, longitude: -3.3639, gridRef: "NT 1415 3444",
            intro: "A rocky hill that looks down on the whole village. A lord lived up there about 1,400 years ago.",
            facts: ["The sides are steep. You get a good look at it from the village.", "The bits of wall on top are from a much later castle, built in the 1300s."],
            model: nil,
            sources: [
                Source(title: "Current Archaeology: Unearthing ancient Tweeddale", url: "https://the-past.com/feature/unearthing-ancient-tweeddale-merlins-grave-and-other-lost-stories-embedded-in-the-landscape/"),
                Source(title: "Scotland Starts Here: Tinnis Castle", url: "https://scotlandstartshere.com/point-of-interest/tinnis-castle/"),
                Source(title: "The Wild Hunt: Merlin's grave in Scotland?", url: "https://wildhunt.org/2024/09/merlins-grave-in-scotland-archeologists-explain.html"),
                Source(title: "Medievalists.net: Drumelzier", url: "https://www.medievalists.net/2024/09/uncovering-merlins-scottish-legacy-new-archaeological-findings-at-drumelzier/")
            ], photoRadius: 450, reach: 450),
        Place(
            id: "merlin", category: .built, name: "Merlin's Grave", kind: "A legend by the river", symbol: "sparkles",
            latitude: 55.59666, longitude: -3.37567, gridRef: "NT 1341 3453",
            intro: "Maps have marked this spot by the Tweed since the 1700s. People have told the story for more than 500 years.",
            facts: ["It's about 200 yards from Drumelzier church, on flat ground by the river.", "It's farmland, so look out for animals and leave gates as you find them."],
            model: nil,
            sources: [
                Source(title: "Current Archaeology: Unearthing ancient Tweeddale", url: "https://the-past.com/feature/unearthing-ancient-tweeddale-merlins-grave-and-other-lost-stories-embedded-in-the-landscape/"),
                Source(title: "Canmore: site 49927", url: "https://canmore.org.uk/site/49927"),
                Source(title: "Wikipedia: Drumelzier", url: "https://en.wikipedia.org/wiki/Drumelzier")
            ], wiki: "Drumelzier", photoRadius: 450, reach: 180),
        Place(
            id: "viaduct", category: .built, name: "Neidpath Viaduct", kind: "Railway bridge you can walk over", symbol: "tram",
            latitude: 55.64921, longitude: -3.22061, gridRef: "NT 23283 40195",
            intro: "Eight stone arches carry an old railway over the Tweed. The trains have gone, so now it's yours.",
            facts: ["The first trains crossed in 1864.", "It is about 10 metres above the river."],
            model: nil,
            sources: [
                Source(title: "Canmore: site 131260", url: "https://canmore.org.uk/site/131260"),
                Source(title: "Wikipedia: Neidpath Viaduct", url: "https://en.wikipedia.org/wiki/Neidpath_Viaduct")
            ], wiki: "Neidpath Viaduct", photoRadius: 200),
        Place(
            id: "tunnel", category: .built, name: "Neidpath Tunnel", kind: "Old railway tunnel, no lights", symbol: "flashlight.on.fill",
            latitude: 55.64952, longitude: -3.2187, gridRef: "NT 23404 40227",
            intro: "Six hundred metres of dark. It bends, so there is a part in the middle where you can't see either end.",
            facts: ["Take a torch each. The ground is stony, and muddy at both ends.", "There is a path round by the river if you'd rather not."],
            model: nil,
            sources: [
                Source(title: "Railscot: Neidpath Tunnel", url: "https://www.railscot.co.uk/locations/N/Neidpath_Tunnel/"),
                Source(title: "Tweed Valley Blogger: 10 things to do in Peebles", url: "https://tweedvalleyblogger.com/blog/6i0rqy0c6ci0niu9w17h3ui0bcu6e9"),
                Source(title: "GPS Routes: Neidpath Tunnel and Castle", url: "https://www.gps-routes.co.uk/routes/home.nsf/RoutesLinksWalks/neidpath-tunnel-walking-route")
            ], photoRadius: 500),
        Place(
            id: "crosskirk", category: .built, name: "Cross Kirk", kind: "Ruined church in the town", symbol: "building.columns",
            latitude: 55.65425, longitude: -3.1925, gridRef: "NT 25062 40725",
            intro: "Behind the houses there is a ruined church with a tall tower. A king had it built because of something found in the ground.",
            facts: ["It was left empty in 1784, when a new church was built in the High Street.", "In between, friars lived here."],
            model: nil,
            sources: [
                Source(title: "Historic Environment Scotland: Cross Kirk", url: "https://www.historicenvironment.scot/visit/all/cross-kirk-peebles/history-and-stories/"),
                Source(title: "Canmore: site 51476", url: "https://canmore.org.uk/site/51476"),
                Source(title: "Britain Express: Cross Kirk", url: "https://www.britainexpress.com/scotland/Borders/churches/cross-kirk-peebles.htm"),
                Source(title: "Undiscovered Scotland: Cross Kirk", url: "https://undiscoveredscotland.co.uk/peebles/crosskirk")
            ], wiki: "Cross Kirk, Peebles", photoRadius: 120),
        Place(
            id: "lynefort", category: .built, name: "Lyne Roman Fort", kind: "Banks and ditches in the grass", symbol: "square.dashed",
            latitude: 55.65176, longitude: -3.29226, gridRef: "NT 18780 40560",
            intro: "It looks like a lumpy field. Then you see that the lumps are straight, and you are standing in a Roman fort.",
            facts: ["It's on grazing land, so there may be sheep or cows.", "The little hill beside it, Abbey Knowe, has a good view of it and a board that explains it."],
            model: nil,
            sources: [
                Source(title: "Biggar Archaeology: Lyne Heritage Trail", url: "https://biggararchaeology.org.uk/?p=1751"),
                Source(title: "Scotland Starts Here: Lyne Fort", url: "https://scotlandstartshere.com/point-of-interest/lyne-fort/"),
                Source(title: "Trimontium: Lyne Roman Fort", url: "https://www.trimontium.co.uk/?p=1553"),
                Source(title: "Undiscovered Scotland: Lyne Roman Fort", url: "https://undiscoveredscotland.co.uk/peebles/lyneromanfort/index.html")
            ], photoRadius: 300, reach: 160),
        Place(
            id: "lynekirk", category: .built, name: "Lyne Kirk", kind: "Tiny church on a ridge", symbol: "building.columns",
            latitude: 55.6515, longitude: -3.28592, gridRef: "NT 19178 40524",
            intro: "A very small church on a ridge above the road. One gravestone at the end of the churchyard is worth the climb.",
            facts: ["There has been a church here since the 1100s. This one was done up in 1644."],
            model: nil,
            sources: [
                Source(title: "Canmore: site 50033", url: "https://canmore.org.uk/site/50033"),
                Source(title: "Biggar Archaeology: Lyne Heritage Trail", url: "https://biggararchaeology.org.uk/?p=1751"),
                Source(title: "Wikipedia: Lyne Kirk", url: "https://en.wikipedia.org/wiki/Lyne_Kirk")
            ], wiki: "Lyne Kirk", photoRadius: 150),
        Place(
            id: "cheesewell", category: .wild, name: "The Cheese Well", kind: "A spring on Minch Moor", symbol: "drop",
            latitude: 55.5915, longitude: -3.02195, gridRef: "NT 3569 3357",
            intro: "High on an old road over the moor there is a spring. Travellers left cheese here for the fairies.",
            facts: ["Park behind the village hall in Traquair and follow the Southern Upland Way uphill. The walk to the top of the moor and back is about five miles.", "It's uphill nearly all the way there, and downhill all the way home."],
            model: nil,
            sources: [
                Source(title: "Canmore: site 78380", url: "https://canmore.org.uk/site/78380"),
                Source(title: "Rambling Scot: Minch Moor and the Cheese Well", url: "https://ramblingscot.com/walks/minch-moor-and-the-cheese-well/"),
                Source(title: "VisitScotland: Brown Knowe and the Three Brethren", url: "https://visitscotland.com/info/see-do/brown-knowe-and-the-three-brethren-p317021")
            ], photoRadius: 500)
    ].map { place in
        var told = place
        told.story = Stories.tweed[place.id] ?? []
        return told
    }
}

extension Stories {
    static let tweed: [String: [Page]] = [
        "polishmap": [
            Page(id: 1, kind: .known, title: "A country in a garden",
                 text: "Jan Tomasik was a Polish soldier in the war. Afterwards he stayed in Scotland and bought a hotel. He had once seen a huge model map of Belgium, and he wanted one of Scotland. So he had one built in his garden."),
            Page(id: 2, kind: .known, title: "Six summers",
                 text: "People came from Kraków, in Poland, to help. They laid out the coast, then shaped every hill by hand to match the maps. It took them from 1974 to 1979. Tomasik called it a gift to the Scottish people, to say thank you for how the Poles were treated in the war."),
            Page(id: 3, kind: .known, title: "The hills are too tall",
                 text: "They are meant to be. Each hill is five times higher than it should be, or you would hardly notice them. Water was led from a stream, through hidden pipes, to where the big rivers begin. Then it ran down to the sea by itself."),
            Page(id: 4, kind: .known, title: "Nearly lost",
                 text: "The hotel was sold in 1985 and the map began to fall apart. In 2010 some people decided to save it. It took them years. In April 2018 it opened again. Can you find where you are standing?")
        ],
        "stobo": [
            Page(id: 1, kind: .legend, title: "The saint who came first",
                 text: "They say there has been a church here since the 500s, and that Saint Mungo began it. He is the same Mungo who is the patron saint of Glasgow. The walls you can see are not that old, but parts of them are from the 1100s."),
            Page(id: 2, kind: .known, title: "The iron collar",
                 text: "Look in the porch. The iron collar hanging there is called the jougs. If you broke the church's rules, it could be locked round your neck, where everyone could see you. They were still using it in the 1700s."),
            Page(id: 3, kind: .legend, title: "A wizard in the window",
                 text: "Now go inside and look for the coloured window with two men in it. One is Saint Mungo. The other is Merlin. The story says they met near here, and the wild man of the woods let the saint baptise him. The next stop is where it happened.")
        ],
        "altarstone": [
            Page(id: 1, kind: .legend, title: "Where the wizard knelt",
                 text: "This is the stone in the window at Stobo. People say Merlin was living wild in these hills when Saint Mungo found him. It was here, on this boulder, that he was baptised."),
            Page(id: 2, kind: .legend, title: "The hare",
                 text: "Look at the top. There are scratches in the rock. They say a witch once turned herself into a hare to get away from someone. She leapt over the stone, and her claws left these marks."),
            Page(id: 3, kind: .argued, title: "Is this the right stone?",
                 text: "Some say a piece was cut from the top long ago to make the font in Stobo Kirk. Others say the real altar stone is the one inside the church. Both have been called Merlin's. You have seen them both now. Which one would you pick?")
        ],
        "tinnis": [
            Page(id: 1, kind: .known, title: "Look up",
                 text: "In 2022 a team of volunteers climbed that hill and started to dig. They found that people had lived up there in the late 500s and early 600s. That is exactly when the story of Merlin is set."),
            Page(id: 2, kind: .known, title: "Stone that melted",
                 text: "Some of the old walls had been in a fire so hot that the stone melted and stuck together. It must have been a huge blaze. You would have seen it for miles."),
            Page(id: 3, kind: .legend, title: "The king on the hill",
                 text: "In the story, a king called Meldred lived there. He caught the wild man and kept him, hoping to hear what would happen in the future. He did not like what he heard.")
        ],
        "merlin": [
            Page(id: 1, kind: .legend, title: "The wild man",
                 text: "There was once a man called Lailoken. He had seen a terrible battle, and he ran away to live in the woods. He knew things that had not happened yet. Later, people said that this was Merlin."),
            Page(id: 2, kind: .legend, title: "Three ways at once",
                 text: "He said he would die in three different ways, all at the same time. Nobody believed him. Then shepherds chased him with stones. He fell down the river bank, on to a sharp stake in a fish trap, with his head under the water. He had been right."),
            Page(id: 3, kind: .legend, title: "When the waters meet",
                 text: "There was an old rhyme too. It said that when the Tweed and the little burn met at Merlin's grave, Scotland and England would share one king. They say that on the day James the Sixth was crowned king of England, in 1603, the Tweed burst its banks, and they met."),
            Page(id: 4, kind: .argued, title: "Is anyone there?",
                 text: "Archaeologists looked under the spot on the map. They found nothing. But their survey showed something else close by: a pit, about the shape of a grave. Nobody can say whose it is. What do you think?")
        ],
        "viaduct": [
            Page(id: 1, kind: .known, title: "A bridge with a twist",
                 text: "The railway had to cross the river at an angle, and on a bend. So all eight arches are built on the slant. Go underneath and look up. The rows of stone don't run straight across. They twist."),
            Page(id: 2, kind: .known, title: "The last train",
                 text: "The first trains came over in 1864, on their way to Peebles. The last passengers crossed in June 1950. Listen for a minute. This would have been a noisy place.")
        ],
        "tunnel": [
            Page(id: 1, kind: .known, title: "Into the hill",
                 text: "Trains came through here for ninety years. The tunnel is 616 metres long. You will feel it get colder as you go in, even on a cold day."),
            Page(id: 2, kind: .known, title: "The bend",
                 text: "The tunnel curves. Behind you, the light gets smaller, and then it goes. For a little while there is no light from either end. Stop there. Everyone hold hands, turn off the torches, and count to ten.")
        ],
        "crosskirk": [
            Page(id: 1, kind: .known, title: "Something in the ground",
                 text: "An old book says that in May 1261 a beautiful cross was dug up, right here. Beside it was a stone with the name of a saint on it. King Alexander the Third had this church built on the spot."),
            Page(id: 2, kind: .argued, title: "A long way from home",
                 text: "They found an old pot with bones in it as well. People were sure that they belonged to Saint Nicholas. But he had lived in Turkey, about 900 years before. How would he have got to Peebles?"),
            Page(id: 3, kind: .known, title: "They looked again",
                 text: "People walked here from far away to see the cross. In 1924 archaeologists dug where the shrine had been. They found a small box made of stone. There were pieces of bone inside it.")
        ],
        "lynefort": [
            Page(id: 1, kind: .known, title: "A road through the hills",
                 text: "Nearly 1,900 years ago there was a Roman road along this valley. It joined two big forts, and this one stood between them. Soldiers, horses and messages went up and down it."),
            Page(id: 2, kind: .known, title: "Mud, wood and red stone",
                 text: "The wall round the outside was made of turf. The soldiers slept in long wooden huts. Only the important buildings were stone: the headquarters, the grain store and the commander's house. That's all under the grass now, but you can still walk round the edge."),
            Page(id: 3, kind: .known, title: "And then they left",
                 text: "They built it to last. But they were probably only here for a few years. Nobody ever built over it, so the shape of it is still in the field.")
        ],
        "lynekirk": [
            Page(id: 1, kind: .known, title: "The apple tree",
                 text: "Go to the far end of the churchyard and find the stone with a tree carved on it. That's Adam and Eve, with the snake. It was made in 1712, for a girl called Janet Veitch. She was sixteen."),
            Page(id: 2, kind: .known, title: "What the pictures say",
                 text: "Not everyone could read, so gravestones used pictures. Look for the skull. Look for the hourglass, which means that time runs out. Who do you think chose them?")
        ],
        "cheesewell": [
            Page(id: 1, kind: .legend, title: "Leave them something",
                 text: "This moor was a long, lonely crossing. People said that fairies lived by the spring. If you left them a bit of food, they would see you safely over. Cattle drovers dropped in crumbs of cheese."),
            Page(id: 2, kind: .known, title: "One of the oldest roads",
                 text: "Monks came this way, and drovers with their cattle, and an English king's army. The two carved stones are much newer. Somebody who lived nearby put them here in 1965. One has a thistle on it."),
            Page(id: 3, kind: .known, title: "Circles",
                 text: "On the way up you pass big circles cut in the heather. They look scattered. Keep walking until you reach the sculpture, then look back at them from there.")
        ]
    ]
}
