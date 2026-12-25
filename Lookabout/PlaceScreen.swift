import MapKit
import SwiftUI

struct PlaceScreen: View {
    @State private var place: Place
    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @Environment(\.dismiss) private var dismiss
    @StateObject private var orbit = OrbitModel()
    @State private var then = false
    @State private var current = 0
    @State private var showAR = false
    @State private var show3D = false
    @State private var reading = false
    @State private var writing = false
    @State private var seen: Set<String> = []
    @State private var expanded = false

    init(place: Place) { _place = State(initialValue: place) }

    private var photos: [Photo] { world.photos(for: place) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                hero
                VStack(alignment: .leading, spacing: 28) {
                    heading
                    if !place.story.isEmpty { storyButton }
                    if let model = place.model { reconstruction(model) }
                    lookFor
                    actions
                    if !place.facts.isEmpty {
                        section("Good to know") { ForEach(place.facts, id: \.self) { Text($0) } }
                    }
                    section("Take care") { Text(place.care) }
                    if let leads = Leads.all[place.id] { leadsOn(leads) }
                    sources
                }
                .padding(20)
            }
        }
        .id(place.id)
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark").font(.headline).frame(width: 40, height: 40).background(.regularMaterial, in: Circle())
            }
            .padding(14).accessibilityLabel("Close")
        }
        .task(id: place.id) { await world.loadGallery(place) }
        .fullScreenCover(isPresented: $showAR) { if let model = place.model { PlaceModelScreen(model: model) } }
        .fullScreenCover(isPresented: $show3D) { if let model = place.model { ModelViewerScreen(model: model) } }
        .fullScreenCover(isPresented: $reading) { StoryScreen(place: place, photo: photos.first?.url) }
        .sheet(isPresented: $writing) { EntryEditor(placeID: place.id) }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottom) {
                if then, let model = place.model {
                    OrbitView(model: model, orbit: orbit)
                } else if photos.isEmpty {
                    ZStack {
                        place.category.colour
                        Image(systemName: place.symbol).font(.system(size: 64)).foregroundStyle(.white.opacity(0.8))
                    }
                } else {
                    TabView(selection: $current) {
                        ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in PlacePhoto(url: photo.url).tag(index) }
                    }
                    .tabViewStyle(.page(indexDisplayMode: photos.count > 1 && place.model == nil ? .always : .never))
                }
                if place.model != nil {
                    Picker("When", selection: $then) {
                        Text("Now").tag(false)
                        Text("Then").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(6)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .frame(width: 220)
                    .padding(.bottom, 14)
                }
            }
            .frame(height: 340)
            Group {
                if then {
                    Text("A reconstruction. Some of it is our best guess.")
                } else if photos.indices.contains(current) {
                    Link("Photo: \(photos[current].credit), \(photos[current].licence)", destination: photos[current].page).lineLimit(2)
                }
            }
            .font(.caption).foregroundStyle(.secondary).padding(.horizontal, 20)
        }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(place.name).font(.largeTitle.weight(.bold))
            Text([place.kind, location.distanceText(to: place.coordinate)].compactMap { $0 }.joined(separator: ", ")).font(.subheadline).foregroundStyle(.secondary)
            Text(place.intro).font(.title3).lineLimit(long && !expanded ? 4 : nil)
            if long { Button(expanded ? "Show less" : "Read more") { withAnimation { expanded.toggle() } }.font(.headline).frame(minHeight: 36) }
            Button { journey.setVisited(place, journey.visited[place.id] == nil) } label: {
                Label(journey.visited[place.id].map { "You were here on \($0.formatted(date: .abbreviated, time: .omitted))" } ?? "I've been here",
                      systemImage: journey.visited[place.id] == nil ? "circle" : "checkmark.circle.fill")
                    .font(.headline).frame(minHeight: 44)
            }
        }
    }

    private var storyButton: some View {
        Button { reading = true } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text("Read the story").font(.subheadline.weight(.medium)).opacity(0.85)
                Text(place.story[0].title).font(.system(.title, design: .serif, weight: .semibold)).multilineTextAlignment(.leading)
                Text("\(place.story.count) short parts to read aloud").font(.subheadline).opacity(0.85)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color("StoryColour"), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func reconstruction(_ model: SiteModel) -> some View {
        section(model.title) {
            HStack(spacing: 10) {
                Button { showAR = true } label: { Label("Stand it up here", systemImage: "arkit").font(.headline).frame(maxWidth: .infinity, minHeight: 40) }.buttonStyle(.borderedProminent)
                Button { show3D = true } label: { Label("Explore", systemImage: "rotate.3d").font(.headline).frame(minHeight: 40) }.buttonStyle(.bordered)
            }
            Text(model.evidence).font(.footnote).foregroundStyle(.secondary)
        }
    }

    /// Castle introductions borrowed from Wikipedia can run on
    private var long: Bool { place.story.isEmpty && place.intro.count > 220 }

    private func leadsOn(_ leads: [Lead]) -> some View {
        section("Where this leads") {
            ForEach(leads) { lead in
                if let next = lead.place {
                    Button { go(next) } label: {
                        HStack(spacing: 14) {
                            PlacePhoto(url: world.photos(for: next).first?.url).frame(width: 92, height: 72).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(lead.why).font(.headline).multilineTextAlignment(.leading)
                                Text(next.name).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func go(_ next: Place) {
        current = 0
        then = false
        expanded = false
        seen = []
        withAnimation(.easeInOut(duration: 0.3)) { place = next }
    }

    private var lookFor: some View {
        section("Look for") {
            ForEach(place.lookFor, id: \.self) { item in
                Button { if seen.contains(item) { seen.remove(item) } else { seen.insert(item) } } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Image(systemName: seen.contains(item) ? "eye.fill" : "eye")
                        Text(item).font(.title3).foregroundStyle(Color.primary).multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: 44)
                }
                .accessibilityAddTraits(seen.contains(item) ? .isSelected : [])
            }
        }
    }

    private var actions: some View {
        HStack(spacing: 10) {
            Button { writing = true } label: { Label("Draw it", systemImage: "pencil.and.scribble").font(.headline).frame(maxWidth: .infinity, minHeight: 40) }
            Button { directions() } label: { Label("Directions", systemImage: "car").font(.headline).frame(maxWidth: .infinity, minHeight: 40) }
        }
        .buttonStyle(.bordered)
    }

    private var sources: some View {
        section("Where this comes from") {
            ForEach(place.sources, id: \.self) { source in
                if let url = URL(string: source.url) { Link(source.title, destination: url).font(.subheadline) }
            }
            if !photos.isEmpty { Text("Photos from Wikimedia Commons. Tap a credit to see the original.").font(.subheadline).foregroundStyle(.secondary) }
            if !place.gridRef.isEmpty { Text("Grid reference \(place.gridRef)").font(.subheadline).foregroundStyle(.secondary) }
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.title2.weight(.semibold))
            content()
        }
    }

    private func directions() {
        let item = MKMapItem(placemark: MKPlacemark(coordinate: place.coordinate))
        item.name = place.name
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
}
