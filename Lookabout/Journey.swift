import CoreLocation
import MapKit
import SwiftUI
import UIKit

/// Who is out today. It changes what comes first, not what you can do.
enum Party: String, CaseIterable, Identifiable {
    case kids, two, solo, camera
    var id: String { rawValue }
    var title: String {
        switch self {
        case .two: "The two of us"
        case .solo: "Just me"
        case .camera: "Me and my camera"
        case .kids: "With the kids"
        }
    }
    var line: String {
        switch self {
        case .two: "Big days out. Light a beacon, clear the map."
        case .solo: "Long walks, old stories and nobody to wait for."
        case .camera: "Birds and flowers first. What's out this month."
        case .kids: "Three things to find today, and somewhere to run about."
        }
    }
    var symbol: String {
        switch self {
        case .two: "figure.2"
        case .solo: "figure.hiking"
        case .camera: "camera"
        case .kids: "figure.and.child.holdinghands"
        }
    }
    var order: [String] {
        switch self {
        case .two: ["castles", "mountains", "shore", "past", "woods", "rocks", "birds", "wild", "flowers"]
        case .solo: ["mountains", "past", "rocks", "woods", "birds", "castles", "shore", "wild", "flowers"]
        case .camera: ["birds", "flowers", "woods", "wild", "shore", "rocks", "castles", "past", "mountains"]
        case .kids: ["castles", "shore", "woods", "wild", "rocks", "past", "birds", "flowers", "mountains"]
        }
    }
}

/// Where you have been. Only kept on this phone.
final class Journey: ObservableObject {
    struct Step: Codable { var latitude: Double; var longitude: Double; var newTrail: Bool; var date: Date }
    /// A place that is not in the app itself, kept because you saved it or went there
    struct Kept: Codable { var id: String; var name: String; var latitude: Double; var longitude: Double }
    private struct Saved: Codable {
        var visited: [String: Date]; var steps: [Step]; var found: [String: Date]?
        var walked: [Patch]?; var saved: [String]?; var kept: [Kept]?; var foundAt: [String: [Double]]?
    }

    @Published private(set) var visited: [String: Date] = [:]
    @Published private(set) var steps: [Step] = []
    @Published private(set) var found: [String: Date] = [:]
    /// Where each find was, so your photos can go on the map
    @Published private(set) var foundAt: [String: [Double]] = [:]
    @Published private(set) var saved: [String] = []
    /// Everywhere the mist has gone from
    @Published private(set) var cleared: Set<Patch> = []
    /// How much of each part is clear, nought to one
    @Published private(set) var shares: [String: Double] = [:]
    /// Said for a moment on the map when new ground clears
    @Published var news: String?
    private var walked: Set<Patch> = []
    private var kept: [Kept] = []
    private var pictures: [String: UIImage] = [:]
    private var last: CLLocation?
    private var inside: [String: Set<Patch>] = [:]
    @Published var following: String?
    enum Tab { case adventures, map, log, collection }
    @Published var tab = Tab.adventures
    /// The kind of day you picked
    @Published var adventure: String? { didSet { UserDefaults.standard.set(adventure, forKey: "adventure") } }
    @Published var party: Party { didSet { UserDefaults.standard.set(party.rawValue, forKey: "party") } }
    @Published var welcomed: Bool { didSet { UserDefaults.standard.set(welcomed, forKey: "welcomed") } }
    @Published var misty: Bool { didSet { UserDefaults.standard.set(!misty, forKey: "noMist") } }
    @Published var arrived: Place?
    /// A town, or round about you, that somebody asked to see on the map
    @Published var show: Whereabouts?
    /// A part of the map somebody asked to see
    @Published var look: String?
    private let file = URL.documentsDirectory.appending(path: "journey.json")

    init() {
        let store = UserDefaults.standard
        adventure = store.string(forKey: "adventure").flatMap { Adventures.find($0) == nil ? nil : $0 }
        party = store.string(forKey: "party").flatMap { Party(rawValue: $0) } ?? .kids
        welcomed = store.bool(forKey: "welcomed")
        misty = !store.bool(forKey: "noMist")
        if let data = try? Data(contentsOf: file), let old = try? JSONDecoder().decode(Saved.self, from: data) {
            visited = old.visited
            steps = old.steps
            found = old.found ?? [:]
            foundAt = old.foundAt ?? [:]
            saved = old.saved ?? []
            kept = old.kept ?? []
            // Older versions kept the trail but had no mist
            walked = old.walked.map(Set.init) ?? Set(old.steps.map { Patches.at(MKMapPoint(CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude))) })
        }
        Region.beaches = kept.map { Place(beach: $0.name, latitude: $0.latitude, longitude: $0.longitude, id: $0.id) }
        light()
        measure()
    }

    var target: Place? { Region.places.first { $0.id == following } }

    var trails: [[CLLocationCoordinate2D]] {
        var lines: [[CLLocationCoordinate2D]] = []
        for step in steps {
            let point = CLLocationCoordinate2D(latitude: step.latitude, longitude: step.longitude)
            if step.newTrail || lines.isEmpty { lines.append([point]) } else { lines[lines.count - 1].append(point) }
        }
        return lines.filter { $0.count > 1 }
    }

    // MARK: The mist

    /// Work out what is clear: every patch you have been in, and all the ground round the places you have reached
    func light() {
        var all = walked
        for place in Region.places where visited[place.id] != nil { all.formUnion(Patches.around(place.coordinate, metres: place.sight)) }
        if all != cleared { cleared = all; share() }
    }

    func isClear(_ coordinate: CLLocationCoordinate2D) -> Bool { cleared.contains(Patches.at(MKMapPoint(coordinate))) }

    /// Count the patches in each part of the map, once
    private func measure() {
        Task.detached(priority: .utility) { [weak self] in
            var counted: [String: Set<Patch>] = [:]
            for area in Areas.all { counted[area.id] = Set(Patches.inside(area)) }
            let done = counted
            await MainActor.run { [weak self] in self?.inside = done; self?.share() }
        }
    }

    private func share() {
        shares = inside.mapValues { $0.isEmpty ? 0 : Double($0.intersection(cleared).count) / Double($0.count) }
    }

    func shareText(_ area: String) -> String? {
        guard let share = shares[area] else { return nil }
        if share == 0 { return "Not explored" }
        return share < 0.01 ? "Under 1% clear" : "\(Int((share * 100).rounded(.down)))% clear"
    }

    // MARK: Moving

    func moved(to location: CLLocation) {
        guard location.horizontalAccuracy <= 65 else { return }
        last = location
        let patch = Patches.at(MKMapPoint(location.coordinate))
        if walked.insert(patch).inserted {
            if !cleared.contains(patch) { cleared.insert(patch); share(); tell("New ground") }
            save()
        }
        guard location.horizontalAccuracy <= 40 else { return }
        // Walking pace only, so a drive does not count as a trail
        if location.speed < 3 {
            if let last = steps.last {
                let gap = location.distance(from: CLLocation(latitude: last.latitude, longitude: last.longitude))
                if gap > 12 { append(location, newTrail: gap > 250 || location.timestamp.timeIntervalSince(last.date) > 1800) }
            } else {
                append(location, newTrail: true)
            }
        }
        // Going past in a car is not the same as being there
        guard location.speed < 7 else { return }
        for place in Region.places where visited[place.id] == nil {
            if location.distance(from: CLLocation(latitude: place.latitude, longitude: place.longitude)) < (place.reach ?? (place.category == .castle ? 140 : 90)) {
                visited[place.id] = Date()
                keep(place)
                if place.isNear { tell("You're at \(place.name)") } else { arrived = place }
                if following == place.id { following = nil }
                light()
                save()
            }
        }
    }

    private func tell(_ words: String) {
        news = words
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            if self?.news == words { self?.news = nil }
        }
    }

    func setVisited(_ place: Place, _ been: Bool) {
        visited[place.id] = been ? Date() : nil
        if been { keep(place); tell("\(Int(place.sight / 1000)) km clear round \(place.name)") }
        light()
        save()
    }

    // MARK: Saved for later

    func isSaved(_ place: Place) -> Bool { saved.contains(place.id) }

    func toggleSaved(_ place: Place) {
        if let index = saved.firstIndex(of: place.id) { saved.remove(at: index) } else { saved.insert(place.id, at: 0); keep(place) }
        save()
    }

    private func keep(_ place: Place) {
        guard place.category == .beach, !kept.contains(where: { $0.id == place.id }) else { return }
        kept.append(Kept(id: place.id, name: place.name, latitude: place.latitude, longitude: place.longitude))
        if !Region.beaches.contains(where: { $0.id == place.id }) { Region.beaches.append(place) }
    }

    // MARK: Finds

    func setFound(_ find: Find, _ yes: Bool) {
        found[find.id] = yes ? Date() : nil
        if yes { mark(find) } else {
            pictures[find.id] = nil
            foundAt[find.id] = nil
            try? FileManager.default.removeItem(at: Self.file(find.id))
        }
        save()
    }

    /// Your own photo of something you found
    func keep(_ image: UIImage, for find: Find) {
        let scale = min(1, 1600 / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        try? small.jpegData(compressionQuality: 0.85)?.write(to: Self.file(find.id))
        pictures[find.id] = small
        mark(find)
        if found[find.id] == nil { found[find.id] = Date() } else { objectWillChange.send() }
        save()
    }

    /// Only if the phone knew where it was in the last few minutes
    private func mark(_ find: Find) {
        guard let last, abs(last.timestamp.timeIntervalSinceNow) < 300 else { return }
        foundAt[find.id] = [last.coordinate.latitude, last.coordinate.longitude]
    }

    func photo(of find: Find) -> UIImage? {
        guard found[find.id] != nil else { return nil }
        if let known = pictures[find.id] { return known }
        guard let image = UIImage(contentsOfFile: Self.file(find.id).path) else { return nil }
        pictures[find.id] = image
        return image
    }

    static func file(_ find: String) -> URL { URL.documentsDirectory.appending(path: "found-\(find).jpg") }

    private func append(_ location: CLLocation, newTrail: Bool) {
        steps.append(Step(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, newTrail: newTrail, date: location.timestamp))
        save()
    }

    private func save() {
        let all = Saved(visited: visited, steps: steps, found: found, walked: Array(walked), saved: saved, kept: kept, foundAt: foundAt)
        if let data = try? JSONEncoder().encode(all) { try? data.write(to: file, options: .atomic) }
    }
}
