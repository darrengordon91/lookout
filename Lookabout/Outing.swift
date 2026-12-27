import MapKit
import SwiftUI

/// The first thing you see, once.
struct WelcomeScreen: View {
    @EnvironmentObject private var journey: Journey

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your map starts in the mist").font(.scaled(42, .bold))
                    Text("Go somewhere and it clears. Reach a castle, a hill or a lighthouse and you can see for miles.").font(.scaled(20)).lineSpacing(5)
                }
                .padding(.top, 40)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Who's going exploring?").font(.headline)
                    ForEach(Party.allCases) { party in
                        Button { journey.party = party; withAnimation { journey.welcomed = true } } label: { PartyRow(party: party, on: party == .kids) }.buttonStyle(.plain)
                    }
                    Text("You can change this whenever you like.").font(.subheadline).foregroundStyle(Paper.quiet).padding(.top, 4)
                }
            }
            .padding(.horizontal, 22).padding(.bottom, 30)
        }
        .background(.white)
    }
}

struct PartyRow: View {
    let party: Party
    let on: Bool

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: party.symbol).font(.title2).frame(width: 52)
            VStack(alignment: .leading, spacing: 3) {
                Text(party.title).font(.title3.weight(.bold))
                Text(party.line).font(.subheadline).opacity(0.75).multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.black)
        .padding(.vertical, 18).padding(.horizontal, 10)
        .background(on ? Paper.gorse : Paper.mist, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .contentShape(Rectangle())
    }
}

/// Look anywhere up before you go, even if it is still in the mist.
struct SearchScreen: View {
    let pick: (Place) -> Void
    let town: (String, CLLocationCoordinate2D) -> Void
    /// Choosing where to go, rather than looking something up
    var going = false
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var world: World
    @EnvironmentObject private var location: LocationModel
    @Environment(\.dismiss) private var dismiss
    @State private var words = ""
    @State private var towns: [MKMapItem] = []
    @FocusState private var typing: Bool

    private var matches: [Place] {
        let asked = words.trimmingCharacters(in: .whitespaces)
        guard asked.count > 1 else { return [] }
        return Region.places.filter { $0.name.localizedStandardContains(asked) || $0.kind.localizedStandardContains(asked) || $0.category.rawValue.localizedStandardContains(asked) }
            .sorted { ($0.name.localizedStandardContains(asked) ? 0 : 1, away($0)) < ($1.name.localizedStandardContains(asked) ? 0 : 1, away($1)) }
    }

    private func away(_ p: Place) -> Double { location.location?.distance(from: CLLocation(latitude: p.latitude, longitude: p.longitude)) ?? 0 }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Paper.quiet)
                    TextField(going ? "Where are you going?" : "Town, castle, beach", text: $words).focused($typing).submitLabel(.search).autocorrectionDisabled()
                    if !words.isEmpty { Button { words = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Paper.quiet) }.accessibilityLabel("Clear") }
                }
                .font(.title3).padding(.horizontal, 16).frame(minHeight: 52).background(Paper.mist, in: Capsule())
                Button("Close") { dismiss() }.font(.headline)
            }
            .padding(16)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    if words.count < 2 {
                        let saved = journey.saved.compactMap { id in Region.places.first { $0.id == id } }
                        if saved.isEmpty {
                            Text(going ? "Type a town or a place, and it finds things worth stopping for on your road." : "Type any town in Scotland to see what's round it. Or find a place and save it for later.").font(.title3).foregroundStyle(Paper.quiet).padding(.vertical, 10)
                        } else {
                            Heading("Saved").padding(.vertical, 8)
                            ForEach(saved) { row($0) }
                        }
                        if location.location != nil {
                            Heading("Near you").padding(.top, 22).padding(.bottom, 8)
                            ForEach(Region.places.filter { journey.visited[$0.id] == nil }.sorted { away($0) < away($1) }.prefix(12)) { row($0) }
                        }
                    } else {
                        ForEach(towns, id: \.self) { item in
                            Button { town(item.name ?? item.placemark.locality ?? "Here", item.placemark.coordinate); dismiss() } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "signpost.right").font(.title3).frame(width: 60, height: 60).background(Paper.gorse, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name ?? "Here").font(.headline)
                                        Text(going ? "Find stops on the way" : "See what's round here").font(.subheadline).foregroundStyle(Paper.quiet)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(.vertical, 6).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        ForEach(matches.prefix(60)) { row($0) }
                        if matches.isEmpty && towns.isEmpty { Text("Nothing by that name yet.").font(.title3).foregroundStyle(Paper.quiet).padding(.vertical, 10) }
                    }
                }
                .padding(.horizontal, 16).padding(.bottom, 30)
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .background(.white)
        .presentationDragIndicator(.visible)
        .task(id: words) { await findTowns() }
    }

    private func row(_ place: Place) -> some View {
        HStack(spacing: 14) {
            Button { pick(place); dismiss() } label: {
                HStack(spacing: 14) {
                    PlacePhoto(url: world.photos(for: place).first?.url).frame(width: 60, height: 60)
                        .overlay { if world.photos(for: place).isEmpty { Image(systemName: place.symbol).foregroundStyle(Paper.quiet) } }
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(place.name).font(.headline).multilineTextAlignment(.leading)
                        Text([place.kind, location.distanceText(to: place.coordinate)].compactMap { $0 }.joined(separator: ", ")).font(.subheadline).foregroundStyle(Paper.quiet).multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { withAnimation(.snappy) { journey.toggleSaved(place) } } label: {
                Image(systemName: journey.isSaved(place) ? "bookmark.fill" : "bookmark").font(.title3).foregroundStyle(.black).frame(width: 48, height: 60).contentShape(Rectangle())
            }
            .buttonStyle(.plain).accessibilityLabel(journey.isSaved(place) ? "Remove \(place.name) from saved" : "Save \(place.name)")
        }
        .padding(.vertical, 6)
    }

    private func findTowns() async {
        towns = []
        guard words.count > 2, (try? await Task.sleep(for: .milliseconds(450))) != nil else { return }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = words + ", Scotland"
        request.region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 57.2, longitude: -4.4), span: MKCoordinateSpan(latitudeDelta: 6, longitudeDelta: 7))
        request.resultTypes = .address
        guard let reply = try? await MKLocalSearch(request: request).start(), !Task.isCancelled else { return }
        towns = Array(reply.mapItems.filter { Region.inScotland($0.placemark.coordinate) }.prefix(3))
    }
}

/// "I found something." What is about now comes first.
struct SpotScreen: View {
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel
    @Environment(\.dismiss) private var dismiss
    @State private var open: Find?
    private let columns = [GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), spacing: 12, alignment: .top)]

    private var sets: [FindSet] {
        switch journey.party {
        case .two, .solo: [.animal, .castle, .bird, .shore, .rock, .plant, .wood]
        case .camera: [.bird, .plant, .animal, .shore, .rock, .castle, .wood]
        case .kids: [.castle, .shore, .animal, .bird, .plant, .rock]
        }
    }

    private var here: [Find] {
        guard let me = location.location, let place = Region.places.first(where: { me.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) < 1500 }) else { return [] }
        return Finds.at(place.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("What have you found?").font(.scaled(36, .bold)).padding(.top, 26)
                if !here.isEmpty { grid("Around here", here) }
                ForEach(sets) { set in grid(set.rawValue, set.finds.sorted { ($0.isAbout ? 0 : 1) < ($1.isAbout ? 0 : 1) }) }
            }
            .padding(.horizontal, 18).padding(.bottom, 30)
        }
        .background(.white)
        .overlay(alignment: .topTrailing) { RoundButton(symbol: "xmark", label: "Close") { dismiss() }.padding(16) }
        .sheet(item: $open) { FindScreen(find: $0) }
    }

    private func grid(_ title: String, _ finds: [Find]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading(title)
            LazyVGrid(columns: columns, alignment: .leading, spacing: 16) {
                ForEach(finds) { find in Button { open = find } label: { FindTile(find: find) }.buttonStyle(.plain) }
            }
        }
    }
}

/// What comes first on the Adventures page, depending on who is out.
struct TodayRow: View {
    @EnvironmentObject private var around: Around
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel
    @EnvironmentObject private var world: World
    @State private var open: Place?

    var body: some View {
        Group {
            switch journey.party {
            case .camera:
                FindsRow(finds: (FindSet.bird.finds + FindSet.plant.finds + FindSet.wood.finds).filter(\.isAbout).sorted { ($0.months == nil ? 1 : 0) < ($1.months == nil ? 1 : 0) }, title: "About in " + Date().formatted(.dateTime.month(.wide)))
            case .kids:
                FindsRow(finds: three, title: "Three to find today")
            case .two, .solo:
                if let beacon { beaconCard(beacon) }
            }
        }
        .fullScreenCover(item: $open) { PlacePages(place: $0) }
    }

    /// Nobody finds a seal in the hills
    private var inland: Bool { !around.coastal }

    /// The same three all day, and different ones tomorrow
    private var three: [Find] {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        return [FindSet.animal, .bird, .wood].map { set in
            let list = set.finds.filter { $0.isAbout && !(inland && Finds.seaside.contains($0.id)) }
            return list[day % list.count]
        }
    }

    /// The nearest place that would clear a lot of map
    private var beacon: Place? {
        let left = Region.places.filter { $0.sight >= 5000 && journey.visited[$0.id] == nil }
        guard let spot = around.spot else { return left.first }
        return left.min { spot.metres(to: $0.coordinate) < spot.metres(to: $1.coordinate) }
    }

    private func beaconCard(_ place: Place) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading("Your next beacon")
            Button { open = place } label: {
                HStack(spacing: 16) {
                    PlacePhoto(url: world.photos(for: place).first?.url).frame(width: 104, height: 104).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(place.name).font(.title3.weight(.bold))
                        if let far = location.distanceText(to: place.coordinate) { Text(far + " away").font(.subheadline).opacity(0.8) }
                        Text("Clears \(Int(place.sight / 1000)) km of map").font(.subheadline.weight(.semibold))
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.headline)
                }
                .foregroundStyle(.white).padding(12).background(.black, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }
}
