import Foundation
import CoreLocation

struct WeatherSnapshot: Codable, Hashable {
    struct HourPoint: Codable, Hashable {
        var date: Date
        var temperature: Double
        var code: Int
    }

    struct DayPoint: Codable, Hashable {
        var date: Date
        var high: Double
        var low: Double
        var code: Int
    }

    var place: String
    var temperature: Double
    var code: Int
    var isDay: Bool
    var high: Double
    var low: Double
    var hourly: [HourPoint]
    var daily: [DayPoint]
    var fetchedAt: Date
    var useCelsius: Bool

    var symbol: String { WeatherCode.symbol(for: code, isDay: isDay) }
    var summary: String { WeatherCode.description(for: code) }

    static var sample: WeatherSnapshot {
        let now = Date()
        let hour = Calendar.current.dateInterval(of: .hour, for: now)?.start ?? now
        let day = Calendar.current.startOfDay(for: now)
        let hourCodes = [1, 2, 2, 3, 61, 2]
        let dayCodes = [2, 61, 0, 3, 71]
        return WeatherSnapshot(
            place: "Cupertino",
            temperature: 21,
            code: 2,
            isDay: true,
            high: 24,
            low: 13,
            hourly: (0..<6).map {
                HourPoint(date: hour.addingTimeInterval(Double($0 + 1) * 3600), temperature: 21 + Double($0 % 3), code: hourCodes[$0])
            },
            daily: (0..<5).map {
                DayPoint(date: day.addingTimeInterval(Double($0) * 86_400), high: 24 - Double($0), low: 13 + Double($0 % 2), code: dayCodes[$0])
            },
            fetchedAt: now,
            useCelsius: true
        )
    }
}

enum WeatherCode {
    static func symbol(for code: Int, isDay: Bool = true) -> String {
        switch code {
        case 0: return isDay ? "sun.max.fill" : "moon.stars.fill"
        case 1, 2: return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51, 53, 55, 56, 57: return "cloud.drizzle.fill"
        case 65, 82: return "cloud.heavyrain.fill"
        case 61, 63, 66, 67, 80, 81: return "cloud.rain.fill"
        case 71, 73, 75, 77, 85, 86: return "cloud.snow.fill"
        case 95, 96, 99: return "cloud.bolt.rain.fill"
        default: return "cloud.fill"
        }
    }

    static func description(for code: Int) -> String {
        switch code {
        case 0: return "Clear"
        case 1: return "Mostly Clear"
        case 2: return "Partly Cloudy"
        case 3: return "Overcast"
        case 45, 48: return "Fog"
        case 51, 53, 55, 56, 57: return "Drizzle"
        case 61, 63, 66, 67, 80, 81: return "Rain"
        case 65, 82: return "Heavy Rain"
        case 71, 73, 75, 77, 85, 86: return "Snow"
        case 95, 96, 99: return "Thunderstorm"
        default: return "Cloudy"
        }
    }
}

struct OpenMeteoResponse: Decodable {
    struct Current: Decodable {
        let temperature_2m: Double
        let weather_code: Int
        let is_day: Int
    }

    struct Hourly: Decodable {
        let time: [String]
        let temperature_2m: [Double?]
        let weather_code: [Int?]
    }

    struct Daily: Decodable {
        let time: [String]
        let temperature_2m_max: [Double?]
        let temperature_2m_min: [Double?]
        let weather_code: [Int?]
    }

    let utc_offset_seconds: Int
    let current: Current
    let hourly: Hourly
    let daily: Daily
}

private struct GeocodingResponse: Decodable {
    struct Result: Decodable {
        let name: String
        let latitude: Double
        let longitude: Double
        let country: String?
    }

    let results: [Result]?
}

enum WeatherError: Error {
    case badURL
}

/// Weather from Open-Meteo (free, no API key).
enum WeatherClient {
    private static let cacheKey = "weather.cache.v1"

    static var cached: WeatherSnapshot? {
        get {
            guard let data = AppGroup.defaults.data(forKey: cacheKey) else { return nil }
            return try? JSONDecoder().decode(WeatherSnapshot.self, from: data)
        }
        set {
            if let newValue, let data = try? JSONEncoder().encode(newValue) {
                AppGroup.defaults.set(data, forKey: cacheKey)
            }
        }
    }

    static func fetch(place: SavedPlace, celsius: Bool, session: URLSession = .shared) async throws -> WeatherSnapshot {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(format: "%.4f", place.latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.4f", place.longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code,is_day"),
            URLQueryItem(name: "hourly", value: "temperature_2m,weather_code"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weather_code"),
            URLQueryItem(name: "forecast_days", value: "6"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "temperature_unit", value: celsius ? "celsius" : "fahrenheit"),
        ]
        guard let url = components?.url else { throw WeatherError.badURL }
        let (data, _) = try await session.data(from: url)
        let snapshot = try parse(data: data, place: place.name, celsius: celsius)
        cached = snapshot
        return snapshot
    }

    static func parse(data: Data, place: String, celsius: Bool, now: Date = Date()) throws -> WeatherSnapshot {
        let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
        let zone = TimeZone(secondsFromGMT: response.utc_offset_seconds) ?? .current
        let hourFormat = formatter("yyyy-MM-dd'T'HH:mm", zone)
        let dayFormat = formatter("yyyy-MM-dd", zone)

        var hours: [WeatherSnapshot.HourPoint] = []
        let h = response.hourly
        for (i, text) in h.time.enumerated() where hours.count < 6 {
            guard i < h.temperature_2m.count, i < h.weather_code.count,
                  let date = hourFormat.date(from: text), date > now,
                  let temp = h.temperature_2m[i], let code = h.weather_code[i] else { continue }
            hours.append(.init(date: date, temperature: temp, code: code))
        }

        var days: [WeatherSnapshot.DayPoint] = []
        let d = response.daily
        for (i, text) in d.time.enumerated() where days.count < 5 {
            guard i < d.temperature_2m_max.count, i < d.temperature_2m_min.count, i < d.weather_code.count,
                  let date = dayFormat.date(from: text),
                  let high = d.temperature_2m_max[i], let low = d.temperature_2m_min[i],
                  let code = d.weather_code[i] else { continue }
            days.append(.init(date: date, high: high, low: low, code: code))
        }

        let current = response.current
        return WeatherSnapshot(
            place: place,
            temperature: current.temperature_2m,
            code: current.weather_code,
            isDay: current.is_day == 1,
            high: days.first?.high ?? current.temperature_2m,
            low: days.first?.low ?? current.temperature_2m,
            hourly: hours,
            daily: days,
            fetchedAt: now,
            useCelsius: celsius
        )
    }

    /// Looks up a city by name.
    static func geocode(city: String, session: URLSession = .shared) async throws -> SavedPlace? {
        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
        ]
        guard let url = components?.url else { throw WeatherError.badURL }
        let (data, _) = try await session.data(from: url)
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        guard let first = response.results?.first else { return nil }
        return SavedPlace(name: first.name, latitude: first.latitude, longitude: first.longitude)
    }

    /// Where the weather widget should look: current location if allowed, else the
    /// last location the app saw, else the fallback city from Settings.
    static func resolvePlace() async -> SavedPlace? {
        if SharedSettings.useCurrentLocation {
            let manager = CLLocationManager()
            let status = manager.authorizationStatus
            if (status == .authorizedWhenInUse || status == .authorizedAlways),
               manager.isAuthorizedForWidgetUpdates,
               let location = manager.location {
                var name = SharedSettings.lastLocation?.name ?? "Current Location"
                if let placemarks = try? await CLGeocoder().reverseGeocodeLocation(location),
                   let locality = placemarks.first?.locality {
                    name = locality
                }
                return SavedPlace(name: name,
                                  latitude: location.coordinate.latitude,
                                  longitude: location.coordinate.longitude)
            }
            if let last = SharedSettings.lastLocation {
                return last
            }
        }
        return SharedSettings.fallbackCity
    }

    private static func formatter(_ format: String, _ zone: TimeZone) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = zone
        f.dateFormat = format
        return f
    }
}
