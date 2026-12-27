import CoreLocation
import SwiftUI

/// The best stories round here, to read by yourself or show somebody else.
enum Hooks {
    /// One line each, in the order they are worth telling
    static let all = assynt + road + tweed
    static let road: [(String, String)] = [
        ("riverness", "The oldest story about the monster isn't about the loch."),
        ("clava", "For a few days each winter, the sunset points straight at these stones."),
        ("clootie", "Thousands of rags on the trees. Don't touch a single one."),
        ("carrbridge", "They built it to carry the dead across a river."),
        ("leap", "Soldiers behind him, a river in front. He jumped."),
        ("ruthven", "Twelve men, two hundred at the gate, and one sergeant who said no."),
        ("bruar", "The river wrote a letter, and the duke planted fifteen million trees."),
        ("ullapool", "One summer a ship left this loch and didn't bring anyone back."),
        ("forthbridge", "Rowing boats waited underneath, in case anybody fell."),
        ("corrieshalloch", "The ground opens, sixty metres down."),
        ("birnamoak", "The wood that went to war."),
        ("fishladder", "Somebody had to build the salmon some stairs."),
        ("rogie", "The way home is up a waterfall.")
    ]
    static let assynt: [(String, String)] = [
        ("calda", "The castle was too grim for her, so he built a mansion. It lasted eleven years."),
        ("kylesku", "In 1943 there was a secret in this loch, and it was sixteen metres long."),
        ("ardvreck", "A man on the run asked for shelter here. Was he betrayed?"),
        ("bonecaves", "Reindeer, bears and maybe one polar bear."),
        ("broch", "One day 2,000 years ago, everyone ran out and left dinner behind."),
        ("crofters", "The land was for sale, with their homes on it. So they bought it."),
        ("bothy", "More than 800 people followed one man from here to New Zealand."),
        ("knockan", "The old rock is on top of the young rock. How did it get there?"),
        ("Suilven", "The ice was so deep that it covered the whole mountain."),
        ("lochinver", "The railway that never came.")
    ]
    static let tweed: [(String, String)] = [
        ("merlin", "He said he would die three ways at once. He was right."),
        ("polishmap", "A soldier's thank you, made of concrete and 50 metres long."),
        ("rhymer", "He was gone for three days. When he got home, it had been seven years."),
        ("beargates", "These gates were shut more than 200 years ago. They are waiting for a king."),
        ("altarstone", "A wizard knelt on it. A witch jumped over it."),
        ("crosskirk", "They dug up a cross, and a pot with bones in it."),
        ("melrose", "A king's heart, and a pig with bagpipes."),
        ("manorkirk", "The door was three and a half feet high, because he was too."),
        ("siccar", "One look at these rocks made the world millions of years older."),
        ("cheesewell", "Leave some cheese, or the fairies might not let you past.")
    ]
}

struct StoriesRow: View {
    @EnvironmentObject private var world: World
    @EnvironmentObject private var around: Around
    @State private var open: Place?
    @State private var after: Place?

    /// The nearest ten. Without a place to start from, a few from everywhere.
    private var list: [(place: Place, line: String, far: Double?)] {
        let all = Hooks.all.compactMap { id, line in Region.local.first { $0.id == id }.map { (place: $0, line: line, far: around.spot?.metres(to: $0.coordinate)) } }
        guard around.spot != nil else { return ["calda", "riverness", "merlin", "clava", "kylesku", "carrbridge", "rhymer", "bonecaves", "leap", "polishmap"].compactMap { id in all.first { $0.place.id == id } } }
        return Array(all.filter { ($0.far ?? 0) < 70_000 }.sorted { ($0.far ?? 0) < ($1.far ?? 0) }.prefix(10))
    }

    var body: some View {
        let list = list
        if !list.isEmpty {
        VStack(alignment: .leading, spacing: 14) {
            Heading((list.first?.far ?? .infinity) < 25_000 ? "Stories from round here" : around.spot == nil ? "Stories" : "The nearest stories")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(list, id: \.place.id) { item in Button { open = item.place } label: { card(item.place, item.line, item.far) }.buttonStyle(.plain) }
                }
            }
            .scrollClipDisabled()
        }
        .fullScreenCover(item: $open, onDismiss: { if let next = after { after = nil; open = next } }) { place in TellScreen(place: place, pages: place.story) { after = $0 } }
        }
    }

    private func card(_ place: Place, _ line: String, _ far: Double?) -> some View {
        Group { if let photo = world.photos(for: place).first { PlacePhoto(url: photo.url) } else { FromAbove(place: place) } }
            .frame(width: 262, height: 340)
            .overlay { LinearGradient(colors: [.clear, .black.opacity(0.9)], startPoint: UnitPoint(x: 0.5, y: 0.15), endPoint: .bottom) }
            .overlay(alignment: .topTrailing) {
                if place.model != nil { Text("3D").font(.subheadline.weight(.bold)).foregroundStyle(.black).padding(.horizontal, 12).padding(.vertical, 6).background(Paper.gorse, in: Capsule()).padding(14) }
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(line).font(.scaled(23, .bold)).lineLimit(5).minimumScaleFactor(0.8)
                    Text([place.name, far.flatMap { $0 < 1000 ? nil : "\(Int(($0 / 1000).rounded())) km" }].compactMap { $0 }.joined(separator: ", ")).font(.subheadline.weight(.semibold)).opacity(0.85)
                }
                .multilineTextAlignment(.leading).foregroundStyle(.white).padding(18)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous)).contentShape(Rectangle())
            .task { if world.photos(for: place).isEmpty { await world.loadGallery(place) } }
    }
}

/// One slab of rock pushed over the top of another.
struct ThrustView: View {
    @State private var began = Date()
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        TimelineView(.animation) { time in
            let gone = still ? 1 : min(1, max(0, (time.date.timeIntervalSince(began) - 1.2) / 6))
            let t = gone * gone * (3 - 2 * gone)
            Canvas { context, size in
                let w = size.width, base = size.height
                func edge(_ x: Double, _ level: Double, _ wave: Double) -> Double { base * level + sin(x / w * 5 + level * 9) * wave - x / w * base * 0.05 }
                func band(_ top: Double, _ colour: Color) {
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: base))
                    for x in stride(from: 0, through: w, by: 6) { path.addLine(to: CGPoint(x: x, y: edge(x, top, 5))) }
                    path.addLine(to: CGPoint(x: w, y: base)); path.closeSubpath()
                    context.fill(path, with: .color(colour))
                }
                band(0.50, Color(red: 0.72, green: 0.70, blue: 0.62)); band(0.60, Color(red: 0.90, green: 0.86, blue: 0.78)); band(0.70, Color(red: 0.62, green: 0.34, blue: 0.25)); band(0.84, Color(red: 0.42, green: 0.43, blue: 0.45))
                for line in 0..<5 {
                    var stripe = Path()
                    for x in stride(from: 0, through: w, by: 6) {
                        let p = CGPoint(x: x, y: base * (0.87 + Double(line) * 0.028) + sin(x / 17 + Double(line)) * 3)
                        if x == 0 { stripe.move(to: p) } else { stripe.addLine(to: p) }
                    }
                    context.stroke(stripe, with: .color(.white.opacity(0.22)), lineWidth: 1.5)
                }
                let front = w * (1.02 - 0.90 * t)
                var slab = Path()
                slab.move(to: CGPoint(x: front, y: edge(front, 0.50, 5)))
                for x in stride(from: front, through: w + 6, by: 6) { slab.addLine(to: CGPoint(x: x, y: edge(x, 0.50, 5))) }
                for x in stride(from: w + 6, through: front, by: -6) { slab.addLine(to: CGPoint(x: x, y: edge(x, 0.50, 5) - min(1, (x - front) / 70) * base * 0.27)) }
                slab.closeSubpath()
                context.fill(slab, with: .color(Color(red: 0.27, green: 0.28, blue: 0.27)))
                context.clip(to: slab)
                for line in 0..<7 {
                    var fold = Path()
                    for x in stride(from: front, through: w + 6, by: 5) {
                        let p = CGPoint(x: x, y: edge(x, 0.50, 5) - Double(line) * 13 - 6 + sin((x - front) / 15) * 5)
                        if x == front { fold.move(to: p) } else { fold.addLine(to: p) }
                    }
                    context.stroke(fold, with: .color(.white.opacity(0.2)), lineWidth: 1.5)
                }
            }
            .overlay(alignment: .topTrailing) {
                HStack(spacing: 8) { Image(systemName: "arrow.left"); Text("\(Int(70 * t)) km").monospacedDigit() }
                    .font(.scaled(26, .bold)).foregroundStyle(Paper.gorse).padding(.trailing, 24).padding(.top, 6)
            }
            .overlay {
                GeometryReader { box in
                    Text("Older rock").position(x: box.size.width * 0.76, y: box.size.height * 0.31).opacity(t > 0.45 ? 1 : 0)
                    Text("Younger rock").foregroundStyle(.black).position(x: box.size.width * 0.22, y: box.size.height * 0.575)
                }
                .font(.headline).foregroundStyle(.white)
            }
        }
        .accessibilityElement().accessibilityLabel("Older rock sliding over the top of younger rock, for 70 kilometres")
    }
}

/// One dot for every person.
struct DotsView: View {
    let count: Int
    let label: String
    @State private var began = Date()
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        TimelineView(.animation) { time in
            let share = still ? 1 : min(1, max(0, (time.date.timeIntervalSince(began) - 0.6) / 5))
            let lit = Int(Double(count) * share * share * (3 - 2 * share))
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text("\(lit)").font(.scaled(52, .bold)).monospacedDigit().foregroundStyle(Paper.gorse)
                    Text(label).font(.headline).foregroundStyle(.white)
                }
                Canvas { context, size in
                    let across = 40, step = size.width / Double(across)
                    for i in 0..<count {
                        let box = CGRect(x: Double(i % across) * step + step * 0.2, y: Double(i / across) * step + step * 0.2, width: step * 0.6, height: step * 0.6)
                        context.fill(Path(ellipseIn: box), with: .color(i < lit ? Paper.gorse : .white.opacity(0.14)))
                    }
                }
            }
        }
        .accessibilityElement().accessibilityLabel("\(count) \(label)")
    }
}
