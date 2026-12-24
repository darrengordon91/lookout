import SwiftUI

@main
struct LookaboutApp: App {
    @StateObject private var location = LocationModel()
    @StateObject private var notebook = Notebook()
    @StateObject private var journey = Journey()
    @StateObject private var world = World()

    var body: some Scene {
        WindowGroup {
            MapScreen()
                .environmentObject(location)
                .environmentObject(notebook)
                .environmentObject(journey)
                .environmentObject(world)
                .tint(Color.accentColor)
        }
    }
}
