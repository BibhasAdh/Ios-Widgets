import SwiftUI
import WidgetKit
import AppIntents

@main
struct WidgetStudioBundle: WidgetBundle {
    var body: some Widget {
        TimeWidgets().body
        ContentWidgets().body
    }
}

struct TimeWidgets: WidgetBundle {
    var body: some Widget {
        DigitalClockWidget()
        AnalogClockWidget()
        CalendarWidget()
        CountdownWidget()
        MoonPhaseWidget()
        BatteryWidget()
    }
}

struct ContentWidgets: WidgetBundle {
    var body: some Widget {
        PhotoFrameWidget()
        QuoteWidget()
        NoteWidget()
        WordWidget()
        WeatherWidget()
        AestheticWidget()
    }
}

/// Minute-aligned dates for clock timelines.
enum MinuteTimeline {
    static func dates(from date: Date = .now, count: Int = 60) -> [Date] {
        let start = Calendar.current.dateInterval(of: .minute, for: date)?.start ?? date
        return (0..<count).map { start.addingTimeInterval(Double($0) * 60) }
    }
}

extension Date {
    var nextMidnight: Date {
        let cal = Calendar.current
        return cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: self)) ?? addingTimeInterval(86_400)
    }
}

/// Entry for widgets that only need a date and a theme.
struct ThemedEntry: TimelineEntry {
    let date: Date
    let theme: Theme
}

/// Configuration for widgets whose only option is the theme.
struct ThemeOnlyIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Theme"
    static var description = IntentDescription("Choose a theme.")

    @Parameter(title: "Theme")
    var theme: ThemeEntity?
}
