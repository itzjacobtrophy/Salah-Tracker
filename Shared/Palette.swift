import SwiftUI

/// Colours for the whole app and the widget. Light mode is cream, dark mode is forest green.
enum Palette {
    static let forest = Color(red: 0.06, green: 0.24, blue: 0.18)
    static let forestDeep = Color(red: 0.03, green: 0.15, blue: 0.11)
    static let cream = Color(red: 0.97, green: 0.95, blue: 0.91)
    static let gold = Color(red: 0.79, green: 0.64, blue: 0.15)

    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? forestDeep : cream
    }

    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? forest : Color.white.opacity(0.8)
    }

    static func ink(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? cream : forest
    }

    static func muted(_ scheme: ColorScheme) -> Color {
        ink(scheme).opacity(0.6)
    }
}

/// A round progress ring with a gold arc.
struct ProgressRing: View {
    let fraction: Double
    var lineWidth: CGFloat = 8

    var body: some View {
        ZStack {
            Circle()
                .stroke(Palette.gold.opacity(0.25), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(fraction, 0), 1)))
                .stroke(Palette.gold, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.4), value: fraction)
        }
    }
}
