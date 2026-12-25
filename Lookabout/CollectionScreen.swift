import CoreLocation
import SwiftUI

/// Everything there is to find, by category.
struct CollectionScreen: View {
    let choose: (Place) -> Void
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel
    @Environment(\.dismiss) private var dismiss
    @State private var category: Category?

    private var missing: [String] { Castles.all.filter { $0.number != 1 && world.entries[$0.wiki] == nil }.map(\.name) }

    private var places: [Place] {
        let list = category == nil ? Region.assynt : Region.places.filter { $0.category == category }
        guard let here = location.location else { return list.sorted { ($0.number ?? 999) < ($1.number ?? 999) } }
        return list.sorted { distance($0, here) < distance($1, here) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Show", selection: $category) {
                        Label("All of Assynt", systemImage: "map").tag(Category?.none)
                        ForEach(Category.allCases) { Label($0.rawValue, systemImage: $0.symbol).tag(Category?.some($0)) }
                    }
                    let found = places.filter { journey.visited[$0.id] != nil }.count
                    VStack(alignment: .leading, spacing: 8) {
                        Text("You've stood at \(found) of \(places.count)").font(.headline)
                        ProgressView(value: Double(found), total: Double(max(places.count, 1)))
                    }
                    .padding(.vertical, 4)
                }
                Section(location.location == nil ? "All" : "Nearest first") {
                    ForEach(places) { place in
                        Button { choose(place); dismiss() } label: { row(place) }.buttonStyle(.plain)
                    }
                    if category == .castle, !missing.isEmpty {
                        if world.loading {
                            Label("Finding more castles", systemImage: "arrow.down.circle").foregroundStyle(.secondary)
                        } else if world.entries.isEmpty {
                            Label("Connect to the internet once to find the rest", systemImage: "wifi.slash").foregroundStyle(.secondary)
                        } else {
                            Text("Not on the map yet: " + missing.joined(separator: ", ")).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Places")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
            .task { await world.load() }
        }
    }

    private func row(_ place: Place) -> some View {
        let been = journey.visited[place.id] != nil
        return HStack(spacing: 14) {
            PlacePhoto(url: world.photos(for: place).first?.url)
                .frame(width: 76, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .saturation(been ? 1 : 0.35)
            VStack(alignment: .leading, spacing: 3) {
                Text(place.name).font(.headline)
                Text([category == .castle ? place.number.map { "No. \($0)" } : nil, location.distanceText(to: place.coordinate) ?? place.kind].compactMap { $0 }.joined(separator: ", "))
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            if been { Image(systemName: "checkmark.circle.fill").foregroundStyle(place.category.colour).accessibilityLabel("Visited") }
        }
        .contentShape(Rectangle())
    }

    private func distance(_ place: Place, _ here: CLLocation) -> CLLocationDistance {
        here.distance(from: CLLocation(latitude: place.latitude, longitude: place.longitude))
    }
}
