import Foundation

struct SavedPlace: Codable, Hashable {
    var name: String
    var latitude: Double
    var longitude: Double
}

/// User preferences readable by both the app and the widgets.
enum SharedSettings {
    private static var defaults: UserDefaults { AppGroup.defaults }

    private enum Key {
        static let use24Hour = "settings.use24Hour"
        static let useCelsius = "settings.useCelsius"
        static let useCurrentLocation = "settings.useCurrentLocation"
        static let fallbackCity = "settings.fallbackCity"
        static let lastLocation = "settings.lastLocation"
    }

    static var use24Hour: Bool {
        get {
            if defaults.object(forKey: Key.use24Hour) == nil {
                let format = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current) ?? ""
                return !format.contains("a")
            }
            return defaults.bool(forKey: Key.use24Hour)
        }
        set { defaults.set(newValue, forKey: Key.use24Hour) }
    }

    static var useCelsius: Bool {
        get {
            if defaults.object(forKey: Key.useCelsius) == nil {
                return Locale.current.measurementSystem != .us
            }
            return defaults.bool(forKey: Key.useCelsius)
        }
        set { defaults.set(newValue, forKey: Key.useCelsius) }
    }

    static var useCurrentLocation: Bool {
        get {
            if defaults.object(forKey: Key.useCurrentLocation) == nil { return true }
            return defaults.bool(forKey: Key.useCurrentLocation)
        }
        set { defaults.set(newValue, forKey: Key.useCurrentLocation) }
    }

    static var fallbackCity: SavedPlace? {
        get { decode(Key.fallbackCity) }
        set { encode(newValue, Key.fallbackCity) }
    }

    /// Last location the app saw (saved by the app, used by the weather widget).
    static var lastLocation: SavedPlace? {
        get { decode(Key.lastLocation) }
        set { encode(newValue, Key.lastLocation) }
    }

    private static func decode<T: Decodable>(_ key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private static func encode<T: Encodable>(_ value: T?, _ key: String) {
        guard let value, let data = try? JSONEncoder().encode(value) else {
            defaults.removeObject(forKey: key)
            return
        }
        defaults.set(data, forKey: key)
    }
}
