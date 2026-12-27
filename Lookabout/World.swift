import CoreLocation
import MapKit
import SwiftUI

struct Photo: Codable, Hashable, Identifiable {
    var url: URL
    var credit: String
    var licence: String
    var page: URL
    var id: URL { url }
}

/// Positions, introductions and photos from Wikipedia and Wikimedia Commons, with credit.
/// To find what is near you it asks about a square of the map about 11 km across, never about the exact spot you are standing on.
final class World: ObservableObject {
    struct Entry: Codable { var latitude: Double; var longitude: Double; var intro: String; var page: URL?; var photo: Photo? }

    @Published private(set) var entries: [String: Entry] = [:]
    @Published private(set) var galleries: [String: [Photo]] = [:]
    @Published private(set) var loading = false
    private let file = URL.documentsDirectory.appending(path: "world.json")
    private struct Saved: Codable { var entries: [String: Entry]; var galleries: [String: [Photo]]; var articles: [String: [Page]]?; var squares: [String: [Near]]? }
    /// What was found in each square of the map
    private var squares: [String: [Near]] = [:]
    private var asking: Set<String> = []
    @Published private(set) var searching = false
    /// How many places have been found so far
    @Published private(set) var known = 0
    @Published private(set) var articles: [String: [Page]] = [:]

    init() {
        if let data = try? Data(contentsOf: file), let saved = try? JSONDecoder().decode(Saved.self, from: data) {
            entries = saved.entries
            galleries = saved.galleries
            articles = saved.articles ?? [:]
            squares = saved.squares ?? [:]
        }
        publishCastles()
        publishNearby()
    }

    @MainActor func load() async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        let missing = (Region.local.compactMap(\.wiki).filter { $0 != "Ardvreck Castle" } + Finds.all.filter { !$0.searched }.map(\.look) + Castles.all.map(\.wiki) + Wider.all.map(\.wiki)).filter { entries[$0] == nil }
        for start in stride(from: 0, to: missing.count, by: 20) {
            let batch = Array(missing[start..<min(start + 20, missing.count)])
            if let found = try? await Wiki.entries(for: batch) {
                entries.merge(found) { _, new in new }
                publishCastles()
                save()
            }
        }
        #if DEBUG
        let rough = entries.filter { (($0.value.latitude * 1000).rounded() / 1000 == $0.value.latitude) && (($0.value.longitude * 1000).rounded() / 1000 == $0.value.longitude) }
        print("ROUGH", rough.map { "\($0.key) \($0.value.latitude),\($0.value.longitude)" }.sorted().joined(separator: "; "))
        #endif
        for find in Finds.all where find.searched { await loadFind(find) }
        // Keep the places we know best ready for no signal
        for place in Region.local {
            await loadGallery(place)
            for photo in photos(for: place).prefix(3) { _ = await PhotoStore.data(for: photo.url) }
        }
    }

    /// What Wikipedia knows about round here. Your square first, then the ones it touches on your side.
    @MainActor func loadNearby(_ c: CLLocationCoordinate2D, wide: Bool = true) async {
        guard Region.inScotland(c) else { return }
        let y = (c.latitude * 10).rounded(), x = (c.longitude * 5).rounded()
        let up = c.latitude * 10 > y ? 1.0 : -1, across = c.longitude * 5 > x ? 1.0 : -1
        let steps: [(Double, Double)] = wide ? [(0, 0), (up, 0), (0, across), (up, across)] : [(0, 0)]
        for (dy, dx) in steps {
            await loadSquare(y + dy, x + dx)
            if Task.isCancelled { return }
        }
    }

    @MainActor private func loadSquare(_ y: Double, _ x: Double) async {
        let key = "\(Int(y)),\(Int(x))"
        guard squares[key] == nil, !asking.contains(key) else { return }
        asking.insert(key)
        searching = true
        defer { asking.remove(key); searching = !asking.isEmpty }
        // Its own task, so moving on doesn't throw away half an answer
        let found = await Task { () -> ([Near], [String: Entry])? in
            guard let all = try? await Wiki.near(CLLocationCoordinate2D(latitude: y / 10, longitude: x / 5)) else { return nil }
            let known = Set(Region.known.compactMap(\.wiki))
            let best = Array(all.filter { !known.contains($0.title) }.enumerated().sorted { ($0.element.worth, -$0.offset) > ($1.element.worth, -$1.offset) }.map(\.element).prefix(20))
            if best.isEmpty { return ([], [:]) }
            guard let pages = try? await Wiki.entries(for: best.map(\.title)) else { return nil }
            return (best, pages)
        }.value
        guard let found else { return }
        entries.merge(found.1) { old, _ in old }
        squares[key] = found.0
        publishNearby()
        save()
    }

    private func publishNearby() {
        let known = Region.known.map { MKMapPoint($0.coordinate) }
        var seen: Set<String> = [], list: [Place] = []
        for near in squares.values.flatMap({ $0 }) where seen.insert(near.title).inserted {
            guard let entry = entries[near.title], let place = Place(near: near, entry: entry) else { continue }
            let point = MKMapPoint(place.coordinate)
            if known.contains(where: { $0.distance(to: point) < 130 }) { continue }
            list.append(place)
        }
        Region.nearby = list.sorted { $0.id < $1.id }
        self.known = list.count
    }

    private let finder = BeachFinder()
    @Published private(set) var beaches = 0

    /// Beaches for the part of the map on screen
    @MainActor func loadBeaches(near centre: CLLocationCoordinate2D, metres: Double) async {
        for beach in await finder.near(centre, metres: metres) {
            let here = MKMapPoint(beach.coordinate)
            // Apple can list one beach twice, or one that already has a page
            if Region.places.contains(where: { [.beach, .rock, .wild].contains($0.category) && MKMapPoint($0.coordinate).distance(to: here) < 350 }) { continue }
            Region.beaches.append(beach)
        }
        beaches = Region.beaches.count
    }

    @MainActor func loadGallery(_ place: Place) async {
        guard galleries[place.id] == nil else { return }
        if let found = try? await Wiki.photos(near: place.coordinate, radius: place.photoRadius) {
            galleries[place.id] = found
            save()
        }
    }

    @MainActor func loadArticle(_ place: Place) async {
        guard let wiki = place.wiki, articles[wiki] == nil else { return }
        if let pages = try? await Wiki.article(wiki), !pages.isEmpty { articles[wiki] = pages; save() }
    }

    @MainActor func loadFind(_ find: Find) async {
        guard find.searched, galleries["find-" + find.id]?.isEmpty ?? true else { return }
        for words in find.look.components(separatedBy: " | ") + (find.set == .secret ? [] : [find.name]) {
            if let found = try? await Wiki.photos(searching: words), !found.isEmpty { galleries["find-" + find.id] = found; save(); return }
        }
    }

    func photo(of find: Find) -> Photo? {
        find.searched ? galleries["find-" + find.id]?.first : entries[find.look]?.photo
    }

    func photos(for place: Place) -> [Photo] {
        var list: [Photo] = []
        if let wiki = place.wiki, let lead = entries[wiki]?.photo { list.append(lead) }
        for photo in galleries[place.id] ?? [] where !list.contains(where: { $0.page == photo.page }) { list.append(photo) }
        return list
    }

    private func publishCastles() {
        Region.wider = Wider.all.compactMap { item in entries[item.wiki].flatMap { Place(listed: item, entry: $0) } }
        Region.castles = Castles.all.compactMap { castle in
            guard let entry = entries[castle.wiki] else { return nil }
            return Place(castle: castle, entry: entry)
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(Saved(entries: entries, galleries: galleries, articles: articles, squares: squares)) { try? data.write(to: file, options: .atomic) }
    }
}

enum Wiki {
    private struct Reply: Decodable {
        struct Move: Decodable { let from: String; let to: String }
        struct Point: Decodable { let lat: Double; let lon: Double; let primary: Bool? }
        struct Value: Decodable {
            let value: String
            enum Keys: String, CodingKey { case value }
            init(from decoder: Decoder) throws {
                let box = try decoder.container(keyedBy: Keys.self)
                if let text = try? box.decode(String.self, forKey: .value) { value = text } else { value = "" }
            }
        }
        struct Info: Decodable {
            let thumburl: URL?; let descriptionurl: URL?; let mime: String?; let width: Int?; let height: Int?
            let extmetadata: [String: Value]?
        }
        struct Page: Decodable {
            let title: String; let index: Int?; let description: String?; let coordinates: [Point]?; let extract: String?
            let pageimage: String?; let fullurl: URL?; let imageinfo: [Info]?
        }
        struct Query: Decodable { let normalized: [Move]?; let redirects: [Move]?; let pages: [Page]? }
        let query: Query?
    }

    private static func ask(_ host: String, _ items: [String: String]) async throws -> Reply {
        var parts = URLComponents()
        parts.scheme = "https"
        parts.host = host
        parts.path = "/w/api.php"
        parts.queryItems = (["action": "query", "format": "json", "formatversion": "2"].merging(items) { $1 }).map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = parts.url else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.setValue("Lookabout/0.8 (https://hellayella.studio)", forHTTPHeaderField: "User-Agent")
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(Reply.self, from: data)
    }

    static func entries(for titles: [String]) async throws -> [String: World.Entry] {
        let reply = try await ask("en.wikipedia.org", [
            "prop": "coordinates|pageimages|extracts|info", "redirects": "1", "exintro": "1", "explaintext": "1", "exlimit": "20",
            "colimit": "100", "coprimary": "all", "pilimit": "50", "piprop": "name", "inprop": "url", "titles": titles.joined(separator: "|")])
        let pages = Dictionary((reply.query?.pages ?? []).map { ($0.title, $0) }) { first, _ in first }
        func resolve(_ title: String) -> String {
            var name = reply.query?.normalized?.first { $0.from == title }?.to ?? title
            name = reply.query?.redirects?.first { $0.from == name }?.to ?? name
            return name
        }
        let files = pages.values.compactMap(\.pageimage).map { "File:" + $0 }
        let credits = files.isEmpty ? [:] : ((try? await photos(files: files)) ?? [:])
        var result: [String: World.Entry] = [:]
        for title in titles {
            guard let page = pages[resolve(title)] else { continue }
            #if DEBUG
            print("CASTLE \(title) > \(page.title):", (page.coordinates ?? []).map { "\($0.lat),\($0.lon) \($0.primary ?? false)" }.joined(separator: " | "))
            #endif
            let point = page.coordinates?.first(where: { $0.primary == true }) ?? page.coordinates?.first
            // Castles need a position. Assynt places already have one, and only borrow the photo.
            if point == nil, Castles.all.contains(where: { $0.wiki == title }) || Wider.all.contains(where: { $0.wiki == title }) { continue }
            let photo = page.pageimage.flatMap { credits[$0.replacingOccurrences(of: "_", with: " ")] }
            result[title] = World.Entry(latitude: point?.lat ?? 0, longitude: point?.lon ?? 0, intro: tidy(page.extract ?? ""), page: page.fullurl, photo: photo)
        }
        return result
    }

    /// Pages about places within 10 km of the middle of a square
    static func near(_ c: CLLocationCoordinate2D) async throws -> [Near] {
        let reply = try await ask("en.wikipedia.org", [
            "prop": "description", "generator": "geosearch", "ggscoord": "\(c.latitude)|\(c.longitude)", "ggsradius": "10000", "ggslimit": "200", "ggsnamespace": "0"])
        return (reply.query?.pages ?? []).sorted { ($0.index ?? 0) < ($1.index ?? 0) }.compactMap { Near(title: $0.title, line: $0.description ?? "") }
    }

    private static let details = ["prop": "imageinfo", "iiprop": "url|extmetadata|mime|size", "iiurlwidth": "1280", "iiextmetadatafilter": "Artist|LicenseShortName"]

    private static func photos(files: [String]) async throws -> [String: Photo] {
        let reply = try await ask("commons.wikimedia.org", details.merging(["titles": files.joined(separator: "|")]) { $1 })
        var result: [String: Photo] = [:]
        for page in reply.query?.pages ?? [] { if let photo = photo(page) { result[String(page.title.dropFirst(5))] = photo } }
        return result
    }

    static func photos(near c: CLLocationCoordinate2D, radius: Int) async throws -> [Photo] {
        let reply = try await ask("commons.wikimedia.org", details.merging([
            "generator": "geosearch", "ggscoord": "\(c.latitude)|\(c.longitude)", "ggsradius": "\(radius)", "ggslimit": "24", "ggsnamespace": "6"]) { $1 })
        let pages = (reply.query?.pages ?? []).sorted { ($0.index ?? 0) < ($1.index ?? 0) }
        return Array(pages.filter { page in
            guard let info = page.imageinfo?.first, info.mime == "image/jpeg", let w = info.width, let h = info.height else { return false }
            return w >= 640 && Double(w) / Double(max(h, 1)) > 1.1 && Double(w) / Double(max(h, 1)) < 2.4
        }.compactMap(photo).prefix(8))
    }

    static func photos(searching words: String) async throws -> [Photo] {
        let reply = try await ask("commons.wikimedia.org", details.merging([
            "generator": "search", "gsrsearch": words, "gsrlimit": "10", "gsrnamespace": "6"]) { $1 })
        return (reply.query?.pages ?? []).sorted { ($0.index ?? 0) < ($1.index ?? 0) }.filter { $0.imageinfo?.first?.mime == "image/jpeg" }.compactMap(photo)
    }

    /// The article's own sections, the first paragraphs of each
    static func article(_ title: String) async throws -> [Page] {
        let reply = try await ask("en.wikipedia.org", ["prop": "extracts", "redirects": "1", "explaintext": "1", "exsectionformat": "wiki", "titles": title])
        guard let text = reply.query?.pages?.first?.extract else { return [] }
        let skip = ["see also", "references", "notes", "external links", "further reading", "bibliography", "sources", "footnotes", "gallery", "citations"]
        var pages: [Page] = []
        var heading = ""
        var lines: [String] = []
        func close() {
            let body = lines.filter { $0.count > 60 }.prefix(2).joined(separator: "\n\n")
            if !heading.isEmpty, !skip.contains(heading.lowercased()), !body.isEmpty { pages.append(Page(id: pages.count + 1, kind: .known, title: heading, text: body)) }
            lines = []
        }
        for line in text.components(separatedBy: "\n") {
            if line.hasPrefix("=="), line.hasSuffix("==") { close(); heading = line.trimmingCharacters(in: CharacterSet(charactersIn: "= ")) } else { lines.append(line) }
        }
        close()
        return Array(pages.prefix(6))
    }

    private static func photo(_ page: Reply.Page) -> Photo? {
        guard let info = page.imageinfo?.first, let url = info.thumburl, let link = info.descriptionurl,
              let licence = info.extmetadata?["LicenseShortName"]?.value, !licence.isEmpty else { return nil }
        let artist = plain(info.extmetadata?["Artist"]?.value ?? "")
        return Photo(url: url, credit: artist.isEmpty ? "Unknown photographer" : artist, licence: licence, page: link)
    }

    private static func plain(_ html: String) -> String {
        html.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&").replacingOccurrences(of: "&#039;", with: "'")
            .replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// First paragraph, without the empty brackets left where pronunciations were.
    private static func tidy(_ text: String) -> String {
        let first = text.components(separatedBy: "\n").first { $0.count > 40 } ?? text
        return first.replacingOccurrences(of: "\\s*\\([\\s;,]*\\)", with: "", options: .regularExpression).replacingOccurrences(of: "  ", with: " ")
    }
}

enum PhotoStore {
    private static let folder: URL = {
        let url = URL.cachesDirectory.appending(path: "photos")
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    static func data(for url: URL) async -> Data? {
        let name = String(url.absoluteString.unicodeScalars.reduce(UInt64(5381)) { ($0 &* 33) ^ UInt64($1.value) }, radix: 36)
        let file = folder.appending(path: name)
        if let data = try? Data(contentsOf: file) { return data }
        var request = URLRequest(url: url)
        request.setValue("Lookabout/0.8 (https://hellayella.studio)", forHTTPHeaderField: "User-Agent")
        guard let (data, reply) = try? await URLSession.shared.data(for: request), (reply as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        try? data.write(to: file)
        return data
    }
}

struct PlacePhoto: View {
    let url: URL?
    @State private var image: UIImage?

    var body: some View {
        Paper.mist
            .overlay {
                if let image { Image(uiImage: image).resizable().scaledToFill().transition(.opacity) }
            }
            .clipped()
            .task(id: url) {
                image = nil
                guard let url, let data = await PhotoStore.data(for: url), let loaded = UIImage(data: data) else { return }
                withAnimation(.easeOut(duration: 0.25)) { image = loaded }
            }
    }
}
