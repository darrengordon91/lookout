import CoreLocation
import SwiftUI

/// Days out, with stops in order. The nearest one you haven't done comes first.
/// Times are our own rough guess for a family. Distances come from the walk guides listed on the places.
enum Outings {
    static let all: [Adventure] = [
        make("trip-road", "Stop the car", "The road", "Lochinver to the Forth, with fourteen reasons to get out.",
             "A long drive is only boring if you don't stop. Every one of these is close to the road. Do three. Do them backwards. Somebody in the back gets to choose.",
             "road.lanes", "carrbridge", Trip(stops: ["knockan", "ullapool", "corrieshalloch", "rogie", "clootie", "riverness", "clava", "carrbridge", "ruthven", "bruar", "leap", "fishladder", "birnamoak", "forthbridge"], time: "All day", far: "By car", bring: "Snacks")),
        make("trip-merlin", "Find Merlin", "Merlin", "A wizard's window, a witch's scratches and a grave by the river.",
             "Most people think Merlin belongs to King Arthur. Round here they tell it differently. Follow him up the Tweed, from a church window to the place where the story ends.",
             "sparkles", "stobo", Trip(stops: ["stobo", "altarstone", "tinnis", "merlin"], time: "Half a day", far: "By car", bring: "Wellies")),
        make("trip-map", "Scotland in a garden", "Giant map", "The whole country, made of concrete, behind a hotel.",
             "A Polish soldier built it to say thank you. Walk round Scotland in five minutes, and find your own house.",
             "map", "polishmap", Trip(stops: ["polishmap"], time: "An hour", far: "A stroll", bring: "Camera")),
        make("trip-tunnel", "The long dark tunnel", "Tunnel", "A castle, a bridge and six hundred metres with no lights.",
             "Walk up the river past the castle, cross the old railway bridge, then go back to town through the hill. A torch each, or it's no fun.",
             "flashlight.on.fill", "viaduct", Trip(stops: ["castle-Neidpath Castle", "viaduct", "tunnel"], time: "2 hours", far: "2.7 miles", bring: "Torches")),
        make("trip-cheese", "Cheese for the fairies", "Cheese Well", "Up an old road to a spring, with something in your pocket.",
             "For hundreds of years people crossed this moor and left the fairies a bit of cheese. It's a proper hill walk, so pick a good day.",
             "drop", "cheesewell", Trip(stops: ["cheesewell"], time: "3 hours", far: "5 miles", bring: "Cheese")),
        make("trip-romans", "March like a Roman", "Romans", "A lumpy field with a very big secret.",
             "Find the edge of a Roman fort and march round it. Then follow the ridge to a tiny church, and a stone with a snake on it.",
             "square.dashed", "lynekirk", Trip(stops: ["lynefort", "lynekirk"], time: "1 to 2 hours", far: "A short walk", bring: "Wellies")),
        make("trip-cross", "What was in the ground", "Cross Kirk", "A king's church, hidden behind the houses.",
             "It's five minutes from the shops and easy to miss. Good for a day when nobody wants to go far.",
             "building.columns", "find-door", Trip(stops: ["crosskirk"], time: "Half an hour", far: "In town", bring: "Nothing")),
        make("trip-fairy", "Seven years in three days", "Fairyland", "A stone, a fairy queen and a bridge that hadn't been built.",
             "Thomas fell asleep under a tree and woke up in a story. Start where he met the queen, find the bridge he said would come, and finish with a pig on a roof.",
             "sparkles", "rhymer", Trip(stops: ["rhymer", "leaderfoot", "melrose"], time: "Half a day", far: "By car", bring: "Warm coats")),
        make("trip-giant", "The giant in the woods", "The giant", "A short walk through the trees to somebody very tall.",
             "Nobody tells the children what's at the end of the path. That's the whole plan. Then stop up the road for the view, and a castle on a crag. It's shut inside from October to March, but outside is the best bit.",
             "figure.stand", "wallace", Trip(stops: ["wallace", "scottsview", "castle-Smailholm Tower"], time: "Half a day", far: "By car", bring: "A flask")),
        make("trip-gates", "The gates that never open", "Bear Gates", "Two stone bears, waiting for a king.",
             "It only takes ten minutes, so stop on the way to somewhere else. Then argue about which story is true.",
             "lock", "beargates", Trip(stops: ["beargates"], time: "10 minutes", far: "Roadside", bring: "Nothing")),
        make("trip-davie", "The man with the small door", "Davie", "A quiet valley, and somebody worth remembering.",
             "People were unkind to David Ritchie, so he made a place that fitted him. Find his stone, then drive on up the valley until it feels like the end of the world.",
             "leaf", "manorkirk", Trip(stops: ["manorkirk"], time: "An hour", far: "By car", bring: "Wellies")),
        make("trip-falls", "Up the horse's tail", "Waterfall", "A steep path, wild goats and a loch nobody can see from the road.",
             "One for a clear, dry day and good legs. You can stop at the waterfall and still feel you've been somewhere.",
             "drop", "greymare", Trip(stops: ["greymare"], time: "2 hours", far: "2.7 miles", bring: "Boots")),
        make("trip-time", "The missing years", "Siccar Point", "Two rocks that don't match, and what they proved.",
             "It's a long drive to a field, and then you look down on the place where people found out how old the world is. Go for the rocks and stay for the sea.",
             "square.3.layers.3d", "siccar", Trip(stops: ["siccar"], time: "An hour", far: "A short walk", bring: "Windproofs")),
        make("trip-ardvreck", "The castle and the party house", "Ardvreck", "Two ruins on one shore, and why both are empty.",
             "Start at the castle on the point. Then walk along the shore to the house that was meant to be better.",
             "crown", "ardvreck", Trip(stops: ["ardvreck", "calda"], time: "1 to 2 hours", far: "A short walk", bring: "Wellies")),
        make("trip-secret", "The secret in the loch", "Kylesku", "A bridge, a war and a very small submarine.",
             "Read the names on the cairn, then stand an X-craft on the grass at its real size. Bring somebody who thinks they've seen everything.",
             "water.waves", "kylesku", Trip(stops: ["kylesku"], time: "An hour", far: "Roadside", bring: "Your phone")),
        make("trip-shore", "The tower that burned", "Clachtoll", "A 2,000-year-old home, a split rock and a boy who went a long way.",
             "All on one beach. Go when the tide is out and there is plenty to find in between.",
             "water.waves", "broch", Trip(stops: ["broch", "split", "bothy"], time: "Half a day", far: "On the beach", bring: "A bucket")),
        make("trip-bones", "Bones in the cave", "Bone Caves", "Who was here before there were people?",
             "Up a quiet glen to caves in a white cliff. Reindeer antlers were found inside.",
             "pawprint", "bonecaves", Trip(stops: ["bonecaves"], time: "Half a day", far: "A hill walk", bring: "A torch"))
    ]

    private static func make(_ id: String, _ title: String, _ short: String, _ line: String, _ intro: String, _ symbol: String, _ cover: String, _ trip: Trip) -> Adventure {
        Adventure(id: id, title: title, short: short, line: line, intro: intro, symbol: symbol, cover: cover, sets: [], trip: trip)
    }
}

extension Adventure {
    func metres(from here: CLLocation?) -> Double? {
        guard let here else { return nil }
        return places.map { here.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) }.min()
    }
}

/// A photo of it, or the real ground from above where nobody has shared one.
struct AdventureCover: View {
    let adventure: Adventure
    @EnvironmentObject private var world: World

    var body: some View {
        let url = world.cover(adventure)
        Group {
            if url == nil, adventure.trip != nil, let place = Region.places.first(where: { $0.id == adventure.cover }) { FromAbove(place: place) } else { PlacePhoto(url: url) }
        }
        .task {
            guard adventure.trip != nil, let place = Region.places.first(where: { $0.id == adventure.cover }) else { return }
            await world.loadGallery(place)
        }
    }
}

/// One big, then the rest to swipe through.
struct OutingsRow: View {
    /// The far ones go lower down the page
    var far = false
    let open: (Adventure) -> Void
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var around: Around

    private func isDone(_ item: Adventure) -> Bool { let list = item.places; return !list.isEmpty && list.allSatisfy { journey.visited[$0.id] != nil } }

    /// The one you are on, then what is near, with the ones you have done at the end
    private var sorted: [(item: Adventure, far: Double)] {
        let here = around.spot.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude) }
        let all = Outings.all.map { (item: $0, done: isDone($0), far: $0.metres(from: here) ?? 0) }
        return all.sorted { a, b in
            // One you started in another part of the country can wait there
            let mine = (a.item.id == journey.adventure && a.far < 60_000, b.item.id == journey.adventure && b.far < 60_000)
            if mine.0 != mine.1 { return mine.0 }
            if a.done != b.done { return !a.done }
            return a.far < b.far
        }.map { ($0.item, $0.far) }
    }

    var body: some View {
        let list = sorted
        VStack(alignment: .leading, spacing: 14) {
            // Only a day out that starts near here gets to be the big one
            let first = list.first.flatMap { $0.far < 30_000 || ($0.item.id == journey.adventure && $0.far < 60_000) ? $0.item : nil }
            let rest = list.filter { $0.item.id != first?.id }
            if !far, let first { Button { open(first) } label: { card(first, big: true) }.buttonStyle(.plain) }
            if !far { row(nil, rest.filter { $0.far < 30_000 }.map(\.item)) }
            if far { row("Days out, a bit further", rest.filter { $0.far >= 30_000 && $0.far < 110_000 }.map(\.item))
            row("For another trip", rest.filter { $0.far >= 110_000 }.map(\.item)) }
        }
    }

    @ViewBuilder private func row(_ title: String?, _ items: [Adventure]) -> some View {
        if !items.isEmpty {
            if let title { Heading(title).padding(.top, 16) }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(items) { item in Button { open(item) } label: { card(item, big: false).frame(width: 236) }.buttonStyle(.plain) }
                }
            }
            .scrollClipDisabled()
        }
    }

    private func card(_ item: Adventure, big: Bool) -> some View {
        let far = item.metres(from: around.spot.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude) }).map { item.id == "trip-road" && $0 < 30_000 ? "join it anywhere" : $0 < 1000 ? "Right here" : "\(Int(($0 / 1000).rounded())) km away" }
        return AdventureCover(adventure: item).frame(height: big ? 430 : 250)
            .overlay { LinearGradient(colors: [.clear, .black.opacity(0.88)], startPoint: UnitPoint(x: 0.5, y: big ? 0.3 : 0.2), endPoint: .bottom) }
            .overlay(alignment: .topLeading) {
                if item.id == journey.adventure || isDone(item) {
                    Text(isDone(item) ? "Done" : "You're on this one").font(.subheadline.weight(.bold)).foregroundStyle(.black).padding(.horizontal, 14).padding(.vertical, 8).background(Paper.gorse, in: Capsule()).padding(14)
                }
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: big ? 8 : 4) {
                    Text(item.title).font(.scaled(big ? 38 : 22, .bold)).minimumScaleFactor(0.7)
                    if big { Text(item.line).font(.scaled(19)).opacity(0.92) }
                    Text([item.trip?.time, far].compactMap { $0 }.joined(separator: ", ")).font(.subheadline.weight(.semibold)).padding(.top, big ? 4 : 0)
                }
                .multilineTextAlignment(.leading).foregroundStyle(.white).padding(big ? 22 : 16)
            }
            .clipShape(RoundedRectangle(cornerRadius: big ? 30 : 24, style: .continuous))
            .contentShape(Rectangle())
    }
}
