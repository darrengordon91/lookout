import MapKit
import SwiftUI

// The parts that every page is made from.

/// The story down the page, with a photo between chapters.
struct Chapters: View {
    let pages: [Page]
    let photos: [Photo]

    var body: some View {
        VStack(alignment: .leading, spacing: 44) {
            ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                VStack(alignment: .leading, spacing: 12) {
                    if page.kind != .known {
                        Text(page.kind.rawValue).font(.subheadline.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 6).overlay(Capsule().stroke(.black, lineWidth: 1.2))
                    }
                    Heading(page.title)
                    Text(page.text).font(.system(size: 19)).lineSpacing(7).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                if photos.indices.contains(index) { PhotoPlate(photo: photos[index]) }
            }
        }
    }
}

struct PhotoPlate: View {
    let photo: Photo
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PlacePhoto(url: photo.url).frame(height: 280)
            Link("\(photo.credit), \(photo.licence)", destination: photo.page).font(.caption).foregroundStyle(Paper.quiet).lineLimit(1).padding(.horizontal, 20)
        }
    }
}

struct FigureRow: View {
    let figures: [Figure]
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(figures.enumerated()), id: \.offset) { index, figure in
                VStack(alignment: .leading, spacing: 4) {
                    Text(figure.value).font(.system(size: 24, weight: .bold)).lineLimit(1).minimumScaleFactor(0.55)
                    Text(figure.label).font(.footnote).foregroundStyle(Paper.quiet).fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, index == 0 ? 0 : 14)
                .overlay(alignment: .leading) { if index > 0 { Rectangle().fill(Paper.line).frame(width: 1) } }
            }
        }
        .padding(.vertical, 18)
        .overlay(alignment: .top) { Rectangle().fill(.black).frame(height: 1.5) }
        .overlay(alignment: .bottom) { Rectangle().fill(Paper.line).frame(height: 1) }
    }
}

/// Where it is, inside its part of Assynt.
struct SmallMap: View {
    let place: Place

    var body: some View {
        let area = Areas.assynt.first { $0.id == Within.area[place.id] }
        VStack(alignment: .leading, spacing: 14) {
            Heading(area.map { "In " + $0.name } ?? "Where it is").padding(.horizontal, 20)
            Map(initialPosition: .camera(MapCamera(centerCoordinate: place.coordinate, distance: area == nil ? 60_000 : 26_000)), interactionModes: []) {
                if let area {
                    ForEach(Array(area.shapes.enumerated()), id: \.offset) { _, shape in
                        MapPolygon(coordinates: shape).foregroundStyle(.black.opacity(0.05)).stroke(.black, lineWidth: 2)
                    }
                }
                Annotation("", coordinate: place.coordinate) { PlacePin(place: place, visited: false, selected: true) }
            }
            .mapStyle(.standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .excludingAll))
            .grayscale(1)
            .mapControlVisibility(.hidden)
            .frame(height: 260)
            .allowsHitTesting(false)
        }
    }
}

struct FindsRow: View {
    let finds: [Find]
    var title = "To collect here"
    @EnvironmentObject private var journey: Journey
    @State private var open: Find?

    var body: some View {
        if !finds.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Heading(title)
                    Spacer()
                    Text("\(finds.filter { journey.found[$0.id] != nil }.count) of \(finds.count)").font(.headline).foregroundStyle(Paper.quiet).monospacedDigit()
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(finds) { find in Button { open = find } label: { FindTile(find: find).frame(width: 138) }.buttonStyle(.plain) }
                    }
                }
                .scrollClipDisabled()
            }
            .sheet(item: $open) { FindScreen(find: $0) }
        }
    }
}

struct LeadsOn: View {
    let place: Place
    let go: (Place) -> Void
    @EnvironmentObject private var world: World

    var body: some View {
        if let leads = Leads.all[place.id] {
            VStack(alignment: .leading, spacing: 14) {
                Heading("Where next")
                ForEach(leads) { lead in
                    if let next = lead.place {
                        Button { go(next) } label: {
                            PlacePhoto(url: world.photos(for: next).first?.url).frame(height: 210)
                                .overlay { LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom) }
                                .overlay(alignment: .bottomLeading) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(next.name).font(.title2.weight(.bold))
                                        Text(lead.why).font(.subheadline).multilineTextAlignment(.leading)
                                    }
                                    .foregroundStyle(.white).padding(18)
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct SourcesList: View {
    let place: Place
    var body: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(place.sources, id: \.self) { source in
                    if let url = URL(string: source.url) { Link(source.title, destination: url) }
                }
                Text("Photos from Wikimedia Commons. Tap a credit to see the original.")
                if Hills.find(place.id) != nil { Text("Mountain shape: EU-DEM, produced using Copernicus data and information funded by the European Union. Heights stretched slightly to meet the surveyed top.") }
            }
            .font(.subheadline).foregroundStyle(Paper.quiet).padding(.top, 12).frame(maxWidth: .infinity, alignment: .leading)
        } label: { Text("Where this comes from").font(.headline) }
        .tint(.black)
    }
}
