import Foundation

/// Storage shared between the app and the widget extension.
enum AppGroup {
    static let identifier = "group.com.widgetstudio.shared"

    static let defaults: UserDefaults = UserDefaults(suiteName: identifier) ?? .standard

    /// The shared container. Falls back to the app's own Documents folder when the
    /// App Group is unavailable (e.g. unsigned builds), so nothing crashes.
    static var containerURL: URL {
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier) {
            return url
        }
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

/// Small date / number formatting helpers used by widget views.
enum Fmt {
    static func string(_ date: Date, _ format: String) -> String {
        let f = DateFormatter()
        f.locale = .current
        f.dateFormat = format
        return f.string(from: date)
    }

    static func template(_ date: Date, _ template: String) -> String {
        let f = DateFormatter()
        f.locale = .current
        f.setLocalizedDateFormatFromTemplate(template)
        return f.string(from: date)
    }

    static func time(_ date: Date, use24Hour: Bool) -> (time: String, period: String?) {
        if use24Hour {
            return (string(date, "HH:mm"), nil)
        }
        return (string(date, "h:mm"), string(date, "a"))
    }

    static func temperature(_ value: Double) -> String {
        "\(Int(value.rounded()))°"
    }

    static func percent(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }
}
