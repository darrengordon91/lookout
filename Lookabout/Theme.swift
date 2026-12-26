import SwiftUI

/// Black, white, one grey, and gorse yellow for the way forward and for what you have found.
/// Photos are always in full colour.
enum Paper {
    static let mist = Color(white: 0.955)
    static let line = Color(white: 0.88)
    static let quiet = Color(white: 0.42)
    static let gorse = Color(red: 0.98, green: 0.77, blue: 0.13)
}

extension Font {
    /// Follows the text size set on the phone, up to a point
    static func scaled(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: min(UIFontMetrics.default.scaledValue(for: size), size * (size > 28 ? 1.2 : 1.45)), weight: weight)
    }
}

struct SolidButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(.black, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// The one thing to do next. No more than one on a screen.
struct GoButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).foregroundStyle(.black)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Paper.gorse, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

struct FoundTick: View {
    var body: some View { Image(systemName: "checkmark").font(.system(size: 13, weight: .heavy)).foregroundStyle(.black).frame(width: 28, height: 28).background(Paper.gorse, in: Circle()) }
}

struct QuietButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).foregroundStyle(.black)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(.white, in: Capsule())
            .overlay(Capsule().stroke(.black, lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct RoundButton: View {
    let symbol: String
    let label: String
    var on = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.scaled(18, .semibold))
                .foregroundStyle(on ? .white : .black)
                .frame(width: 48, height: 48)
                .background(on ? .black : .white, in: Circle())
                .shadow(color: .black.opacity(0.14), radius: 8, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct Heading: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View { Text(text).font(.scaled(28, .bold)).accessibilityAddTraits(.isHeader) }
}

struct ProgressLine: View {
    let done: Int
    let total: Int
    var body: some View {
        GeometryReader { box in
            ZStack(alignment: .leading) {
                Capsule().fill(Paper.line)
                Capsule().fill(Paper.gorse).frame(width: box.size.width * CGFloat(done) / CGFloat(max(total, 1)))
            }
        }
        .frame(height: 6)
        .accessibilityElement().accessibilityLabel("\(done) of \(total)")
    }
}

/// A mountain seen from the side. Every outline is drawn to the same scale.
struct Outline: Shape {
    let hill: Hill
    var fills = false

    func path(in rect: CGRect) -> Path {
        let scale = fills ? rect.width / (hill.outlineWidth * 1.4) : rect.width / Hills.widest
        let width = hill.outlineWidth * scale
        let left = rect.midX - width / 2
        let rise = 1.7 * scale
        var path = Path()
        // the slopes run on down to the ground on both sides
        path.move(to: CGPoint(x: left - width * 0.2, y: rect.maxY))
        for (index, height) in hill.outline.enumerated() {
            path.addLine(to: CGPoint(x: left + width * Double(index) / Double(hill.outline.count - 1), y: rect.maxY - Double(height) * rise))
        }
        path.addLine(to: CGPoint(x: left + width * 1.2, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
