import SwiftUI
import WidgetKit
import AppIntents

// MARK: - Photo frame

struct PhotoFrameIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Photo Frame"
    static var description = IntentDescription("Rotates through photos you add in Widget Studio.")

    @Parameter(title: "Change photo", default: .threeHours)
    var interval: PhotoInterval

    @Parameter(title: "Caption", default: "")
    var caption: String

    @Parameter(title: "Show date", default: false)
    var showDate: Bool

    @Parameter(title: "Theme")
    var theme: ThemeEntity?
}

struct PhotoEntry: TimelineEntry {
    let date: Date
    /// File name in PhotoStore; the image is loaded only when drawn to save memory.
    let photoFile: String?
    let caption: String
    let showDate: Bool
    let theme: Theme
}

struct PhotoFrameProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> PhotoEntry {
        PhotoEntry(date: .now, photoFile: nil, caption: "", showDate: false, theme: ThemePresets.default)
    }

    func snapshot(for configuration: PhotoFrameIntent, in context: Context) async -> PhotoEntry {
        PhotoEntry(date: .now, photoFile: PhotoStore.shared.photoFiles().first, caption: configuration.caption,
                   showDate: configuration.showDate, theme: configuration.theme.resolvedTheme)
    }

    func timeline(for configuration: PhotoFrameIntent, in context: Context) async -> Timeline<PhotoEntry> {
        let files = PhotoStore.shared.photoFiles()
        let theme = configuration.theme.resolvedTheme
        let now = Date()
        guard !files.isEmpty else {
            let entry = PhotoEntry(date: now, photoFile: nil, caption: configuration.caption,
                                   showDate: configuration.showDate, theme: theme)
            return Timeline(entries: [entry], policy: .after(now.addingTimeInterval(3600)))
        }
        let slot = configuration.interval.hours * 3600
        let base = Int(now.timeIntervalSince1970 / slot)
        let count = max(1, min(24, Int(24 / configuration.interval.hours)))
        let entries: [PhotoEntry] = (0..<count).map { k in
            let date = k == 0 ? now : Date(timeIntervalSince1970: Double(base + k) * slot)
            return PhotoEntry(date: date, photoFile: files[(base + k) % files.count], caption: configuration.caption,
                              showDate: configuration.showDate, theme: theme)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct PhotoEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PhotoEntry

    var body: some View {
        PhotoFrameView(image: entry.photoFile.flatMap { PhotoStore.shared.image(named: $0) },
                       date: entry.date, caption: entry.caption, showDate: entry.showDate,
                       theme: entry.theme, family: family)
    }
}

struct PhotoFrameWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "PhotoFrameWidget", intent: PhotoFrameIntent.self, provider: PhotoFrameProvider()) { entry in
            PhotoEntryView(entry: entry)
        }
        .configurationDisplayName("Photo Frame")
        .description("Your favorite photos, on rotation.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

// MARK: - Quote

struct QuoteIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Quote"
    static var description = IntentDescription("A new quote every day.")

    @Parameter(title: "Quotes", default: .all)
    var source: QuoteSource

    @Parameter(title: "Theme")
    var theme: ThemeEntity?
}

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: Quote
    let theme: Theme
}

struct QuoteProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(date: .now, quote: QuoteStore.shared.builtIn[0], theme: ThemePresets.default)
    }

    func snapshot(for configuration: QuoteIntent, in context: Context) async -> QuoteEntry {
        QuoteEntry(date: .now, quote: QuoteStore.shared.quote(for: .now, source: configuration.source),
                   theme: configuration.theme.resolvedTheme)
    }

    func timeline(for configuration: QuoteIntent, in context: Context) async -> Timeline<QuoteEntry> {
        let now = Date()
        let entry = QuoteEntry(date: now, quote: QuoteStore.shared.quote(for: now, source: configuration.source),
                               theme: configuration.theme.resolvedTheme)
        return Timeline(entries: [entry], policy: .after(now.nextMidnight))
    }
}

struct QuoteEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: QuoteEntry

    var body: some View {
        QuoteView(quote: entry.quote, theme: entry.theme, family: family)
    }
}

struct QuoteWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "QuoteWidget", intent: QuoteIntent.self, provider: QuoteProvider()) { entry in
            QuoteEntryView(entry: entry)
        }
        .configurationDisplayName("Quote of the Day")
        .description("Daily inspiration. Tap the arrow for another.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Note

struct NoteIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Note"
    static var description = IntentDescription("A note or reminder on your Home Screen.")

    @Parameter(title: "Title", default: "Note")
    var heading: String

    @Parameter(title: "Text", default: "Drink water, stretch, and smile ✨")
    var text: String

    @Parameter(title: "Theme")
    var theme: ThemeEntity?
}

struct NoteEntry: TimelineEntry {
    let date: Date
    let title: String
    let text: String
    let theme: Theme
}

struct NoteProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> NoteEntry {
        NoteEntry(date: .now, title: "Note", text: "Drink water, stretch, and smile ✨", theme: ThemePresets.all[3])
    }

    func snapshot(for configuration: NoteIntent, in context: Context) async -> NoteEntry {
        NoteEntry(date: .now, title: configuration.heading, text: configuration.text, theme: configuration.theme.resolvedTheme)
    }

    func timeline(for configuration: NoteIntent, in context: Context) async -> Timeline<NoteEntry> {
        let entry = await snapshot(for: configuration, in: context)
        return Timeline(entries: [entry], policy: .never)
    }
}

struct NoteEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NoteEntry

    var body: some View {
        NoteView(text: entry.text, title: entry.title, theme: entry.theme, family: family)
    }
}

struct NoteWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "NoteWidget", intent: NoteIntent.self, provider: NoteProvider()) { entry in
            NoteEntryView(entry: entry)
        }
        .configurationDisplayName("Note")
        .description("Pin a note. Long-press and Edit Widget to change the text.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Word

struct WordIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Word"
    static var description = IntentDescription("One big word, emoji or initials.")

    @Parameter(title: "Text", default: "✨")
    var word: String

    @Parameter(title: "Theme")
    var theme: ThemeEntity?
}

struct WordEntry: TimelineEntry {
    let date: Date
    let word: String
    let theme: Theme
}

struct WordProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WordEntry {
        WordEntry(date: .now, word: "✨", theme: ThemePresets.default)
    }

    func snapshot(for configuration: WordIntent, in context: Context) async -> WordEntry {
        WordEntry(date: .now, word: configuration.word, theme: configuration.theme.resolvedTheme)
    }

    func timeline(for configuration: WordIntent, in context: Context) async -> Timeline<WordEntry> {
        let entry = await snapshot(for: configuration, in: context)
        return Timeline(entries: [entry], policy: .never)
    }
}

struct WordEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WordEntry

    var body: some View {
        WordView(word: entry.word, theme: entry.theme, family: family)
    }
}

struct WordWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "WordWidget", intent: WordIntent.self, provider: WordProvider()) { entry in
            WordEntryView(entry: entry)
        }
        .configurationDisplayName("Word")
        .description("A single word, emoji or initials, set big.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Aesthetic

struct AestheticIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Aesthetic"
    static var description = IntentDescription("Decorative shapes in your theme's colors.")

    @Parameter(title: "Style", default: .blobs)
    var style: AestheticStyle

    @Parameter(title: "Caption", default: "")
    var caption: String

    @Parameter(title: "Theme")
    var theme: ThemeEntity?
}

struct AestheticEntry: TimelineEntry {
    let date: Date
    let style: AestheticStyle
    let caption: String
    let theme: Theme
}

struct AestheticProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> AestheticEntry {
        AestheticEntry(date: .now, style: .blobs, caption: "", theme: ThemePresets.default)
    }

    func snapshot(for configuration: AestheticIntent, in context: Context) async -> AestheticEntry {
        AestheticEntry(date: .now, style: configuration.style, caption: configuration.caption,
                       theme: configuration.theme.resolvedTheme)
    }

    func timeline(for configuration: AestheticIntent, in context: Context) async -> Timeline<AestheticEntry> {
        let entry = await snapshot(for: configuration, in: context)
        return Timeline(entries: [entry], policy: .never)
    }
}

struct AestheticEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AestheticEntry

    var body: some View {
        AestheticView(style: entry.style, caption: entry.caption, theme: entry.theme, family: family)
    }
}

struct AestheticWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "AestheticWidget", intent: AestheticIntent.self, provider: AestheticProvider()) { entry in
            AestheticEntryView(entry: entry)
        }
        .configurationDisplayName("Aesthetic")
        .description("Pure decoration to tie your Home Screen together.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
