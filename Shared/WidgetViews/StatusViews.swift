import SwiftUI
import WidgetKit

// MARK: - Weather

struct WeatherView: View {
    let snapshot: WeatherSnapshot?
    let theme: Theme
    let family: WidgetFamily

    var body: some View {
        Group {
            if let snapshot {
                content(snapshot)
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "location.slash")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(theme.accentColor)
                    Text("Open Widget Studio to set your location")
                        .font(theme.font(13, .semibold))
                        .foregroundStyle(theme.fg)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .themedBackground(theme)
    }

    @ViewBuilder
    private func content(_ s: WeatherSnapshot) -> some View {
        switch family {
        case .systemMedium:
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    header(s, tempSize: 40)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        symbol(s, size: 28)
                        Text(s.summary).font(theme.font(13, .semibold)).foregroundStyle(theme.fg)
                        highLow(s)
                    }
                }
                hourlyRow(s)
            }
        case .systemLarge:
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    header(s, tempSize: 52)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        symbol(s, size: 36)
                        Text(s.summary).font(theme.font(15, .semibold)).foregroundStyle(theme.fg)
                        highLow(s)
                    }
                }
                hourlyRow(s)
                Rectangle().fill(theme.fg.opacity(0.15)).frame(height: 1)
                VStack(spacing: 6) {
                    ForEach(s.daily, id: \.date) { day in
                        HStack {
                            Text(Calendar.current.isDateInToday(day.date) ? "Today" : Fmt.string(day.date, "EEEE"))
                                .font(theme.font(14, .medium))
                                .foregroundStyle(theme.fg)
                                .frame(width: 96, alignment: .leading)
                            Image(systemName: WeatherCode.symbol(for: day.code))
                                .symbolRenderingMode(.multicolor)
                                .frame(width: 28)
                            Spacer()
                            Text(Fmt.temperature(day.low)).foregroundStyle(theme.fg2)
                            Text(Fmt.temperature(day.high)).foregroundStyle(theme.fg)
                                .frame(width: 40, alignment: .trailing)
                        }
                        .font(theme.font(14, .medium))
                    }
                }
                Spacer(minLength: 0)
            }
        default:
            VStack(alignment: .leading, spacing: 2) {
                header(s, tempSize: 42)
                Spacer(minLength: 0)
                symbol(s, size: 22)
                Text(s.summary)
                    .font(theme.font(13, .semibold))
                    .foregroundStyle(theme.fg)
                    .lineLimit(1)
                highLow(s)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func header(_ s: WeatherSnapshot, tempSize: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 3) {
                Text(s.place)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Image(systemName: "location.fill").font(.system(size: 9))
            }
            .font(theme.font(14, .semibold))
            .foregroundStyle(theme.fg)
            Text(Fmt.temperature(s.temperature))
                .font(theme.font(tempSize, .light))
                .foregroundStyle(theme.fg)
        }
    }

    private func symbol(_ s: WeatherSnapshot, size: CGFloat) -> some View {
        Image(systemName: s.symbol)
            .symbolRenderingMode(.multicolor)
            .font(.system(size: size))
    }

    private func highLow(_ s: WeatherSnapshot) -> some View {
        Text("H:\(Fmt.temperature(s.high))  L:\(Fmt.temperature(s.low))")
            .font(theme.font(12, .medium))
            .foregroundStyle(theme.fg2)
    }

    private func hourlyRow(_ s: WeatherSnapshot) -> some View {
        HStack(spacing: 0) {
            ForEach(s.hourly, id: \.date) { hour in
                VStack(spacing: 5) {
                    Text(Fmt.template(hour.date, SharedSettings.use24Hour ? "HH" : "ha"))
                        .font(theme.font(11, .semibold))
                        .foregroundStyle(theme.fg2)
                    Image(systemName: WeatherCode.symbol(for: hour.code))
                        .symbolRenderingMode(.multicolor)
                        .font(.system(size: 16))
                    Text(Fmt.temperature(hour.temperature))
                        .font(theme.font(13, .semibold))
                        .foregroundStyle(theme.fg)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Battery

struct BatteryRing: View {
    let level: Double
    let isCharging: Bool
    let theme: Theme
    var lineWidth: CGFloat = 10

    private var ringColor: Color {
        if isCharging { return .green }
        return level < 0.2 ? .red : theme.accentColor
    }

    var body: some View {
        ZStack {
            Circle().stroke(theme.fg.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(level, 0.001))
                .stroke(ringColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Image(systemName: isCharging ? "bolt.fill" : "iphone")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(isCharging ? .green : theme.fg2)
                Text(level < 0 ? "--" : Fmt.percent(level))
                    .font(theme.font(20))
                    .foregroundStyle(theme.fg)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(lineWidth / 2)
    }
}

struct BatteryView: View {
    /// 0...1, or negative when unknown.
    let level: Double
    let isCharging: Bool
    let theme: Theme
    let family: WidgetFamily

    private var safeLevel: Double { max(level, 0) }

    private var statusText: String {
        if level < 0 { return "Unavailable" }
        if isCharging { return level >= 1 ? "Fully charged" : "Charging" }
        return level < 0.2 ? "Low battery" : "On battery"
    }

    private var batterySymbol: String {
        if isCharging { return "battery.100.bolt" }
        switch safeLevel {
        case ..<0.13: return "battery.0"
        case ..<0.38: return "battery.25"
        case ..<0.63: return "battery.50"
        case ..<0.88: return "battery.75"
        default: return "battery.100"
        }
    }

    var body: some View {
        switch family {
        case .accessoryCircular:
            Gauge(value: safeLevel) {
                Image(systemName: isCharging ? "bolt.fill" : "iphone")
            } currentValueLabel: {
                Text(level < 0 ? "--" : "\(Int((safeLevel * 100).rounded()))")
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .accessoryBackground()
        case .accessoryRectangular:
            HStack(spacing: 8) {
                Image(systemName: batterySymbol)
                    .font(.system(size: 26))
                VStack(alignment: .leading, spacing: 0) {
                    Text(level < 0 ? "--" : Fmt.percent(safeLevel))
                        .font(.system(size: 22, weight: .semibold, design: theme.fontDesign.design))
                    Text(statusText).font(.system(size: 12, weight: .medium))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessoryBackground()
        case .systemMedium:
            HStack(spacing: 18) {
                BatteryRing(level: level < 0 ? -1 : safeLevel, isCharging: isCharging, theme: theme, lineWidth: 12)
                VStack(alignment: .leading, spacing: 4) {
                    Text("iPhone")
                        .font(theme.font(13, .bold))
                        .foregroundStyle(theme.accentColor)
                    Text(level < 0 ? "--" : Fmt.percent(safeLevel))
                        .font(theme.font(40))
                        .foregroundStyle(theme.fg)
                    HStack(spacing: 6) {
                        Image(systemName: batterySymbol)
                        Text(statusText)
                    }
                    .font(theme.font(13, .medium))
                    .foregroundStyle(theme.fg2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .themedBackground(theme)
        default:
            BatteryRing(level: level < 0 ? -1 : safeLevel, isCharging: isCharging, theme: theme, lineWidth: 11)
                .themedBackground(theme)
        }
    }
}
