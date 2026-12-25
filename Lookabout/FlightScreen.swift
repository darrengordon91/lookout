import MapKit
import SwiftUI

/// Assynt from three billion years ago to today, flown over the real ground.
struct FlightStop: Identifiable {
    let id: Int
    let when: String
    let title: String
    let text: String
    let place: String?
    let latitude: Double
    let longitude: Double
    let distance: Double
    let heading: Double
    let pitch: Double

    var camera: MapCamera { MapCamera(centerCoordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude), distance: distance, heading: heading, pitch: pitch) }
    /// The same view, drifted round a little
    var drift: MapCamera { MapCamera(centerCoordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude), distance: distance * 0.9, heading: heading + 28, pitch: pitch) }
}

enum Flight {
    static let stops: [FlightStop] = [
        FlightStop(id: 0, when: "Three billion years ago", title: "The ground itself", text: "The grey rock here was already ancient before there were any animals on Earth.", place: "split", latitude: 58.18552, longitude: -5.33876, distance: 1500, heading: 60, pitch: 66),
        FlightStop(id: 1, when: "Then came the red rock, and the ice", title: "Suilven", text: "Red sandstone on top of the grey. Ice once covered the whole mountain, and scraped its sides steep.", place: "Suilven", latitude: 58.1140, longitude: -5.1330, distance: 5200, heading: 80, pitch: 75),
        FlightStop(id: 2, when: "When continents crashed", title: "Knockan Crag", text: "One slab of rock was pushed about 70 kilometres over the top of another. This is where people worked it out.", place: "knockan", latitude: 58.03887, longitude: -5.06212, distance: 2600, heading: 60, pitch: 66),
        FlightStop(id: 3, when: "47,000 years ago", title: "The Bone Caves", text: "Reindeer in the glen. Bears asleep in the caves. Perhaps even a polar bear.", place: "bonecaves", latitude: 58.1075, longitude: -4.9420, distance: 2400, heading: 120, pitch: 66),
        FlightStop(id: 4, when: "2,000 years ago", title: "Clachtoll Broch", text: "A tower on the shore burns down. The barley is still in the bowl when it is found in 2017.", place: "broch", latitude: 58.19555, longitude: -5.34214, distance: 1100, heading: 55, pitch: 66),
        FlightStop(id: 5, when: "1650", title: "Ardvreck Castle", text: "A man on the run asks for shelter. People still argue about what happened next.", place: "ardvreck", latitude: 58.16645, longitude: -4.99394, distance: 1400, heading: 110, pitch: 66),
        FlightStop(id: 6, when: "1737", title: "Calda House", text: "The grand house next door is set on fire, so that an enemy can never live in it.", place: "calda", latitude: 58.16390, longitude: -4.98680, distance: 1100, heading: 200, pitch: 64),
        FlightStop(id: 7, when: "1817", title: "The ones who left", text: "A preacher born at Clachtoll sails for Canada. In the end he leads more than 800 people to New Zealand.", place: "bothy", latitude: 58.18717, longitude: -5.33466, distance: 3000, heading: 85, pitch: 72),
        FlightStop(id: 8, when: "1943", title: "Kylesku", text: "Tiny submarines train here in secret, then set off to find a giant battleship.", place: "kylesku", latitude: 58.25738, longitude: -5.02737, distance: 3200, heading: 190, pitch: 68),
        FlightStop(id: 9, when: "1993", title: "The ones who stayed", text: "The crofters buy their own land. Nobody had done it like this before. Other places followed.", place: "crofters", latitude: 58.2200, longitude: -5.2700, distance: 14000, heading: 150, pitch: 66),
        FlightStop(id: 10, when: "Today", title: "Lochinver", text: "All of that, within a few miles of this harbour. Where will you go first?", place: "lochinver", latitude: 58.1480, longitude: -5.2350, distance: 4200, heading: 110, pitch: 72)
    ]
}

struct FlightScreen: View {
    let finished: (Place?) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var camera: MapCameraPosition = .camera(MapCamera(centerCoordinate: CLLocationCoordinate2D(latitude: 58.16, longitude: -5.20), distance: 60000, heading: 90, pitch: 50))
    @State private var index = 0
    @State private var playing = true

    private var stop: FlightStop { Flight.stops[index] }
    private var last: Bool { index == Flight.stops.count - 1 }

    var body: some View {
        Map(position: $camera, interactionModes: []) {
            if let place = Region.assynt.first(where: { $0.id == stop.place }) {
                Annotation(place.name, coordinate: place.coordinate, anchor: .center) {
                    PlacePin(place: place, visited: false, selected: true)
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.imagery(elevation: .realistic))
        .mapControlVisibility(.hidden)
        .safeAreaInset(edge: .top) { top }
        .safeAreaInset(edge: .bottom) { card }
        .task(id: "\(index) \(playing)") { await run() }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var top: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                ForEach(Flight.stops) { item in
                    Capsule().fill(.white.opacity(item.id <= index ? 1 : 0.35)).frame(height: 4)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Part \(index + 1) of \(Flight.stops.count)")
            Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).frame(width: 40, height: 40).background(.regularMaterial, in: Circle()) }
                .accessibilityLabel("Close")
        }
        .padding(.horizontal, 18)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(stop.when).font(.headline).foregroundStyle(.white.opacity(0.85))
            Text(stop.title).font(.system(.largeTitle, design: .serif, weight: .semibold))
            Text(stop.text).font(.system(.title3, design: .serif)).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                Button { choose() } label: { Text(last ? "Start here" : "Read this story").font(.headline).frame(maxWidth: .infinity, minHeight: 36) }
                    .buttonStyle(.borderedProminent)
                control("backward.end.fill", "Back") { if index > 0 { index -= 1 } }.disabled(index == 0)
                control(playing ? "pause.fill" : "play.fill", playing ? "Pause" : "Play") { playing.toggle() }
                control(last ? "arrow.counterclockwise" : "forward.end.fill", last ? "Start again" : "Next") { index = last ? 0 : index + 1 }
            }
            .padding(.top, 6)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(Color("StoryColour").opacity(0.94).ignoresSafeArea())
        .id(index)
        .transition(.opacity)
    }

    private func control(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.easeInOut(duration: 0.4)) { action() } } label: {
            Image(systemName: symbol).font(.headline).frame(width: 44, height: 50).background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .accessibilityLabel(label)
    }

    private func choose() {
        let place = Region.assynt.first { $0.id == stop.place }
        dismiss()
        finished(place)
    }

    @MainActor private func run() async {
        let here = stop
        if reduceMotion { camera = .camera(here.camera) } else { withAnimation(.easeInOut(duration: 4.5)) { camera = .camera(here.camera) } }
        guard playing else { return }
        do {
            try await Task.sleep(for: .seconds(4.6))
            if !reduceMotion { withAnimation(.linear(duration: 9)) { camera = .camera(here.drift) } }
            try await Task.sleep(for: .seconds(8.6))
        } catch { return }
        if !last { withAnimation(.easeInOut(duration: 0.6)) { index += 1 } }
    }
}
