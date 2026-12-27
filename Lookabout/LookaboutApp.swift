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
        .sheet(item: $journey.arrived) { ArrivedScreen(place: $0) }
        .fullScreenCover(isPresented: Binding(get: { !journey.welcomed }, set: { _ in })) { WelcomeScreen() }
    }
}
