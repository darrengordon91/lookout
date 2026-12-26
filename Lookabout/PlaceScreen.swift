import MapKit
import SwiftUI

/// Holds a page and lets one place lead to the next.
struct PlacePages: View {
    @State private var trail: [Place]
    @Environment(\.dismiss) private var dismiss

    init(place: Place) { _trail = State(initialValue: [place]) }

    var body: some View {
        let place = trail[trail.count - 1]
        Group {
            if let hill = Hills.find(place.id) { MountainPage(place: place, hill: hill, go: go) } else { PlacePage(place: place, go: go) }
        }
        .id(place.id)
        .transition(.opacity)
        .overlay(alignment: .top) {
            HStack {
                if trail.count > 1 { RoundButton(symbol: "chevron.left", label: "Back") { _ = withAnimation { trail.removeLast() } } }
                Spacer()
                RoundButton(symbol: "xmark", label: "Close") { dismiss() }
            }
            .padding(.horizontal, 16)
        }
        .background(.white)
    }

    private func go(_ next: Place) { withAnimation(.easeInOut(duration: 0.3)) { trail.append(next) } }
}

struct PlacePage: View {
    let place: Place
    let go: (Place) -> Void
    @EnvironmentObject private var world: World
    @EnvironmentObject private var location: LocationModel
    @StateObject private var orbit = OrbitModel()
    @State private var showAR = false
    @State private var show3D = false
    @State private var telling = false

    private var photos: [Photo] { world.photos(for: place) }
    private var pages: [Page] { place.story.isEmpty ? (place.wiki.flatMap { world.articles[$0] } ?? []) : place.story }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 48) {
                VStack(alignment: .leading, spacing: 24) {
                    hero
                    VStack(alignment: .leading, spacing: 24) {
                        FigureRow(figures: figures)
                    }
                    .padding(.horizontal, 20)
                }
                if let model = place.model { reconstruction(model) }
                FindsRow(finds: Finds.at(place.id)).padding(.horizontal, 20)
                SmallMap(place: place)
                Chapters(pages: pages, photos: Array(photos.dropFirst()))
                if !place.facts.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {
                        Heading("Good to know")
                        ForEach(place.facts, id: \.self) { Text($0).font(.scaled(17)).lineSpacing(4) }
                    }
                    .padding(.horizontal, 20)
                }
                LeadsOn(place: place, go: go).padding(.horizontal, 20)
                SourcesList(place: place).padding(.horizontal, 20)
            }
            .padding(.bottom, 30)
        }
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom) { PlaceBar(place: place) }
        .task {
            await world.loadGallery(place)
            if place.story.isEmpty { await world.loadArticle(place) }
        }
        .fullScreenCover(isPresented: $showAR) { if let model = place.model { PlaceModelScreen(model: model) } }
        .fullScreenCover(isPresented: $telling) { TellScreen(place: place, pages: pages, go: go) }
        .fullScreenCover(isPresented: $show3D) { if let model = place.model { ModelViewerScreen(model: model) } }
    }

    /// Wikipedia introductions can run on
    private var firstLines: String {
        let parts = place.intro.components(separatedBy: ". ")
        guard parts.count > 2 else { return place.intro }
        return parts.prefix(2).joined(separator: ". ") + "."
    }

    private var figures: [Figure] {
        if let known = Figures.all[place.id] { return known }
        var list: [Figure] = []
        if let number = place.number { list.append(Figure(value: "\(number)", label: "of \(Castles.all.count) castles")) }
        if let far = location.distanceText(to: place.coordinate) { list.append(Figure(value: far.replacingOccurrences(of: " away", with: ""), label: "Away")) }
        list.append(Figure(value: Region.area(at: place.coordinate), label: "Area"))
        return list
    }

    private var hero: some View {
        Color.black
            .containerRelativeFrame(.vertical) { height, _ in height * 1.02 }
            .overlay(alignment: .top) {
                Group {
                    // Nobody has shared a photo of some beaches, so look down on the real thing
                    if photos.isEmpty { FromAbove(place: place) } else { PlacePhoto(url: photos.first?.url) }
                }
                .containerRelativeFrame(.vertical) { height, _ in height * 0.66 }
                    .overlay { LinearGradient(stops: [.init(color: .black.opacity(0.35), location: 0), .init(color: .clear, location: 0.25), .init(color: .clear, location: 0.5), .init(color: .black, location: 1)], startPoint: .top, endPoint: .bottom) }
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(place.kind).font(.headline).opacity(0.9)
                    Text(place.name).font(.scaled(50, .bold)).minimumScaleFactor(0.6)
                    Text(place.story.isEmpty ? firstLines : place.intro).font(.scaled(20)).lineSpacing(4).lineLimit(6)
                    if !pages.isEmpty {
                        Button { telling = true } label: {
                            Label("Start the story", systemImage: "play.fill").font(.headline).foregroundStyle(.black).frame(maxWidth: .infinity, minHeight: 54).background(Paper.gorse, in: Capsule())
                        }
                        .buttonStyle(.plain).padding(.top, 8)
                    }
                    if let photo = photos.first { Link("\(photo.credit), \(photo.licence)", destination: photo.page).font(.caption).opacity(0.7).lineLimit(1) }
                }
                .foregroundStyle(.white).padding(20)
            }
    }

    private func reconstruction(_ model: SiteModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Heading("As it was").padding(.horizontal, 20)
            OrbitView(model: model, orbit: orbit).frame(height: 360)
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    Button("Stand it up here") { showAR = true }.buttonStyle(SolidButton())
                    Button("Look closer") { show3D = true }.buttonStyle(QuietButton())
                }
                Text(model.evidence).font(.footnote).foregroundStyle(Paper.quiet)
            }
            .padding(.horizontal, 20)
        }
    }
}

struct PlaceBar: View {
    let place: Place
    var been = "I've been here"
    @EnvironmentObject private var journey: Journey
    @State private var writing = false

    var body: some View {
        let date = journey.visited[place.id]
        HStack(spacing: 10) {
            Button { withAnimation(.snappy) { journey.setVisited(place, date == nil) } } label: {
                Label(date.map { $0.formatted(.dateTime.day().month().year()) } ?? been, systemImage: date == nil ? "circle" : "checkmark.circle.fill")
                    .font(.headline).lineLimit(1).minimumScaleFactor(0.75).foregroundStyle(date == nil ? .black : .white)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(date == nil ? .white : .black, in: Capsule())
                    .overlay(Capsule().stroke(.black, lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            RoundButton(symbol: journey.isSaved(place) ? "bookmark.fill" : "bookmark", label: journey.isSaved(place) ? "Saved" : "Save for later") { withAnimation(.snappy) { journey.toggleSaved(place) } }
            RoundButton(symbol: "pencil.and.scribble", label: "Draw or write") { writing = true }
            RoundButton(symbol: "arrow.triangle.turn.up.right.diamond", label: "Directions") { directions() }
        }
        .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 4)
        .background(.white)
        .overlay(alignment: .top) { Rectangle().fill(Paper.line).frame(height: 1) }
        .sensoryFeedback(.success, trigger: date)
        .sheet(isPresented: $writing) { EntryEditor(placeID: place.id) }
    }

    private func directions() {
        let item = MKMapItem(placemark: MKPlacemark(coordinate: place.coordinate))
        item.name = place.name
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
}

struct FromAbove: View {
    let place: Place
    var body: some View {
        Map(initialPosition: .camera(MapCamera(centerCoordinate: place.coordinate, distance: 1500, heading: 0, pitch: 45)), interactionModes: [])
            .mapStyle(.imagery(elevation: .realistic)).mapControlVisibility(.hidden).allowsHitTesting(false)
    }
}
