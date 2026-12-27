import SwiftUI

@main
struct LookaboutApp: App {
    @StateObject private var location = LocationModel()
    @StateObject private var notebook = Notebook()
    @StateObject private var journey = Journey()
    @StateObject private var world = World()
    @StateObject private var around = Around()

    var body: some Scene {
        WindowGroup {
            Tabs()
                .environmentObject(location)
                .environmentObject(notebook)
                .environmentObject(journey)
                .environmentObject(world)
                .environmentObject(around)
                .tint(.black)
                .preferredColorScheme(.light)
        }
    }
}

struct Tabs: View {
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var world: World
    @EnvironmentObject private var around: Around

    /// Nobody stops the car for a place without a picture
    private var worthwhile: [Place] { Region.places.filter { !$0.isNear || !world.photos(for: $0).isEmpty } }

    var body: some View {
        TabView(selection: $journey.tab) {
            AdventuresScreen().tabItem { Label("Today", systemImage: "signpost.right") }.tag(Journey.Tab.adventures)
            MapScreen().tabItem { Label("Map", systemImage: "map") }.tag(Journey.Tab.map)
            LogScreen().tabItem { Label("Log", systemImage: "book.closed") }.tag(Journey.Tab.log)
            CollectionsScreen().tabItem { Label("Collection", systemImage: "square.grid.2x2") }.tag(Journey.Tab.collection)
        }
        .onAppear {
            location.moved = { [journey, around] in journey.moved(to: $0); around.moved(to: $0) }
            if journey.welcomed { location.start() }
        }
        .onChange(of: journey.welcomed) { _, done in if done { location.start() } }
        .task { await world.load(); journey.light() }
        .task(id: around.spot.map { [$0.latitude, $0.longitude] }) {
            guard let spot = around.spot else { return }
            await world.loadBeaches(near: spot.coordinate, metres: 15_000)
            await world.loadNearby(spot.coordinate)
        }
        .task(id: around.route.map { [$0.latitude, $0.longitude] }) {
            around.pickStops(from: worthwhile, done: Set(journey.visited.keys))
            for point in stride(from: 0, to: around.route.count, by: 4).map({ around.route[$0] }) {
                if Task.isCancelled { return }
                await world.loadNearby(point, wide: false)
            }
        }
        .onChange(of: world.known) { around.pickStops(from: worthwhile, done: Set(journey.visited.keys)) }
        .onChange(of: around.spot) { around.pickStops(from: worthwhile, done: Set(journey.visited.keys)) }
        .onChange(of: around.going) { _, place in if place != nil { journey.adventure = nil } }
        .sheet(item: $journey.arrived) { ArrivedScreen(place: $0) }
        .fullScreenCover(isPresented: Binding(get: { !journey.welcomed }, set: { _ in })) { WelcomeScreen() }
    }
}
