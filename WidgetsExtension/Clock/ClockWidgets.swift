import SwiftUI
import WidgetKit
import AppIntents

// MARK: - Digital

struct DigitalClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Digital Clock"
    static var description = IntentDescription("A big, beautiful digital clock.")

    @Parameter(title: "Theme")
    var theme: ThemeEntity?

    @Parameter(title: "Show date", default: true)
    var showDate: Bool
}

struct DigitalClockEntry: TimelineEntry {
    let date: Date
    let theme: Theme
    let showDate: Bool
}

struct DigitalClockProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> DigitalClockEntry {
        DigitalClockEntry(date: .now, theme: ThemePresets.default, showDate: true)
    }

    func snapshot(for configuration: DigitalClockIntent, in context: Context) async -> DigitalClockEntry {
        DigitalClockEntry(date: .now, theme: configuration.theme.resolvedTheme, showDate: configuration.showDate)
    }

    func timeline(for configuration: DigitalClockIntent, in context: Context) async -> Timeline<DigitalClockEntry> {
        let theme = configuration.theme.resolvedTheme
        let entries = MinuteTimeline.dates().map {
            DigitalClockEntry(date: $0, theme: theme, showDate: configuration.showDate)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct DigitalClockEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DigitalClockEntry

    var body: some View {
        DigitalClockView(date: entry.date, theme: entry.theme, family: family, showDate: entry.showDate)
    }
}

struct DigitalClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "DigitalClockWidget", intent: DigitalClockIntent.self, provider: DigitalClockProvider()) { entry in
            DigitalClockEntryView(entry: entry)
        }
        .configurationDisplayName("Digital Clock")
        .description("The time, styled your way.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline])
    }
}

// MARK: - Analog

struct AnalogClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Analog Clock"
    static var description = IntentDescription("A classic clock face.")

    @Parameter(title: "Theme")
    var theme: ThemeEntity?

    @Parameter(title: "Show numbers", default: true)
    var showNumbers: Bool
}

struct AnalogClockEntry: TimelineEntry {
    let date: Date
    let theme: Theme
    let showNumbers: Bool
}

struct AnalogClockProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> AnalogClockEntry {
        AnalogClockEntry(date: .now, theme: ThemePresets.default, showNumbers: true)
    }

    func snapshot(for configuration: AnalogClockIntent, in context: Context) async -> AnalogClockEntry {
        AnalogClockEntry(date: .now, theme: configuration.theme.resolvedTheme, showNumbers: configuration.showNumbers)
    }

    func timeline(for configuration: AnalogClockIntent, in context: Context) async -> Timeline<AnalogClockEntry> {
        let theme = configuration.theme.resolvedTheme
        let entries = MinuteTimeline.dates().map {
            AnalogClockEntry(date: $0, theme: theme, showNumbers: configuration.showNumbers)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct AnalogClockEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AnalogClockEntry

    var body: some View {
        AnalogClockView(date: entry.date, theme: entry.theme, family: family, showNumbers: entry.showNumbers)
    }
}

struct AnalogClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "AnalogClockWidget", intent: AnalogClockIntent.self, provider: AnalogClockProvider()) { entry in
            AnalogClockEntryView(entry: entry)
        }
        .configurationDisplayName("Analog Clock")
        .description("A clock face with hands.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular])
    }
}
