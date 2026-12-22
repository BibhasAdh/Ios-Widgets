import SwiftUI
import WidgetKit

// MARK: - Moon

/// The lit part of the moon for a phase fraction (0 new, 0.5 full).
struct MoonShape: Shape {
    var fraction: Double

    func path(in rect: CGRect) -> Path {
        let r = min(rect.width, rect.height) / 2
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let waxing = fraction < 0.5
        let side: CGFloat = waxing ? 1 : -1
        let t = CGFloat(cos(2 * .pi * fraction)) // 1 = new, -1 = full
        let steps = 60
        var path = Path()
        // Bright limb, top to bottom.
        for i in 0...steps {
            let phi = -CGFloat.pi / 2 + CGFloat.pi * CGFloat(i) / CGFloat(steps)
            let p = CGPoint(x: c.x + side * r * cos(phi), y: c.y + r * sin(phi))
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        // Terminator, bottom back to top.
        for i in 0...steps {
            let phi = CGFloat.pi / 2 - CGFloat.pi * CGFloat(i) / CGFloat(steps)
            path.addLine(to: CGPoint(x: c.x + side * t * r * cos(phi), y: c.y + r * sin(phi)))
        }
        path.closeSubpath()
        return path
    }
}

struct MoonDisc: View {
    let phase: MoonPhase
    let theme: Theme

    var body: some View {
        ZStack {
            Circle().fill(theme.fg.opacity(0.12))
            MoonShape(fraction: phase.fraction)
                .fill(theme.fg)
                .shadow(color: theme.fg.opacity(0.5), radius: 8)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct MoonView: View {
    let date: Date
    let theme: Theme
    let family: WidgetFamily

    private var phase: MoonPhase { MoonPhase(date: date) }

    var body: some View {
        switch family {
        case .accessoryCircular:
            MoonDisc(phase: phase, theme: theme)
                .padding(6)
                .accessoryBackground()
        case .systemMedium:
            HStack(spacing: 18) {
                MoonDisc(phase: phase, theme: theme)
                VStack(alignment: .leading, spacing: 4) {
                    Text(phase.name)
                        .font(theme.font(20))
                        .foregroundStyle(theme.fg)
                    Text("\(Fmt.percent(phase.illumination)) illuminated")
                        .font(theme.font(13, .medium))
                        .foregroundStyle(theme.fg2)
                    Spacer(minLength: 0)
                    Label {
                        Text("Full moon \(Fmt.template(MoonPhase.next(0.5, after: date), "MMMd"))")
                    } icon: {
                        Image(systemName: "circle.fill")
                    }
                    .font(theme.font(12, .medium))
                    .foregroundStyle(theme.accentColor)
                    Label {
                        Text("New moon \(Fmt.template(MoonPhase.next(0, after: date), "MMMd"))")
                    } icon: {
                        Image(systemName: "circle")
                    }
                    .font(theme.font(12, .medium))
                    .foregroundStyle(theme.fg2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .themedBackground(theme)
        case .systemLarge:
            VStack(spacing: 14) {
                Text(phase.name.uppercased())
                    .font(theme.font(15, .bold))
                    .tracking(2)
                    .foregroundStyle(theme.accentColor)
                MoonDisc(phase: phase, theme: theme)
                    .padding(.horizontal, 40)
                Text("\(Fmt.percent(phase.illumination)) illuminated")
                    .font(theme.font(14, .medium))
                    .foregroundStyle(theme.fg2)
                HStack(spacing: 0) {
                    ForEach(1...7, id: \.self) { offset in
                        let day = date.addingTimeInterval(Double(offset) * 86_400)
                        VStack(spacing: 4) {
                            MoonDisc(phase: MoonPhase(date: day), theme: theme)
                                .frame(width: 24, height: 24)
                            Text(Fmt.string(day, "EEEEE"))
                                .font(theme.font(11, .semibold))
                                .foregroundStyle(theme.fg2)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .themedBackground(theme)
        default:
            VStack(spacing: 8) {
                MoonDisc(phase: phase, theme: theme)
                Text(phase.name)
                    .font(theme.font(13, .semibold))
                    .foregroundStyle(theme.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .themedBackground(theme)
        }
    }
}

// MARK: - Aesthetic

/// Pure decoration: soft shapes in the theme's colors with an optional caption.
struct AestheticView: View {
    let style: AestheticStyle
    let caption: String
    let theme: Theme
    let family: WidgetFamily

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            decoration
            if !caption.isEmpty {
                Text(caption)
                    .font(theme.font(family == .systemSmall ? 20 : 28))
                    .foregroundStyle(theme.fg)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                    .padding(16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .widgetBackground(padded: false) { ThemeBackgroundView(theme: theme) }
    }

    private var palette: [Color] {
        theme.colors.map(\.color) + [theme.accentColor, theme.fg]
    }

    @ViewBuilder
    private var decoration: some View {
        switch style {
        case .plain:
            Color.clear
        case .blobs:
            Canvas { ctx, size in
                var rng = SeededRandom(seed: 7)
                ctx.addFilter(.blur(radius: min(size.width, size.height) * 0.12))
                let colors = palette
                for i in 0..<6 {
                    let d = min(size.width, size.height) * (0.45 + rng.next() * 0.5)
                    let x = rng.next() * size.width - d / 2
                    let y = rng.next() * size.height - d / 2
                    ctx.opacity = 0.55
                    ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: d, height: d)),
                             with: .color(colors[i % colors.count]))
                }
            }
        case .rings:
            Canvas { ctx, size in
                let center = CGPoint(x: size.width, y: size.height)
                let maxR = hypot(size.width, size.height)
                var r: CGFloat = 20
                var i = 0
                while r < maxR {
                    let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                    let color = i % 2 == 0 ? theme.accentColor : theme.fg
                    ctx.stroke(Path(ellipseIn: rect), with: .color(color.opacity(0.35)), lineWidth: 6)
                    r += 22
                    i += 1
                }
            }
        case .waves:
            Canvas { ctx, size in
                let colors = palette
                for layer in 0..<4 {
                    let baseY = size.height * (0.45 + CGFloat(layer) * 0.14)
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: size.height))
                    var x: CGFloat = 0
                    while x <= size.width {
                        let y = baseY + sin(x / size.width * .pi * 2 + CGFloat(layer)) * 10
                        path.addLine(to: CGPoint(x: x, y: y))
                        x += 4
                    }
                    path.addLine(to: CGPoint(x: size.width, y: size.height))
                    path.closeSubpath()
                    ctx.fill(path, with: .color(colors[layer % colors.count].opacity(0.45)))
                }
            }
        }
    }
}
