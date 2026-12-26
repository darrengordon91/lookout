import PhotosUI
import SwiftUI

/// Everything you can collect. Black and white until you find it, then in colour.
struct CollectionsScreen: View {
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @State private var notebook = false
    @State private var credits = false

    private let columns = [GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), spacing: 12, alignment: .top)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Collection").font(.scaled(40, .bold))
                        Text("Find something and it turns to colour. Take your own photo and it's yours.").font(.scaled(19)).foregroundStyle(Paper.quiet)
                    }
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(FindSet.allCases) { set in
                            NavigationLink { FindGrid(set: set) } label: {
                                cover(set.rawValue, done: set.finds.filter { journey.found[$0.id] != nil }.count, of: set.finds.count, url: set.finds.lazy.compactMap { world.photo(of: $0)?.url }.first)
                            }
                        }
                        ForEach([Category.castle, .hill, .bird, .flower, .beach, .built, .rock, .wild].filter { item in Region.places.contains { $0.category == item } }) { item in
                            let list = Region.places.filter { $0.category == item }
                            NavigationLink { PlaceGrid(category: item) } label: {
                                cover(item.rawValue, done: list.filter { journey.visited[$0.id] != nil }.count, of: list.count, url: list.lazy.compactMap { world.photos(for: $0).first?.url }.first)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    Button { notebook = true } label: { Label("Notebook", systemImage: "book.closed") }.buttonStyle(QuietButton())
                    Button("Where the maps and facts come from") { credits = true }.font(.subheadline).foregroundStyle(Paper.quiet).frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 24)
            }
            .background(.white)
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $notebook) { NotebookScreen() }
        .sheet(isPresented: $credits) { CreditsScreen() }
    }

    private func cover(_ title: String, done: Int, of total: Int, url: URL?) -> some View {
        PlacePhoto(url: url).overlay { if url == nil { Image(systemName: "beach.umbrella").font(.largeTitle).foregroundStyle(Paper.quiet) } }.frame(height: 190).grayscale(done > 0 ? 0 : 1)
            .overlay { LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .center, endPoint: .bottom) }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.title3.weight(.bold)).multilineTextAlignment(.leading)
                    Text(title == Category.beach.rawValue ? "\(done) so far" : "\(done) of \(total)").font(.subheadline.weight(.semibold)).monospacedDigit().opacity(0.85)
                }
                .foregroundStyle(.white).padding(14)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct FindGrid: View {
    let set: FindSet
    @EnvironmentObject private var journey: Journey
    @State private var open: Find?
    private let columns = [GridItem(.flexible(), spacing: 14, alignment: .top), GridItem(.flexible(), spacing: 14, alignment: .top)]

    var body: some View {
        let done = set.finds.filter { journey.found[$0.id] != nil }.count
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GridHeader(title: set.rawValue, done: done, total: set.finds.count)
                LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                    ForEach(set.finds) { find in Button { open = find } label: { FindTile(find: find) }.buttonStyle(.plain) }
                }
            }
            .padding(20)
        }
        .background(.white)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $open) { FindScreen(find: $0) }
    }
}

struct GridHeader: View {
    let title: String
    let done: Int
    let total: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.scaled(36, .bold))
                Spacer()
                Text("\(done) of \(total)").font(.headline).foregroundStyle(Paper.quiet).monospacedDigit()
            }
            ProgressLine(done: done, total: total)
        }
    }
}

struct FindTile: View {
    let find: Find
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey

    var body: some View {
        let found = journey.found[find.id] != nil
        VStack(alignment: .leading, spacing: 8) {
            Color.clear.aspectRatio(1, contentMode: .fit)
                .overlay { FindPicture(find: find) }
                .grayscale(found ? 0 : 1)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    if found { Image(systemName: "checkmark.circle.fill").font(.title3).foregroundStyle(.black, .white).padding(8) }
                }
            Text(find.name).font(.headline).multilineTextAlignment(.leading).lineLimit(2)
        }
        .accessibilityElement(children: .ignore).accessibilityLabel(found ? "\(find.name), found" : find.name)
    }
}

/// Your photo if you have taken one, otherwise one from Wikimedia Commons.
struct FindPicture: View {
    let find: Find
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey

    var body: some View {
        if let mine = journey.photo(of: find) {
            Color.clear.overlay { Image(uiImage: mine).resizable().scaledToFill() }.clipped()
        } else {
            PlacePhoto(url: world.photo(of: find)?.url)
                .overlay { if world.photo(of: find) == nil { 
                    VStack(spacing: 8) {
                        Image(systemName: "camera").font(.title2)
                        if find.set == .secret { Text("Yours will be the first").font(.caption).multilineTextAlignment(.center).padding(.horizontal, 8) }
                    }
                    .foregroundStyle(Paper.quiet)
                } }
                .task { await world.loadFind(find) }
        }
    }
}

struct FindScreen: View {
    let find: Find
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @Environment(\.dismiss) private var dismiss
    @State private var camera = false
    @State private var picked: PhotosPickerItem?
    @State private var open: Place?

    var body: some View {
        let date = journey.found[find.id]
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    FindPicture(find: find).frame(height: 400).clipped().grayscale(date == nil ? 1 : 0)
                    if journey.photo(of: find) == nil, let photo = world.photo(of: find) {
                        Link("\(photo.credit), \(photo.licence)", destination: photo.page).font(.caption).foregroundStyle(Paper.quiet).lineLimit(1).padding(.horizontal, 20)
                    }
                }
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(find.name).font(.scaled(38, .bold))
                        Text(find.note).font(.title3).foregroundStyle(Paper.quiet)
                    }
                    Text(find.text).font(.scaled(21)).lineSpacing(6)
                    VStack(spacing: 10) {
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            Button { camera = true } label: { Label(date == nil ? "Photograph it" : "Take a better photo", systemImage: "camera") }.buttonStyle(SolidButton())
                        } else {
                            PhotosPicker(selection: $picked, matching: .images) { Label("Add my photo", systemImage: "photo") }.buttonStyle(SolidButton())
                        }
                        Button { withAnimation(.easeInOut(duration: 0.6)) { journey.setFound(find, date == nil) } } label: {
                            Text(date.map { "Found on " + $0.formatted(.dateTime.day().month().year()) } ?? "I found one")
                        }
                        .buttonStyle(QuietButton())
                    }
                    if let page = world.entries[find.look]?.page { Link("More about it on Wikipedia", destination: page).font(.headline).underline() }
                    if !find.places.isEmpty { VStack(alignment: .leading, spacing: 12) {
                        Heading("Where to look")
                        ForEach(find.places.compactMap { id in Region.places.first { $0.id == id } }) { place in
                            Button { open = place } label: {
                                HStack(spacing: 14) {
                                    PlacePhoto(url: world.photos(for: place).first?.url).frame(width: 72, height: 60).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    Text(place.name).font(.headline)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(Paper.quiet)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    } }
                }
                .padding(.horizontal, 20).padding(.bottom, 30)
            }
        }
        .background(.white)
        .overlay(alignment: .topTrailing) { RoundButton(symbol: "xmark", label: "Close") { dismiss() }.padding(16) }
        .sensoryFeedback(.success, trigger: date)
        .fullScreenCover(isPresented: $camera) { Camera { journey.keep($0, for: find) }.ignoresSafeArea() }
        .fullScreenCover(item: $open) { PlacePages(place: $0) }
        .onChange(of: picked) { _, item in
            Task { if let data = try? await item?.loadTransferable(type: Data.self), let image = UIImage(data: data) { journey.keep(image, for: find) } }
        }
    }
}

struct Camera: UIViewControllerRepresentable {
    let taken: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: Camera
        init(_ parent: Camera) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.taken(image) }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

struct PlaceGrid: View {
    let category: Category
    @EnvironmentObject private var world: World
    @EnvironmentObject private var journey: Journey
    @EnvironmentObject private var location: LocationModel
    @State private var open: Place?
    private let columns = [GridItem(.flexible(), spacing: 14, alignment: .top), GridItem(.flexible(), spacing: 14, alignment: .top)]

    private var places: [Place] {
        let list = Region.places.filter { $0.category == category }
        guard let here = location.location else { return list.sorted { ($0.number ?? 999) < ($1.number ?? 999) } }
        func far(_ p: Place) -> Double { here.distance(from: CLLocation(latitude: p.latitude, longitude: p.longitude)) }
        return list.sorted { far($0) < far($1) }
    }

    private var missing: [String] {
        guard category == .castle, !world.loading else { return [] }
        return Castles.all.filter { $0.number != 1 && world.entries[$0.wiki] == nil }.map(\.name)
    }

    var body: some View {
        let list = places
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GridHeader(title: category.rawValue, done: list.filter { journey.visited[$0.id] != nil }.count, total: list.count)
                LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                    ForEach(list) { place in
                        let been = journey.visited[place.id] != nil
                        Button { open = place } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Color.clear.aspectRatio(1, contentMode: .fit)
                                    .overlay { PlacePhoto(url: world.photos(for: place).first?.url) }
                                    .grayscale(been ? 0 : 1)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(alignment: .topTrailing) { if been { Image(systemName: "checkmark.circle.fill").font(.title3).foregroundStyle(.black, .white).padding(8) } }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(place.name).font(.headline).multilineTextAlignment(.leading).lineLimit(2)
                                    if let far = location.distanceText(to: place.coordinate) { Text(far).font(.subheadline).foregroundStyle(Paper.quiet) }
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                if !missing.isEmpty { Text(world.entries.isEmpty ? "Connect to the internet once to find the rest." : "Not on the map yet: " + missing.joined(separator: ", ")).font(.subheadline).foregroundStyle(Paper.quiet) }
            }
            .padding(20)
        }
        .background(.white)
        .navigationBarTitleDisplayMode(.inline)
        .task { await world.load() }
        .fullScreenCover(item: $open) { PlacePages(place: $0) }
    }
}

struct CreditsScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Where it all comes from").font(.scaled(32, .bold))
                Text("Stories and facts are written from the sources listed on each page. Legends and arguments are marked.")
                Text("Castle pages use text from Wikipedia, under CC BY-SA 4.0. Photos come from Wikimedia Commons, with a credit under each one.")
                Text("Mountain shapes: Terrain Tiles on AWS. Europe terrain data produced using Copernicus data and information funded by the European Union, EU-DEM layers. United Kingdom terrain data © Environment Agency copyright and/or database right 2015. All rights reserved.")
                Text("Area outlines: contains National Statistics and Ordnance Survey data © Crown copyright and database right. The lines between areas inside Assynt and round Peebles are ours, to make it easier to explore. They are not official.")
                Text("Beaches and town names come from Apple Maps, which is told which part of the map is on screen.")
                Text("Your visits, finds, photos, drawings and location stay on this phone.")
            }
            .font(.scaled(18)).lineSpacing(5).padding(24).frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(.white).presentationDragIndicator(.visible)
    }
}
