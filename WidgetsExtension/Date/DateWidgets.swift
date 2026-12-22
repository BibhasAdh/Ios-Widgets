import SwiftUI
import WidgetKit
import AppIntents

// MARK: - Calendar

struct CalendarProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ThemedEntry {
        ThemedEntry(date: .now, theme: ThemePresets.default)
    }

    func snapshot(for configuration: ThemeOnlyIntent, in context: Context) async -> ThemedEntry {
        ThemedEntry(date: .now, theme: configuration.theme.resolvedTheme)
    }

    func timeline(for configuration: ThemeOnlyIntent, in context: Context) async -> Timeline<ThemedEntry> {
        let now = Date()
        let theme = configuration.theme.resolvedTheme
        let entries = [ThemedEntry(date: now, theme: theme), ThemedEntry(date: now.nextMidnight, theme: theme)]
        return Timeline(entries: entries, policy: .after(now.nextMidnight.addingTimeInterval(60)))
    }
}

struct CalendarEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ThemedEntry

    var body: some View {
        CalendarView(date: entry.date, theme: entry.theme, family: family)
    }
}

struct CalendarWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "CalendarWidget", intent: ThemeOnlyIntent.self, provider: CalendarProvider()) { entry in
            CalendarEntryView(entry: entry)
        }
        .configurationDisplayName("Calendar")
        .description("Today's date or the whole month.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular])
    }
}

// MARK: - Countdown

struct CountdownIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Countdown"
    static var description = IntentDescription("Count the days to something special.")

    @Parameter(title: "Event", default: "New Year")
    var eventName: String

    @Parameter(title: "Date")
    var eventDate: Date?

    @Parameter(title: "Emoji", default: "🎉")
    var emoji: String

    @Parameter(title: "Theme")
    var theme: ThemeEntity?
}

struct CountdownEntry: TimelineEntry {
    let date: Date
    let target: Date
    let title: String
    let emoji: String
    let theme: Theme
}

struct CountdownProvider: AppIntentTimelineProvider {
    static func nextNewYear(after date: Date = .now) -> Date {
        let cal = Calendar.current
        let year = cal.component(.year, from: date) + 1
        return cal.date(from: DateComponents(year: year, month: 1, day: 1)) ?? date.addingTimeInterval(86_400 * 30)
    }

    func placeholder(in context: Context) -> CountdownEntry {
        CountdownEntry(date: .now, target: Self.nextNewYear(), title: "New Year", emoji: "🎉", theme: ThemePresets.default)
    }

    func snapshot(for configuration: CountdownIntent, in context: Context) async -> CountdownEntry {
        entry(for: .now, configuration)
    }

    func timeline(for configuration: CountdownIntent, in context: Context) async -> Timeline<CountdownEntry> {
        var dates = [Date()]
        var next = Date().nextMidnight
        for _ in 0..<7 {
            dates.append(next)
            next = next.nextMidnight
        }
        return Timeline(entries: dates.map { entry(for: $0, configuration) }, policy: .atEnd)
    }

    private func entry(for date: Date, _ configuration: CountdownIntent) -> CountdownEntry {
        CountdownEntry(
            date: date,
            target: configuration.eventDate ?? Self.nextNewYear(after: date),
            title: configuration.eventName,
            emoji: configuration.emoji,
            theme: configuration.theme.resolvedTheme
        )
    }
}

struct CountdownEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CountdownEntry

    var body: some View {
        CountdownView(now: entry.date, target: entry.target, title: entry.title, emoji: entry.emoji,
                      theme: entry.theme, family: family)
    }
}

struct CountdownWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "CountdownWidget", intent: CountdownIntent.self, provider: CountdownProvider()) { entry in
            CountdownEntryView(entry: entry)
        }
        .configurationDisplayName("Countdown")
        .description("Days until birthdays, trips and holidays.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

// MARK: - Moon phase

struct MoonProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ThemedEntry {
        ThemedEntry(date: .now, theme: ThemePresets.all[1])
    }

    func snapshot(for configuration: ThemeOnlyIntent, in context: Context) async -> ThemedEntry {
        ThemedEntry(date: .now, theme: configuration.theme.resolvedTheme)
    }

    func timeline(for configuration: ThemeOnlyIntent, in context: Context) async -> Timeline<ThemedEntry> {
        let now = Date()
        let theme = configuration.theme.resolvedTheme
        let entries = (0..<4).map { ThemedEntry(date: now.addingTimeInterval(Double($0) * 6 * 3600), theme: theme) }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct MoonEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ThemedEntry

    var body: some View {
        MoonView(date: entry.date, theme: entry.theme, family: family)
    }
}

struct MoonPhaseWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "MoonPhaseWidget", intent: ThemeOnlyIntent.self, provider: MoonProvider()) { entry in
            MoonEntryView(entry: entry)
        }
        .configurationDisplayName("Moon Phase")
        .description("Tonight's moon, and the week ahead.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular])
    }
}
