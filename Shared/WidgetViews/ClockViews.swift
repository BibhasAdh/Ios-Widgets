import SwiftUI
import WidgetKit

// MARK: - Digital clock

struct DigitalClockView: View {
    let date: Date
    let theme: Theme
    let family: WidgetFamily
    var showDate: Bool = true
    var use24Hour: Bool = SharedSettings.use24Hour

    private var time: (time: String, period: String?) { Fmt.time(date, use24Hour: use24Hour) }

    private var inlineText: String {
        var text = time.time
        if let period = time.period { text += " " + period }
        return text + "  " + Fmt.template(date, "EEEMMMd")
    }

    var body: some View {
        switch family {
        case .accessoryInline:
            Text(verbatim: inlineText)
                .accessoryBackground()
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 0) {
                timeText(size: 38)
                Text(Fmt.template(date, "EEEEMMMd"))
                    .font(.system(size: 13, weight: .semibold))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessoryBackground()
        case .systemMedium:
            HStack(alignment: .center) {
                timeText(size: 64)
                Spacer(minLength: 8)
                if showDate {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(Fmt.string(date, "EEEE").uppercased())
                            .font(theme.font(13, .bold))
                            .foregroundStyle(theme.accentColor)
                        Text(Fmt.string(date, "d"))
                            .font(theme.font(34))
                            .foregroundStyle(theme.fg)
                        Text(Fmt.string(date, "MMMM"))
                            .font(theme.font(14))
                            .foregroundStyle(theme.fg2)
                    }
                }
            }
            .themedBackground(theme)
        case .systemLarge:
            VStack(spacing: 12) {
                if showDate {
                    Text(Fmt.string(date, "EEEE").uppercased())
                        .font(theme.font(16, .bold))
                        .tracking(3)
                        .foregroundStyle(theme.accentColor)
                }
                Spacer()
                timeText(size: 96)
                if showDate {
                    Text(Fmt.template(date, "MMMMdy"))
                        .font(theme.font(20))
                        .foregroundStyle(theme.fg2)
                }
                Spacer()
                DayProgressBar(date: date, theme: theme)
            }
            .themedBackground(theme)
        default:
            VStack(alignment: .leading, spacing: 4) {
                if showDate {
                    Text(Fmt.string(date, "EEEE").uppercased())
                        .font(theme.font(12, .bold))
                        .tracking(1.5)
                        .foregroundStyle(theme.accentColor)
                }
                Spacer(minLength: 0)
                timeText(size: 48)
                if showDate {
                    Text(Fmt.template(date, "MMMd"))
                        .font(theme.font(15))
                        .foregroundStyle(theme.fg2)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .themedBackground(theme)
        }
    }

    private func timeText(size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(time.time)
                .font(theme.font(size))
                .monospacedDigit()
            if let period = time.period {
                Text(period)
                    .font(theme.font(size * 0.3, .semibold))
            }
        }
        .foregroundStyle(theme.fg)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
    }
}

/// Thin bar showing how much of the day has passed.
struct DayProgressBar: View {
    let date: Date
    let theme: Theme

    private var progress: Double {
        let start = Calendar.current.startOfDay(for: date)
        return min(max(date.timeIntervalSince(start) / 86_400, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(theme.fg.opacity(0.15))
                    Capsule().fill(theme.accentColor)
                        .frame(width: max(geo.size.width * progress, 6))
                }
            }
            .frame(height: 6)
            Text("\(Fmt.percent(progress)) of today")
                .font(theme.font(12, .medium))
                .foregroundStyle(theme.fg2)
        }
    }
}

// MARK: - Analog clock

struct AnalogClockFace: View {
    let date: Date
    let theme: Theme
    var showNumbers: Bool = true
    var plain: Bool = false

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
            let minute = Double(comps.minute ?? 0)
            let hour = Double((comps.hour ?? 0) % 12) + minute / 60
            ZStack {
                if !plain {
                    Circle().fill(theme.fg.opacity(0.08))
                    Circle().stroke(theme.fg.opacity(0.25), lineWidth: size * 0.015)
                }
                ForEach(0..<60, id: \.self) { i in
                    let major = i % 5 == 0
                    Capsule()
                        .fill(theme.fg.opacity(major ? 0.9 : 0.3))
                        .frame(width: major ? size * 0.022 : size * 0.01,
                               height: major ? size * 0.07 : size * 0.035)
                        .offset(y: -size * 0.43 + (major ? size * 0.035 : size * 0.0175))
                        .rotationEffect(.degrees(Double(i) * 6))
                }
                if showNumbers {
                    ForEach([12, 3, 6, 9], id: \.self) { n in
                        let angle = Double(n) / 12 * 2 * .pi
                        Text("\(n)")
                            .font(theme.font(size * 0.13))
                            .foregroundStyle(theme.fg)
                            .position(x: size / 2 + sin(angle) * size * 0.29,
                                      y: size / 2 - cos(angle) * size * 0.29)
                    }
                }
                hand(length: size * 0.24, width: size * 0.045, degrees: hour * 30, color: theme.fg)
                hand(length: size * 0.36, width: size * 0.028, degrees: minute * 6, color: theme.fg)
                Circle()
                    .fill(theme.accentColor)
                    .frame(width: size * 0.07, height: size * 0.07)
            }
            .frame(width: size, height: size)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }

    private func hand(length: CGFloat, width: CGFloat, degrees: Double, color: Color) -> some View {
        Capsule()
            .fill(color)
            .frame(width: width, height: length)
            .offset(y: -length / 2)
            .rotationEffect(.degrees(degrees))
    }
}

struct AnalogClockView: View {
    let date: Date
    let theme: Theme
    let family: WidgetFamily
    var showNumbers: Bool = true

    var body: some View {
        switch family {
        case .accessoryCircular:
            AnalogClockFace(date: date, theme: theme, showNumbers: false, plain: true)
                .accessoryBackground()
        case .systemMedium:
            HStack(spacing: 16) {
                AnalogClockFace(date: date, theme: theme, showNumbers: showNumbers)
                VStack(alignment: .leading, spacing: 4) {
                    Text(Fmt.string(date, "EEEE").uppercased())
                        .font(theme.font(13, .bold))
                        .foregroundStyle(theme.accentColor)
                    Text(Fmt.template(date, "MMMMd"))
                        .font(theme.font(24))
                        .foregroundStyle(theme.fg)
                        .minimumScaleFactor(0.6)
                    Text(Fmt.time(date, use24Hour: SharedSettings.use24Hour).time)
                        .font(theme.font(16, .medium))
                        .foregroundStyle(theme.fg2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .themedBackground(theme)
        case .systemLarge:
            VStack(spacing: 14) {
                AnalogClockFace(date: date, theme: theme, showNumbers: showNumbers)
                Text(Fmt.template(date, "EEEEMMMMd"))
                    .font(theme.font(18))
                    .foregroundStyle(theme.fg2)
            }
            .themedBackground(theme)
        default:
            AnalogClockFace(date: date, theme: theme, showNumbers: showNumbers)
                .themedBackground(theme, padded: true)
        }
    }
}
