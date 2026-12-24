import CoreLocation

/// Castles to visit. Positions, photos and introductions are looked up by name, never typed in.
struct Castle: Hashable {
    let number: Int
    let name: String
    let wiki: String
    let area: String
}

enum Castles {
    /// Exact positions for castles whose Wikipedia position is rounded. From Historic Environment Scotland records.
    static let exact: [String: CLLocationCoordinate2D] = [
        "Dirleton Castle": CLLocationCoordinate2D(latitude: 56.0459, longitude: -2.7781)
    ]

    static let areas = ["Highlands", "Skye and the islands", "Argyll", "Aberdeenshire and Moray", "Perthshire, Angus and Fife", "Stirling and the Forth", "Edinburgh and the Lothians", "The Borders", "South and west"]
    static let all: [Castle] = [
        Castle(number: 1, name: "Ardvreck Castle", wiki: "Ardvreck Castle", area: "Highlands"),
        Castle(number: 2, name: "Eilean Donan Castle", wiki: "Eilean Donan", area: "Highlands"),
        Castle(number: 3, name: "Urquhart Castle", wiki: "Urquhart Castle", area: "Highlands"),
        Castle(number: 4, name: "Dunrobin Castle", wiki: "Dunrobin Castle", area: "Highlands"),
        Castle(number: 5, name: "Castle of Mey", wiki: "Castle of Mey", area: "Highlands"),
        Castle(number: 6, name: "Castle Sinclair Girnigoe", wiki: "Castle Sinclair Girnigoe", area: "Highlands"),
        Castle(number: 7, name: "Castle Varrich", wiki: "Castle Varrich", area: "Highlands"),
        Castle(number: 8, name: "Cawdor Castle", wiki: "Cawdor Castle", area: "Highlands"),
        Castle(number: 9, name: "Castle Tioram", wiki: "Castle Tioram", area: "Highlands"),
        Castle(number: 10, name: "Mingary Castle", wiki: "Mingary Castle", area: "Highlands"),
        Castle(number: 11, name: "Strome Castle", wiki: "Strome Castle", area: "Highlands"),
        Castle(number: 12, name: "Lochindorb Castle", wiki: "Lochindorb Castle", area: "Highlands"),
        Castle(number: 13, name: "Inverlochy Castle", wiki: "Inverlochy Castle", area: "Highlands"),
        Castle(number: 14, name: "Dunvegan Castle", wiki: "Dunvegan Castle", area: "Skye and the islands"),
        Castle(number: 15, name: "Duntulm Castle", wiki: "Duntulm Castle", area: "Skye and the islands"),
        Castle(number: 16, name: "Kisimul Castle", wiki: "Kisimul Castle", area: "Skye and the islands"),
        Castle(number: 17, name: "Duart Castle", wiki: "Duart Castle", area: "Skye and the islands"),
        Castle(number: 18, name: "Brodick Castle", wiki: "Brodick Castle", area: "Skye and the islands"),
        Castle(number: 19, name: "Rothesay Castle", wiki: "Rothesay Castle", area: "Skye and the islands"),
        Castle(number: 20, name: "Noltland Castle", wiki: "Noltland Castle", area: "Skye and the islands"),
        Castle(number: 21, name: "Scalloway Castle", wiki: "Scalloway Castle", area: "Skye and the islands"),
        Castle(number: 22, name: "Kilchurn Castle", wiki: "Kilchurn Castle", area: "Argyll"),
        Castle(number: 23, name: "Castle Stalker", wiki: "Castle Stalker", area: "Argyll"),
        Castle(number: 24, name: "Inveraray Castle", wiki: "Inveraray Castle", area: "Argyll"),
        Castle(number: 25, name: "Dunstaffnage Castle", wiki: "Dunstaffnage Castle", area: "Argyll"),
        Castle(number: 26, name: "Dunollie Castle", wiki: "Dunollie Castle", area: "Argyll"),
        Castle(number: 27, name: "Carnasserie Castle", wiki: "Carnasserie Castle", area: "Argyll"),
        Castle(number: 28, name: "Skipness Castle", wiki: "Skipness Castle", area: "Argyll"),
        Castle(number: 29, name: "Dunnottar Castle", wiki: "Dunnottar Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 30, name: "Balmoral Castle", wiki: "Balmoral Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 31, name: "Crathes Castle", wiki: "Crathes Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 32, name: "Craigievar Castle", wiki: "Craigievar Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 33, name: "Castle Fraser", wiki: "Castle Fraser", area: "Aberdeenshire and Moray"),
        Castle(number: 34, name: "Drum Castle", wiki: "Drum Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 35, name: "Fyvie Castle", wiki: "Fyvie Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 36, name: "Huntly Castle", wiki: "Huntly Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 37, name: "Kildrummy Castle", wiki: "Kildrummy Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 38, name: "Corgarff Castle", wiki: "Corgarff Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 39, name: "Slains Castle", wiki: "New Slains Castle", area: "Aberdeenshire and Moray"),
        Castle(number: 40, name: "Glamis Castle", wiki: "Glamis Castle", area: "Perthshire, Angus and Fife"),
        Castle(number: 41, name: "Blair Castle", wiki: "Blair Castle", area: "Perthshire, Angus and Fife"),
        Castle(number: 42, name: "Edzell Castle", wiki: "Edzell Castle", area: "Perthshire, Angus and Fife"),
        Castle(number: 43, name: "Huntingtower Castle", wiki: "Huntingtower Castle", area: "Perthshire, Angus and Fife"),
        Castle(number: 44, name: "Lochleven Castle", wiki: "Loch Leven Castle", area: "Perthshire, Angus and Fife"),
        Castle(number: 45, name: "St Andrews Castle", wiki: "St Andrews Castle", area: "Perthshire, Angus and Fife"),
        Castle(number: 46, name: "Stirling Castle", wiki: "Stirling Castle", area: "Stirling and the Forth"),
        Castle(number: 47, name: "Doune Castle", wiki: "Doune Castle", area: "Stirling and the Forth"),
        Castle(number: 48, name: "Castle Campbell", wiki: "Castle Campbell", area: "Stirling and the Forth"),
        Castle(number: 49, name: "Blackness Castle", wiki: "Blackness Castle", area: "Stirling and the Forth"),
        Castle(number: 50, name: "Edinburgh Castle", wiki: "Edinburgh Castle", area: "Edinburgh and the Lothians"),
        Castle(number: 51, name: "Craigmillar Castle", wiki: "Craigmillar Castle", area: "Edinburgh and the Lothians"),
        Castle(number: 52, name: "Tantallon Castle", wiki: "Tantallon Castle", area: "Edinburgh and the Lothians"),
        Castle(number: 53, name: "Dirleton Castle", wiki: "Dirleton Castle", area: "Edinburgh and the Lothians"),
        Castle(number: 54, name: "Crichton Castle", wiki: "Crichton Castle", area: "Edinburgh and the Lothians"),
        Castle(number: 55, name: "Borthwick Castle", wiki: "Borthwick Castle", area: "Edinburgh and the Lothians"),
        Castle(number: 56, name: "Neidpath Castle", wiki: "Neidpath Castle", area: "The Borders"),
        Castle(number: 57, name: "Hermitage Castle", wiki: "Hermitage Castle", area: "The Borders"),
        Castle(number: 58, name: "Smailholm Tower", wiki: "Smailholm Tower", area: "The Borders"),
        Castle(number: 59, name: "Floors Castle", wiki: "Floors Castle", area: "The Borders"),
        Castle(number: 60, name: "Caerlaverock Castle", wiki: "Caerlaverock Castle", area: "South and west"),
        Castle(number: 61, name: "Threave Castle", wiki: "Threave Castle", area: "South and west"),
        Castle(number: 62, name: "Drumlanrig Castle", wiki: "Drumlanrig Castle", area: "South and west"),
        Castle(number: 63, name: "Culzean Castle", wiki: "Culzean Castle", area: "South and west"),
        Castle(number: 64, name: "Bothwell Castle", wiki: "Bothwell Castle", area: "South and west")
    ]
}

extension Place {
    init(castle: Castle, entry: World.Entry) {
        self.init(
            id: "castle-" + castle.wiki, category: .castle, name: castle.name, kind: "Castle, " + castle.area, symbol: "crown",
            latitude: Castles.exact[castle.wiki]?.latitude ?? entry.latitude, longitude: Castles.exact[castle.wiki]?.longitude ?? entry.longitude, gridRef: "",
            intro: entry.intro, facts: [], lookFor: [
                "The way in, and how it was defended",
                "The oldest-looking stone you can find",
                "Somewhere a person could have kept watch",
                "Something that has been mended or changed"
            ],
            care: "Check opening times before you go. If it is a ruin, look from outside unless there is a marked way in.",
            model: nil,
            sources: entry.page.map { [Source(title: "Wikipedia: " + castle.name + " (CC BY-SA 4.0)", url: $0.absoluteString)] } ?? [],
            wiki: castle.wiki, number: castle.number, photoRadius: 250, story: [])
    }
}
