import SwiftUI
import WidgetKit

// MARK: - In-app preview flag

private struct InAppPreviewKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// True when a widget view is drawn inside the app (gallery / editor) rather than on the Home Screen.
    var isInAppPreview: Bool {
        get { self[InAppPreviewKey.self] }
        set { self[InAppPreviewKey.self] = newValue }
    }
}

// MARK: - Widget background

/// On the Home Screen this uses `containerBackground`; inside the app it draws the
/// same background itself, so previews look exactly like the real widget.
struct WidgetBackgroundModifier<Background: View>: ViewModifier {
    @Environment(\.isInAppPreview) private var inApp
    let padded: Bool
    let background: Background

    @ViewBuilder
    func body(content: Content) -> some View {
        if inApp {
            content
                .padding(padded ? 16 : 0)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background { background }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        } else {
            content.containerBackground(for: .widget) { background }
        }
    }
}

extension View {
    func widgetBackground<B: View>(padded: Bool = true, @ViewBuilder _ background: () -> B) -> some View {
        modifier(WidgetBackgroundModifier(padded: padded, background: background()))
    }

    func themedBackground(_ theme: Theme, padded: Bool = true) -> some View {
        widgetBackground(padded: padded) { ThemeBackgroundView(theme: theme) }
    }

    /// Lock Screen widgets: the system draws the background.
    func accessoryBackground() -> some View {
        widgetBackground { Color.clear }
    }
}

// MARK: - Theme background

struct ThemeBackgroundView: View {
    let theme: Theme

    var body: some View {
        ZStack {
            base
            if theme.pattern != .none && theme.background != .image {
                PatternView(pattern: theme.pattern, color: theme.fg)
                    .opacity(theme.patternOpacity)
            }
        }
    }

    @ViewBuilder
    private var base: some View {
        let colors = theme.gradientColors
        switch theme.background {
        case .solid:
            colors[0]
        case .linear:
            LinearGradient(colors: colors, startPoint: theme.gradientPoints.start, endPoint: theme.gradientPoints.end)
        case .radial:
            GeometryReader { geo in
                RadialGradient(colors: colors, center: .center, startRadius: 0,
                               endRadius: max(geo.size.width, geo.size.height) * 0.75)
            }
        case .angular:
            AngularGradient(colors: colors + [colors[0]], center: .center, angle: .degrees(theme.angle))
        case .image:
            if let file = theme.imageFile, let image = PhotoStore.shared.image(named: file) {
                Color.black
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
                    .overlay { Color.black.opacity(theme.imageDim) }
                    .clipped()
            } else {
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }
    }
}

// MARK: - Patterns

struct PatternView: View {
    let pattern: ThemePattern
    let color: Color

    var body: some View {
        Canvas { ctx, size in
            switch pattern {
            case .none:
                break
            case .dots:
                let step: CGFloat = 14
                var y = step / 2
                while y < size.height {
                    var x = step / 2
                    while x < size.width {
                        ctx.fill(Path(ellipseIn: CGRect(x: x - 1.5, y: y - 1.5, width: 3, height: 3)), with: .color(color))
                        x += step
                    }
                    y += step
                }
            case .grid:
                let step: CGFloat = 18
                var path = Path()
                var x: CGFloat = 0
                while x <= size.width {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    x += step
                }
                var y: CGFloat = 0
                while y <= size.height {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                    y += step
                }
                ctx.stroke(path, with: .color(color), lineWidth: 0.6)
            case .stripes:
                let step: CGFloat = 16
                var path = Path()
                var x: CGFloat = -size.height
                while x < size.width {
                    path.move(to: CGPoint(x: x, y: size.height))
                    path.addLine(to: CGPoint(x: x + size.height, y: 0))
                    x += step
                }
                ctx.stroke(path, with: .color(color), lineWidth: 5)
            case .waves:
                let step: CGFloat = 20
                var y: CGFloat = step / 2
                while y < size.height + step {
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: y))
                    var x: CGFloat = 0
                    while x <= size.width {
                        path.addLine(to: CGPoint(x: x, y: y + sin(x / 18) * 4))
                        x += 3
                    }
                    ctx.stroke(path, with: .color(color), lineWidth: 1.2)
                    y += step
                }
            case .stars:
                var rng = SeededRandom(seed: 42)
                let count = Int(size.width * size.height / 900)
                for _ in 0..<max(count, 1) {
                    let x = rng.next() * size.width
                    let y = rng.next() * size.height
                    let r = 0.5 + rng.next() * 1.4
                    ctx.opacity = 0.4 + rng.next() * 0.6
                    ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(color))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// Deterministic random numbers so patterns don't jump between widget refreshes.
struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) { state = seed &* 6364136223846793005 &+ 1442695040888963407 }

    mutating func next() -> CGFloat {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat((state >> 33) % 10_000) / 10_000
    }
}
