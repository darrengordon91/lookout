import PencilKit
import SwiftUI

struct Entry: Codable, Identifiable {
    var id = UUID()
    var date = Date()
    var placeID: String
    var words: String
    var drawing: Data
}

/// Kept on this phone only.
final class Notebook: ObservableObject {
    @Published private(set) var entries: [Entry] = []
    private let file = URL.documentsDirectory.appending(path: "notebook.json")

    init() {
        if let data = try? Data(contentsOf: file), let saved = try? JSONDecoder().decode([Entry].self, from: data) { entries = saved }
    }

    func add(_ entry: Entry) { entries.insert(entry, at: 0); save() }
    func delete(_ entry: Entry) { entries.removeAll { $0.id == entry.id }; save() }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) { try? data.write(to: file, options: .atomic) }
    }
}

struct NotebookScreen: View {
    @EnvironmentObject private var notebook: Notebook
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if notebook.entries.isEmpty {
                    ContentUnavailableView("Nothing here yet", systemImage: "book.closed", description: Text("Open a place on the map, then draw or write what you saw."))
                } else {
                    List {
                        ForEach(notebook.entries) { entry in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(Region.places.first { $0.id == entry.placeID }?.name ?? "Somewhere").font(.headline)
                                Text(entry.date.formatted(date: .long, time: .omitted)).font(.subheadline).foregroundStyle(.secondary)
                                if let image = Self.picture(entry) {
                                    Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 260).accessibilityLabel("Drawing")
                                }
                                if !entry.words.isEmpty { Text(entry.words) }
                            }
                            .padding(.vertical, 8)
                            .swipeActions { Button("Delete", role: .destructive) { notebook.delete(entry) } }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Notebook")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
    }

    static func picture(_ entry: Entry) -> UIImage? {
        guard let drawing = try? PKDrawing(data: entry.drawing), !drawing.bounds.isEmpty else { return nil }
        var image: UIImage?
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            image = drawing.image(from: drawing.bounds.insetBy(dx: -12, dy: -12), scale: 2)
        }
        return image
    }
}

struct EntryEditor: View {
    let placeID: String
    @EnvironmentObject private var notebook: Notebook
    @Environment(\.dismiss) private var dismiss
    @State private var canvas = PKCanvasView()
    @State private var words = ""
    @State private var colour = 0
    private let colours: [UIColor] = [.black, .systemBlue, .systemGreen, .systemOrange, .systemRed, .brown]
    private let names = ["Black", "Blue", "Green", "Orange", "Red", "Brown"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                DrawingCanvas(canvas: canvas, colour: colours[colour])
                    .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.quaternary))
                HStack {
                    ForEach(colours.indices, id: \.self) { i in
                        Button { colour = i } label: {
                            Circle().fill(Color(uiColor: colours[i])).frame(width: 30, height: 30)
                                .overlay(Circle().stroke(Color.primary, lineWidth: colour == i ? 3 : 0).padding(-4))
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .accessibilityLabel(names[i])
                    }
                    Button { canvas.undoManager?.undo() } label: { Image(systemName: "arrow.uturn.backward").frame(minWidth: 44, minHeight: 44) }
                        .accessibilityLabel("Undo")
                }
                TextField("Words, if you want them", text: $words, axis: .vertical).lineLimit(1...4).textFieldStyle(.roundedBorder).font(.title3)
            }
            .padding(20)
            .navigationTitle("What did you see?")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Keep") {
                        notebook.add(Entry(placeID: placeID, words: words, drawing: canvas.drawing.dataRepresentation()))
                        dismiss()
                    }
                }
            }
        }
    }
}

struct DrawingCanvas: UIViewRepresentable {
    let canvas: PKCanvasView
    let colour: UIColor

    func makeUIView(context: Context) -> PKCanvasView {
        canvas.drawingPolicy = .anyInput
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.overrideUserInterfaceStyle = .light
        canvas.isScrollEnabled = false
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        uiView.tool = PKInkingTool(.pen, color: colour, width: 7)
    }
}
