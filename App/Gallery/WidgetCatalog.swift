import SwiftUI
import WidgetKit
import UIKit

/// Draws a widget view at its real Home Screen size inside the app.
struct WidgetPreview<Content: View>: View {
    let family: WidgetFamily
    var scale: CGFloat = 1
    let content: Content

    init(family: WidgetFamily, scale: CGFloat = 1, @ViewBuilder content: () -> Content) {
        self.family = family
        self.scale = scale
        self.content = content()
    }

    static func size(for family: WidgetFamily) -> CGSize {
        switch family {
        case .systemMedium: return CGSize(width: 338, height: 158)
        case .systemLarge: return CGSize(width: 338, height: 354)
        default: return CGSize(width: 158, height: 158)
        }
    }

    var body: some View {
        let size = Self.size(for: family)
        content
            .environment(\.isInAppPreview, true)
            .frame(width: size.width, height: size.height)
            .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
            .scaleEffect(scale)
            .frame(width: size.width * scale, height: size.height * scale)
    }
}

struct WidgetCatalogItem: Identifiable {
    let id: String
    let name: String
    let summary: String
    let families: [WidgetFamily]
    let make: (WidgetFamily, Theme) -> AnyView
}

/// Every widget, with sample data, for the gallery.
enum WidgetCatalog {
    static var items: [WidgetCatalogItem] {
        [
            WidgetCatalogItem(id: "digital", name: "Digital Clock", summary: "The time, styled your way.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                AnyView(DigitalClockView(date: .now, theme: theme, family: family))
            },
            WidgetCatalogItem(id: "analog", name: "Analog Clock", summary: "A clock face with hands.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                AnyView(AnalogClockView(date: .now, theme: theme, family: family))
            },
            WidgetCatalogItem(id: "calendar", name: "Calendar", summary: "Today's date or the whole month.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                AnyView(CalendarView(date: .now, theme: theme, family: family))
            },
            WidgetCatalogItem(id: "countdown", name: "Countdown", summary: "Days until something special. Set the event in Edit Widget.",
                              families: [.systemSmall, .systemMedium]) { family, theme in
                AnyView(CountdownView(now: .now, target: sampleCountdownDate, title: "Summer Trip", emoji: "🏝️",
                                      theme: theme, family: family))
            },
            WidgetCatalogItem(id: "photo", name: "Photo Frame", summary: "Your photos on rotation. Add them in the Content tab.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                AnyView(PhotoFrameView(image: PhotoStore.shared.photoFiles().last.flatMap { PhotoStore.shared.image(named: $0) },
                                       date: .now, caption: "", showDate: true, theme: theme, family: family))
            },
            WidgetCatalogItem(id: "quote", name: "Quote of the Day", summary: "Daily inspiration with a tap-for-next button.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                AnyView(QuoteView(quote: QuoteStore.shared.quote(for: .now, source: .all), theme: theme, family: family))
            },
            WidgetCatalogItem(id: "note", name: "Note", summary: "Pin a note. Set the text in Edit Widget.",
                              families: [.systemSmall, .systemMedium]) { family, theme in
                AnyView(NoteView(text: "Drink water, stretch, and smile ✨", title: "Today", theme: theme, family: family))
            },
            WidgetCatalogItem(id: "word", name: "Word", summary: "One big word, emoji or initials.",
                              families: [.systemSmall, .systemMedium]) { family, theme in
                AnyView(WordView(word: family == .systemSmall ? "✨" : "dream", theme: theme, family: family))
            },
            WidgetCatalogItem(id: "weather", name: "Weather", summary: "Current conditions and forecast.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                AnyView(WeatherView(snapshot: WeatherClient.cached ?? .sample, theme: theme, family: family))
            },
            WidgetCatalogItem(id: "battery", name: "Battery", summary: "Your charge at a glance.",
                              families: [.systemSmall, .systemMedium]) { family, theme in
                AnyView(BatteryView(level: sampleBatteryLevel, isCharging: false, theme: theme, family: family))
            },
            WidgetCatalogItem(id: "moon", name: "Moon Phase", summary: "Tonight's moon and the week ahead.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                AnyView(MoonView(date: .now, theme: theme, family: family))
            },
            WidgetCatalogItem(id: "aesthetic", name: "Aesthetic", summary: "Pure decoration: blobs, rings or waves.",
                              families: [.systemSmall, .systemMedium, .systemLarge]) { family, theme in
                let style: AestheticStyle = family == .systemSmall ? .blobs : (family == .systemMedium ? .waves : .rings)
                return AnyView(AestheticView(style: style, caption: family == .systemSmall ? "" : "good vibes",
                                             theme: theme, family: family))
            },
        ]
    }

    private static var sampleCountdownDate: Date {
        Date().addingTimeInterval(86_400 * 23)
    }

    private static var sampleBatteryLevel: Double {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = Double(UIDevice.current.batteryLevel)
        return level < 0 ? 0.76 : level
    }
}
