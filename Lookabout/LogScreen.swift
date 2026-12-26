import CoreLocation
import MapKit
import SwiftUI

/// One day, put together from what the app already knows. Nothing extra is stored.
struct LogDay: Identifiable {
    let id: Date
    var places: [Place] = []
    var finds: [Find] = []
    var entries: [Entry] = []
    var lines: [[CLLocationCoordinate2D]] = []
    var metres = 0.0

    /// The day out it was, if you got to most of one
    var title: String {
        let went = Set(places.map(\.id))
        if let trip = Outings.all.first(where: { day in
            let stops = day.trip?.stops ?? []
            return stops.filter(went.contains).count * 2 > stops.count
        }) { return trip.title }
        if let first = places.first { return places.count == 1 ? first.name : "\(first.name) and \(places.count - 1) more" }
        if metres > 200 { return "Out for a walk" }
        return finds.count == 1 ? "Found: \(finds[0].name)" : finds.isEmpty ? "A note" : "\(finds.count) things found"
    }

    static func all(_ journey: Journey, _ notebook: Notebook) -> [LogDay] {
        let calendar = Calendar.current
        var days: [Date: LogDay] = [:]
        func edit(_ date: Date, _ change: (inout LogDay) -> Void) {
            let key = calendar.startOfDay(for: date)
            var day = days[key] ?? LogDay(id: key)
            change(&day)
            days[key] = day
        }
        let known = Dictionary(Region.places.map { ($0.id, $0) }) { first, _ in first }
        for (id, date) in journey.visited.sorted(by: { $0.value < $1.value }) { if let place = known[id] { edit(date) { $0.places.append(place) } } }
        for (id, date) in journey.found.sorted(by: { $0.value < $1.value }) { if let find = Finds.find(id) { edit(date) { $0.finds.append(find) } } }
        for entry in notebook.entries.reversed() { edit(entry.date) { $0.entries.append(entry) } }
        var last: Journey.Step?
        for step in journey.steps {
            let point = CLLocationCoordinate2D(latitude: step.latitude, longitude: step.longitude)
            let joins = !step.newTrail && last.map { calendar.isDate($0.date, inSameDayAs: step.date) } == true
            let gap = last.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude).distance(from: CLLocation(latitude: step.latitude, longitude: step.longitude)) } ?? 0
            edit(step.date) { day in
                if joins, !day.lines.isEmpty { day.lines[day.lines.count - 1].append(point); day.metres += gap } else { day.lines.append([point]) }
            }
            last = step
        }
        return days.values.filter { !$0.places.isEmpty || !$0.finds.isEmpty || !$0.entries.isEmpty || $0.metres > 200 }.sorted { $0.id > $1.id }
    }
}

struct LogScreen: View {
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var notebook: Notebook

    var body: some View {
        let days = LogDay.all(journey, notebook)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 44) {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Adventure log").font(.scaled(40, .bold))
                    if days.isEmpty {
                        Text("Every day out goes in here by itself: where you went, what you found and the photos you took.").font(.scaled(20)).lineSpacing(5).foregroundStyle(Paper.quiet)
                        Button("Pick an adventure") { journey.tab = .adventures }.buttonStyle(SolidButton())
                    } else {
                        FigureRow(figures: [Figure(value: "\(days.count)", label: days.count == 1 ? "Day out" : "Days out"), Figure(value: "\(journey.visited.count)", label: "Places"), Figure(value: "\(journey.found.count)", label: "Found"),
                                            Figure(value: String(format: "%.0f km", days.reduce(0) { $0 + $1.metres } / 1000), label: "On foot")])
                    }
                }
                .padding(.horizontal, 20)
                ForEach(days) { DayView(day: $0) }
            }
            .padding(.top, 16).padding(.bottom, 40)
        }
        .background(.white)
    }
}

private struct DayView: View {
    let day: LogDay
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @State private var place: Place?
    @State private var find: Find?

    private var mine: [(find: Find, image: UIImage)] { day.finds.compactMap { find in journey.photo(of: find).map { (find, $0) } } }

    var body: some View {
        let mine = mine
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(day.id.formatted(.dateTime.weekday(.wide).day().month(.wide))).font(.subheadline.weight(.semibold)).foregroundStyle(Paper.quiet)
                Text(day.title).font(.scaled(32, .bold))
                if day.metres > 200 { Text(String(format: "%.1f km on foot", day.metres / 1000)).font(.title3) }
            }
            .padding(.horizontal, 20)
            // Your own photos first. Somebody else's only if you took none.
            if !mine.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(mine, id: \.find.id) { item in
                            Button { find = item.find } label: {
                                Image(uiImage: item.image).resizable().scaledToFill().frame(width: mine.count == 1 ? 340 : 270, height: 320).clipped()
                                    .overlay(alignment: .bottomLeading) { Text(item.find.name).font(.headline).foregroundStyle(.white).shadow(radius: 6).padding(14) }
                                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)).contentShape(Rectangle())
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            if let map = mapped {
                Map(initialPosition: .rect(map), interactionModes: []) {
                    ForEach(Array(day.lines.enumerated()), id: \.offset) { _, line in MapPolyline(coordinates: line).stroke(.black, lineWidth: 3) }
                    ForEach(day.places) { item in Annotation(item.name, coordinate: item.coordinate) { PlacePin(place: item, visited: true, selected: false) } }
                }
                .mapStyle(.standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .excludingAll)).grayscale(1).mapControlVisibility(.hidden)
                .frame(height: 230).allowsHitTesting(false)
            }
            ForEach(day.places) { item in
                Button { place = item } label: {
                    HStack(spacing: 14) {
                        PlacePhoto(url: world.photos(for: item).first?.url).frame(width: 64, height: 64).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name).font(.headline)
                            Text(item.kind).font(.subheadline).foregroundStyle(Paper.quiet)
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .padding(.horizontal, 20)
            }
            if day.finds.count > mine.count {
                let without = day.finds.filter { item in !mine.contains { $0.find.id == item.id } }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) { ForEach(without) { item in Button { find = item } label: { FindTile(find: item).frame(width: 104) } } }.padding(.horizontal, 20)
                }
            }
            ForEach(day.entries) { entry in
                VStack(alignment: .leading, spacing: 10) {
                    if let image = NotebookScreen.picture(entry) { Image(uiImage: image).resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: 260).accessibilityLabel("Drawing") }
                    if !entry.words.isEmpty { Text(entry.words).font(.scaled(20)).lineSpacing(5) }
                }
                .padding(.horizontal, 20)
            }
        }
        .buttonStyle(.plain)
        .fullScreenCover(item: $place) { PlacePages(place: $0) }
        .sheet(item: $find) { FindScreen(find: $0) }
    }

    private var mapped: MKMapRect? {
        let points = day.lines.filter { $0.count > 1 }.flatMap { $0 } + day.places.map(\.coordinate)
        guard !points.isEmpty else { return nil }
        var rect = MKMapRect.null
        for point in points { rect = rect.union(MKMapRect(origin: MKMapPoint(point), size: MKMapSize(width: 1, height: 1))) }
        let room = max(rect.width, rect.height, 1500 * MKMapPointsPerMeterAtLatitude(points[0].latitude)) * 0.3
        return rect.insetBy(dx: -room, dy: -room)
    }
}
