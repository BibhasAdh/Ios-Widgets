import SwiftUI
import WidgetKit
import AppIntents
import UIKit

// MARK: - Weather

struct WeatherEntry: TimelineEntry {
    let date: Date
    let snapshot: WeatherSnapshot?
    let theme: Theme
}

struct WeatherProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: .now, snapshot: .sample, theme: ThemePresets.all[6])
    }

    func snapshot(for configuration: ThemeOnlyIntent, in context: Context) async -> WeatherEntry {
        let theme = configuration.theme.resolvedTheme
        if context.isPreview {
            return WeatherEntry(date: .now, snapshot: WeatherClient.cached ?? .sample, theme: theme)
        }
        return WeatherEntry(date: .now, snapshot: await load(), theme: theme)
    }

    func timeline(for configuration: ThemeOnlyIntent, in context: Context) async -> Timeline<WeatherEntry> {
        let snapshot = await load()
        let now = Date()
        let entry = WeatherEntry(date: now, snapshot: snapshot, theme: configuration.theme.resolvedTheme)
        let refresh = snapshot == nil ? 3600.0 : 1800.0
        return Timeline(entries: [entry], policy: .after(now.addingTimeInterval(refresh)))
    }

    private func load() async -> WeatherSnapshot? {
        guard let place = await WeatherClient.resolvePlace() else { return WeatherClient.cached }
        do {
            return try await WeatherClient.fetch(place: place, celsius: SharedSettings.useCelsius)
        } catch {
            return WeatherClient.cached
        }
    }
}

struct WeatherEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WeatherEntry

    var body: some View {
        WeatherView(snapshot: entry.snapshot, theme: entry.theme, family: family)
    }
}

struct WeatherWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "WeatherWidget", intent: ThemeOnlyIntent.self, provider: WeatherProvider()) { entry in
            WeatherEntryView(entry: entry)
        }
        .configurationDisplayName("Weather")
        .description("Current conditions and forecast.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Battery

struct BatteryEntry: TimelineEntry {
    let date: Date
    let level: Double
    let isCharging: Bool
    let theme: Theme
}

struct BatteryProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> BatteryEntry {
        BatteryEntry(date: .now, level: 0.8, isCharging: false, theme: ThemePresets.default)
    }

    func snapshot(for configuration: ThemeOnlyIntent, in context: Context) async -> BatteryEntry {
        await current(configuration)
    }

    func timeline(for configuration: ThemeOnlyIntent, in context: Context) async -> Timeline<BatteryEntry> {
        let entry = await current(configuration)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(15 * 60)))
    }

    @MainActor
    private func current(_ configuration: ThemeOnlyIntent) -> BatteryEntry {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        let level = Double(device.batteryLevel) // -1 when unknown (e.g. simulator)
        let charging = device.batteryState == .charging || device.batteryState == .full
        return BatteryEntry(date: .now, level: level, isCharging: charging, theme: configuration.theme.resolvedTheme)
    }
}

struct BatteryEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: BatteryEntry

    var body: some View {
        BatteryView(level: entry.level, isCharging: entry.isCharging, theme: entry.theme, family: family)
    }
}

struct BatteryWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "BatteryWidget", intent: ThemeOnlyIntent.self, provider: BatteryProvider()) { entry in
            BatteryEntryView(entry: entry)
        }
        .configurationDisplayName("Battery")
        .description("Your iPhone's charge at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}
