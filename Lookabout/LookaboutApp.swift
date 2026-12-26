import SwiftUI

@main
struct LookaboutApp: App {
    @StateObject private var location = LocationModel()
    @StateObject private var notebook = Notebook()
    @StateObject private var journey = Journey()
    @StateObject private var world = World()

    var body: some Scene {
        WindowGroup {
            Tabs()
                .environmentObject(location)
                .environmentObject(notebook)
                .environmentObject(journey)
                .environmentObject(world)
                .tint(.black)
                .preferredColorScheme(.light)
        }
    }
}

struct Tabs: View {
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel

    var body: some View {
        TabView(selection: $journey.tab) {
            MapScreen().tabItem { Label("Map", systemImage: "map") }.tag(Journey.Tab.map)
            AdventuresScreen().tabItem { Label("Adventures", systemImage: "signpost.right") }.tag(Journey.Tab.adventures)
            CollectionsScreen().tabItem { Label("Collection", systemImage: "square.grid.2x2") }.tag(Journey.Tab.collection)
        }
        .onAppear { location.moved = { [journey] in journey.moved(to: $0) } }
        .fullScreenCover(isPresented: Binding(get: { !journey.welcomed }, set: { _ in })) { WelcomeScreen() }
    }
}
