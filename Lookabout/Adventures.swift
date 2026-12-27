import CoreLocation
import SwiftUI

/// What a day out needs, and where it stops.
struct Trip: Hashable {
    let stops: [String]
    let time: String
    let far: String
    let bring: String
}

struct Adventure: Identifiable, Hashable {
    let id: String
    let title: String
    let short: String
    let line: String
    let intro: String
    let symbol: String
    /// A place, or a find, whose photo goes on the front
    let cover: String
    let sets: [FindSet]
    /// Set for a day out with stops in order. Without it, this is a kind of day.
    var trip: Trip? = nil

    var places: [Place] {
        if let trip { return trip.stops.compactMap { stop in Region.places.first { $0.id == stop } } }
        return switch id {
        case "castles": Region.places.filter { $0.category == .castle }
        case "mountains": Region.known.filter { $0.category == .hill }.sorted { (Hills.find($0.id)?.height ?? 0) > (Hills.find($1.id)?.height ?? 0) } + Region.nearby.filter { $0.symbol == "mountain.2" }
        case "past": stops + Region.nearby.filter { $0.category == .built }
        case "woods": stops + Region.nearby.filter { $0.symbol == "leaf" }
        case "shore": stops + Region.places.filter { $0.category == .beach }
        case "birds": stops + Region.places.filter { $0.category == .bird }
        case "flowers": stops + Region.places.filter { $0.category == .flower }
        default: stops
        }
    }
    private var stops: [Place] { (Adventures.stops[id] ?? []).compactMap { stop in Region.local.first { $0.id == stop } } }
    var finds: [Find] { trip.map { trip in Finds.all.filter { !Set($0.places).isDisjoint(with: trip.stops) && $0.set == .secret } } ?? sets.flatMap(\.finds) }
}

enum Adventures {
    static func find(_ id: String?) -> Adventure? { (Outings.all + all).first { $0.id == id } }

    static func all(for party: Party) -> [Adventure] { party.order.compactMap(find) }

    static let all: [Adventure] = [
        Adventure(id: "castles", title: "Castles with the family", short: "Castles", line: "Towers, sieges and room to run about.",
                  intro: "Sixty-four castles, all over Scotland. Each one lights up five kilometres of your map. Look for the toilet.",
                  symbol: "crown", cover: "castle-Eilean Donan", sets: [.castle]),
        Adventure(id: "mountains", title: "Munros and mountains", short: "Mountains", line: "A long walk up, and the whole world at the top.",
                  intro: "The nearest ones come first. Stand on top and the map clears for miles. Seven of them you can turn round in 3D before you go.",
                  symbol: "mountain.2", cover: "Suilven", sets: []),
        Adventure(id: "shore", title: "Beaches and rock pools", short: "Beaches", line: "Low tide, a bucket and nothing else to do.",
                  intro: "Move the map along any coast and its beaches appear. Nine small things to find on the sand.",
                  symbol: "beach.umbrella", cover: "hermit", sets: [.shore]),
        Adventure(id: "birds", title: "Birds", short: "Birds", line: "Sit still and let them come to you.",
                  intro: "Cliffs, islands and marshes where there is nearly always something to see. Get your own photo and it goes in your collection.",
                  symbol: "bird", cover: "find-puffin", sets: [.bird]),
        Adventure(id: "flowers", title: "Flowers and gardens", short: "Flowers", line: "There is something out in every month.",
                  intro: "Gardens, gorges and hillsides. Each flower tells you when to look.",
                  symbol: "camera.macro", cover: "find-bluebell", sets: [.plant]),
        Adventure(id: "wild", title: "Wild animals", short: "Animals", line: "Otters, deer and a cow with a fringe.",
                  intro: "They will probably see you first. Early and late are best.",
                  symbol: "pawprint", cover: "find-otter", sets: [.animal]),
        Adventure(id: "woods", title: "Into the woods", short: "Woods", line: "Bark, berries and things that look like ears.",
                  intro: "You don't have to go far for these. Any wood will do, and some of the best are out in winter.",
                  symbol: "tree", cover: "find-elfcup", sets: [.wood]),
        Adventure(id: "past", title: "People who were here", short: "People", line: "A siege, a secret and a house that burned.",
                  intro: "Places where something happened. Each one has a story to hear while you stand in it.",
                  symbol: "figure.walk", cover: "calda", sets: []),
        Adventure(id: "rocks", title: "Three billion years", short: "Rocks", line: "The oldest rock in Britain, and the arguments about it.",
                  intro: "The oldest rock in Britain is in the far north-west, and you can put your hand on it. There are eleven to collect.",
                  symbol: "square.3.layers.3d", cover: "split", sets: [.rock])
    ]

    static let stops: [String: [String]] = [
        "shore": ["hermit", "split", "broch", "whiteshore"],
        "birds": ["stoer", "oldman"],
        "flowers": ["bonecaves", "Quinag"],
        "past": ["ullapool", "clootie", "riverness", "clava", "carrbridge", "ruthven", "fishladder", "forthbridge", "ardvreck", "calda", "broch", "bothy", "crofters", "kylesku", "hermit", "lochinver", "merlin", "crosskirk", "lynefort", "stobo", "tunnel", "polishmap", "cheesewell", "rhymer", "melrose", "wallace", "beargates", "manorkirk", "leaderfoot"],
        "wild": ["whiteshore", "bonecaves", "stoer", "Quinag", "lochinver", "crofters", "kylesku", "greymare", "cheesewell"],
        "woods": ["birnamoak", "bruar", "leap", "rogie", "whiteshore", "wallace", "cheesewell"],
        "rocks": ["siccar", "split", "knockan", "bonecaves", "ardvreck", "hermit", "oldman", "whiteshore"]
    ]
}

extension World {
    func cover(_ adventure: Adventure) -> URL? {
        if adventure.cover.hasPrefix("find-"), let find = Finds.all.first(where: { "find-" + $0.id == adventure.cover }) { return photo(of: find)?.url }
        let place = Region.places.first { $0.id == adventure.cover || $0.id.hasPrefix(adventure.cover) } ?? adventure.places.first
        return place.flatMap { photos(for: $0).first?.url }
    }
}

struct AdventuresScreen: View {
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var around: Around
    @State private var open: Adventure?
    @State private var place: Place?
    @State private var searching = false
    @State private var chosen: Place?
    @State private var choosing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SpotHeader(search: { searching = true }, choose: { choosing = true }).padding(.horizontal, 4).padding(.top, 16)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Party.allCases) { party in
                            let on = journey.party == party
                            Button { withAnimation(.snappy) { journey.party = party } } label: {
                                Label(party.title, systemImage: party.symbol).font(.subheadline.weight(.semibold)).padding(.horizontal, 16).frame(minHeight: 44)
                                    .foregroundStyle(on ? .white : .black).background(on ? .black : Paper.mist, in: Capsule())
                            }
                            .buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .scrollClipDisabled()
                if around.going != nil { AroundRow(onTheWay: true) { place = $0 }.padding(.horizontal, 4).padding(.vertical, 8) }
                if around.travelling != nil, around.spot?.here == true, around.going == nil { AroundRow { place = $0 }.padding(.horizontal, 4).padding(.vertical, 8) }
                if around.spot != nil { OutingsRow { open = $0 } }
                if around.travelling == nil || around.spot?.here != true { AroundRow { place = $0 }.padding(.horizontal, 4).padding(.top, 14) }
                StoriesRow().padding(.horizontal, 4).padding(.top, 18)
                if around.spot != nil { OutingsRow(far: true) { open = $0 } }
                TodayRow().padding(.horizontal, 4).padding(.vertical, 18)
                Text("Or pick a kind of day").font(.scaled(30, .bold)).padding(.horizontal, 4).padding(.top, 6)
                ForEach(Array(Adventures.all(for: journey.party).enumerated()), id: \.element.id) { index, item in
                    Button { open = item } label: { card(item, big: index == 0) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 24)
        }
        .background(.white)
        .fullScreenCover(item: $open) { AdventurePage(adventure: $0) }
        .fullScreenCover(item: $place) { PlacePages(place: $0) }
        .sheet(isPresented: $choosing) { SearchScreen(pick: { around.go(to: $0.name, $0.coordinate) }, town: { name, c in withAnimation(.snappy) { around.go(to: name, c) } }, going: true) }
        .sheet(isPresented: $searching, onDismiss: { if let next = chosen { chosen = nil; place = next } }) { SearchScreen(pick: { chosen = $0 }) { name, c in withAnimation(.snappy) { around.look(at: name, c) } } }
    }

    private func card(_ item: Adventure, big: Bool) -> some View {
        let places = item.places.filter { !$0.isNear }
        let byPlace = item.sets.isEmpty || item.id == "castles"
        let total = byPlace ? places.count : item.finds.count
        let done = byPlace ? places.filter { journey.visited[$0.id] != nil }.count : item.finds.filter { journey.found[$0.id] != nil }.count
        return PlacePhoto(url: world.cover(item)).frame(height: big ? 300 : 210)
            .overlay { LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: UnitPoint(x: 0.5, y: 0.25), endPoint: .bottom) }
            .overlay(alignment: .topLeading) {
                if journey.adventure == item.id { Text("On your map").font(.subheadline.weight(.bold)).foregroundStyle(.black).padding(.horizontal, 14).padding(.vertical, 8).background(.white, in: Capsule()).padding(16) }
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title).font(.scaled(big ? 32 : 26, .bold))
                    Text(item.line).font(.scaled(18)).opacity(0.9)
                    HStack(spacing: 12) {
                        GeometryReader { box in
                            ZStack(alignment: .leading) {
                                Capsule().fill(.white.opacity(0.3))
                                Capsule().fill(Paper.gorse).frame(width: box.size.width * CGFloat(done) / CGFloat(max(total, 1)))
                            }
                        }
                        .frame(height: 4)
                        Text("\(done) of \(total)").font(.subheadline.weight(.semibold)).monospacedDigit()
                    }
                    .padding(.top, 8)
                }
                .multilineTextAlignment(.leading).foregroundStyle(.white).padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .contentShape(Rectangle())
    }
}

struct AdventurePage: View {
    let adventure: Adventure
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var around: Around
    @Environment(\.dismiss) private var dismiss
    @State private var open: Place?
    @State private var flying = false
    @State private var landed: Place?

    private var stops: [Place] {
        guard adventure.trip == nil, let spot = around.spot else { return adventure.places }
        func far(_ p: Place) -> Double { spot.metres(to: p.coordinate) }
        return Array(adventure.places.sorted { far($0) < far($1) }.prefix(40))
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                cover
                VStack(alignment: .leading, spacing: 20) {
                    Text(adventure.intro).font(.scaled(23, .medium)).lineSpacing(5)
                    if adventure.id == "rocks" {
                        Button { flying = true } label: { Label("Fly through it", systemImage: "play.fill") }.buttonStyle(QuietButton())
                    }
                }
                .padding(20)
                if let trip = adventure.trip {
                    FigureRow(figures: [Figure(value: trip.time, label: "About"), Figure(value: trip.far, label: "How far"), Figure(value: trip.bring, label: "Bring")]).padding(.horizontal, 20).padding(.bottom, 22)
                    FindsRow(finds: adventure.finds, title: "Secrets to find").padding(.horizontal, 20).padding(.vertical, 18)
                    Heading(adventure.places.count == 1 ? "Where it is" : "The way to go").padding(.horizontal, 20).padding(.top, 26).padding(.bottom, 14)
                }
                ForEach(adventure.sets) { set in
                    FindsRow(finds: set.finds, title: set.rawValue).padding(.horizontal, 20).padding(.vertical, 18)
                }
                if !adventure.sets.isEmpty { Heading("Where to go").padding(.horizontal, 20).padding(.top, 26).padding(.bottom, 14) }
                ForEach(stops) { place in
                    Button { open = place } label: {
                        if let hill = Hills.find(place.id), adventure.id == "mountains" { HillRow(hill: hill) } else { stop(place) }
                    }
                    .buttonStyle(.plain)
                }
                if adventure.id == "mountains" { munros }
            }
            .padding(.bottom, 24)
        }
        .ignoresSafeArea(edges: .top)
        .background(.white)
        .task { for place in stops.prefix(8) { await world.loadGallery(place) } }
        .overlay(alignment: .topTrailing) { RoundButton(symbol: "xmark", label: "Close") { dismiss() }.padding(.horizontal, 16) }
        .safeAreaInset(edge: .bottom) {
            let on = journey.adventure == adventure.id
            Button { journey.adventure = on ? nil : adventure.id; if !on { journey.tab = .map }; dismiss() } label: { Text(on ? "Take it off the map" : adventure.trip == nil ? "Start this one" : "Start this adventure") }
                .buttonStyle(GoButton())
                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 4).background(.white)
        }
        .fullScreenCover(item: $open) { PlacePages(place: $0) }
        .fullScreenCover(isPresented: $flying, onDismiss: { open = landed; landed = nil }) { FlightScreen { landed = $0 } }
    }

    private var cover: some View {
        AdventureCover(adventure: adventure).frame(height: 460)
            .overlay { LinearGradient(colors: [.black.opacity(0.2), .clear, .black.opacity(0.85)], startPoint: .top, endPoint: .bottom) }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(adventure.title).font(.scaled(46, .bold)).minimumScaleFactor(0.7)
                    Text(adventure.line).font(.title3)
                }
                .foregroundStyle(.white).padding(20)
            }
    }

    private func stop(_ place: Place) -> some View {
        let been = journey.visited[place.id] != nil
        let photo = world.photos(for: place).first
        return Group { if photo == nil { FromAbove(place: place) } else { PlacePhoto(url: photo?.url) } }.frame(height: 230)
            .overlay { LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .center, endPoint: .bottom) }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(place.name).font(.title2.weight(.bold))
                    Text([place.kind, location.distanceText(to: place.coordinate)].compactMap { $0 }.joined(separator: ", ")).font(.subheadline).opacity(0.9)
                }
                .multilineTextAlignment(.leading).foregroundStyle(.white).padding(18)
            }
            .overlay(alignment: .topTrailing) { if been { FoundTick().padding(14) } }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .contentShape(Rectangle())
            .padding(.horizontal, 16).padding(.bottom, 12)
    }

    private var munros: some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading("What's a Munro?")
            Text("A Scottish mountain over 3,000 feet, or 914 metres. There are 282 of them. Corbetts come next, from 762 metres, then Grahams, from 610. Some of the best to look at are the small ones.")
                .font(.scaled(19)).lineSpacing(6)
        }
        .padding(20).padding(.vertical, 24)
    }
}

/// A mountain from the side people know it by.
struct HillRow: View {
    let hill: Hill
    @EnvironmentObject private var journey: Journey

    var body: some View {
        let climbed = journey.visited[hill.id] != nil
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(hill.id).font(.scaled(32, .bold))
                Spacer()
                Text("\(hill.height) m").font(.title2.weight(.semibold)).monospacedDigit()
            }
            .padding(.horizontal, 20)
            HStack(spacing: 6) {
                if climbed { Image(systemName: "checkmark.circle.fill") }
                Text(climbed ? "Climbed" : hill.kind.rawValue)
            }
            .font(.headline).foregroundStyle(climbed ? .black : Paper.quiet).padding(.horizontal, 20).padding(.top, 2)
            Image(uiImage: UIImage(named: hill.file + "-face.jpg") ?? UIImage()).resizable().scaledToFit()
                .overlay(alignment: .bottom) { LinearGradient(colors: [.white.opacity(0), .white], startPoint: .top, endPoint: .bottom).frame(height: 70) }
                .accessibilityHidden(true)
        }
        .padding(.top, 30)
        .contentShape(Rectangle())
    }
}
