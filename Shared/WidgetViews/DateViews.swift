import SwiftUI
import WidgetKit

// MARK: - Calendar

struct CalendarView: View {
    let date: Date
    let theme: Theme
    let family: WidgetFamily

    var body: some View {
        switch family {
        case .accessoryCircular:
            VStack(spacing: -2) {
                Text(Fmt.string(date, "EEE").uppercased())
                    .font(.system(size: 12, weight: .bold))
                Text(Fmt.string(date, "d"))
                    .font(.system(size: 26, weight: .semibold, design: theme.fontDesign.design))
            }
            .accessoryBackground()
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 0) {
                Text(Fmt.string(date, "EEEE"))
                    .font(.system(size: 14, weight: .bold))
                Text(Fmt.template(date, "MMMMd"))
                    .font(.system(size: 24, weight: .semibold, design: theme.fontDesign.design))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessoryBackground()
        case .systemMedium:
            HStack(spacing: 14) {
                dayBlock
                    .frame(width: 110, alignment: .leading)
                MonthGridView(date: date, theme: theme, compact: true)
            }
            .themedBackground(theme)
        case .systemLarge:
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(Fmt.string(date, "MMMM"))
                        .font(theme.font(30))
                        .foregroundStyle(theme.fg)
                    Text(Fmt.string(date, "yyyy"))
                        .font(theme.font(30, .light))
                        .foregroundStyle(theme.fg2)
                    Spacer()
                    Text(Fmt.string(date, "EEEE"))
                        .font(theme.font(14, .bold))
                        .foregroundStyle(theme.accentColor)
                }
                MonthGridView(date: date, theme: theme, compact: false)
                Spacer(minLength: 0)
            }
            .themedBackground(theme)
        default:
            dayBlock
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .themedBackground(theme)
        }
    }

    private var dayBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Fmt.string(date, "EEEE").uppercased())
                .font(theme.font(13, .bold))
                .tracking(1.2)
                .foregroundStyle(theme.accentColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(Fmt.string(date, "d"))
                .font(theme.font(64))
                .foregroundStyle(theme.fg)
                .minimumScaleFactor(0.6)
            Spacer(minLength: 0)
            Text(Fmt.string(date, "MMMM yyyy"))
                .font(theme.font(14))
                .foregroundStyle(theme.fg2)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

struct MonthGridView: View {
    let date: Date
    let theme: Theme
    var compact: Bool = false

    private var calendar: Calendar { Calendar.current }

    private var cells: [Int?] {
        guard let interval = calendar.dateInterval(of: .month, for: date),
              let range = calendar.range(of: .day, in: .month, for: date) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        var result: [Int?] = Array(repeating: nil, count: leading)
        result.append(contentsOf: range.map { Optional($0) })
        while result.count % 7 != 0 { result.append(nil) }
        return result
    }

    private var rows: [[Int?]] {
        let all = cells
        return stride(from: 0, to: all.count, by: 7).map { Array(all[$0..<min($0 + 7, all.count)]) }
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return Array(symbols[start...]) + Array(symbols[..<start])
    }

    var body: some View {
        let today = calendar.component(.day, from: date)
        let fontSize: CGFloat = compact ? 11 : 15
        let circle: CGFloat = compact ? 17 : 28
        VStack(spacing: compact ? 1 : 6) {
            HStack(spacing: 0) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(theme.font(fontSize - 1, .bold))
                        .foregroundStyle(theme.fg2)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 0) {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, day in
                        ZStack {
                            if day == today {
                                Circle()
                                    .fill(theme.accentColor)
                                    .frame(width: circle, height: circle)
                            }
                            if let day {
                                Text("\(day)")
                                    .font(theme.font(fontSize, day == today ? .bold : nil))
                                    .foregroundStyle(day == today ? theme.onAccent : theme.fg)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: circle)
                    }
                }
            }
        }
        .monospacedDigit()
    }
}

// MARK: - Countdown

struct CountdownView: View {
    let now: Date
    let target: Date
    let title: String
    let emoji: String
    let theme: Theme
    let family: WidgetFamily

    private var days: Int {
        let cal = Calendar.current
        return cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: target)).day ?? 0
    }

    private var unitLabel: String {
        if days < 0 { return days == -1 ? "day since" : "days since" }
        return days == 1 ? "day until" : "days until"
    }

    var body: some View {
        switch family {
        case .accessoryCircular:
            VStack(spacing: -2) {
                Text("\(abs(days))")
                    .font(.system(size: 24, weight: .bold, design: theme.fontDesign.design))
                    .minimumScaleFactor(0.5)
                Text("days")
                    .font(.system(size: 11, weight: .semibold))
            }
            .accessoryBackground()
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 0) {
                Text("\(emoji) \(title)")
                    .font(.system(size: 14, weight: .bold))
                    .lineLimit(1)
                Text(days == 0 ? "Today!" : "\(abs(days)) \(unitLabel)")
                    .font(.system(size: 22, weight: .semibold, design: theme.fontDesign.design))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessoryBackground()
        case .systemMedium:
            HStack(spacing: 16) {
                Text(emoji)
                    .font(.system(size: 56))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(theme.font(20))
                        .foregroundStyle(theme.fg)
                        .lineLimit(2)
                    Text(Fmt.template(target, "EEEEMMMMdy"))
                        .font(theme.font(13))
                        .foregroundStyle(theme.fg2)
                }
                Spacer(minLength: 4)
                bigNumber(size: 56)
            }
            .themedBackground(theme)
        default:
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(emoji).font(.system(size: 28))
                    Spacer()
                }
                Spacer(minLength: 0)
                bigNumber(size: 48)
                Text(title)
                    .font(theme.font(14, .semibold))
                    .foregroundStyle(theme.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .themedBackground(theme)
        }
    }

    @ViewBuilder
    private func bigNumber(size: CGFloat) -> some View {
        if days == 0 {
            Text("Today!")
                .font(theme.font(size * 0.6))
                .foregroundStyle(theme.accentColor)
        } else {
            VStack(alignment: .leading, spacing: -4) {
                Text("\(abs(days))")
                    .font(theme.font(size))
                    .foregroundStyle(theme.fg)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text(unitLabel)
                    .font(theme.font(12, .semibold))
                    .foregroundStyle(theme.accentColor)
            }
        }
    }
}
