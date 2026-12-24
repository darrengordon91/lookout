import SwiftUI

struct StoryScreen: View {
    let place: Place
    let photo: URL?
    @Environment(\.dismiss) private var dismiss
    @State private var page = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(place.name).font(.headline)
                Spacer()
                Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).frame(width: 44, height: 44) }.accessibilityLabel("Close")
            }
            .padding(.horizontal, 20)
            PlacePhoto(url: photo).frame(height: 190).accessibilityHidden(true)
            TabView(selection: $page) {
                ForEach(Array(place.story.enumerated()), id: \.offset) { index, item in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Label(item.kind.rawValue, systemImage: symbol(item.kind)).font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                            Text(item.title).font(.system(.largeTitle, design: .serif, weight: .semibold))
                            Text(item.text).font(.system(.title2, design: .serif)).lineSpacing(7)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(24)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            HStack {
                Text("\(page + 1) of \(place.story.count)").font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                Spacer()
                Button {
                    if page + 1 < place.story.count { withAnimation { page += 1 } } else { dismiss() }
                } label: {
                    Text(page + 1 < place.story.count ? "What happened next?" : "Go and look").font(.headline).frame(minHeight: 36).padding(.horizontal, 8)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(20)
        }
    }

    private func symbol(_ kind: Page.Kind) -> String {
        switch kind {
        case .known: "checkmark.seal"
        case .legend: "moon.stars"
        case .argued: "questionmark.bubble"
        }
    }
}
