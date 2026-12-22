import XCTest
import SwiftUI
@testable import WidgetStudio

final class ThemeTests: XCTestCase {
    private func freshDefaults() -> UserDefaults {
        let name = "test-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testPresetsRoundTripThroughJSON() throws {
        for theme in ThemePresets.all {
            let data = try JSONEncoder().encode(theme)
            let decoded = try JSONDecoder().decode(Theme.self, from: data)
            XCTAssertEqual(decoded, theme, "Theme \(theme.id) did not round-trip")
        }
    }

    func testPresetIDsAreUnique() {
        let ids = ThemePresets.all.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testStoreSavesUpdatesAndDeletes() {
        let store = ThemeStore(defaults: freshDefaults())
        var theme = ThemePresets.default.duplicated(named: "Mine")
        store.save(theme)
        XCTAssertEqual(store.theme(withID: theme.id).name, "Mine")
        XCTAssertFalse(store.theme(withID: theme.id).isBuiltIn)
        XCTAssertEqual(store.allThemes.first?.id, theme.id, "Custom themes come first")

        theme.name = "Renamed"
        store.save(theme)
        XCTAssertEqual(store.customThemes.count, 1)
        XCTAssertEqual(store.theme(withID: theme.id).name, "Renamed")

        store.delete(id: theme.id)
        XCTAssertTrue(store.customThemes.isEmpty)
        XCTAssertEqual(store.theme(withID: theme.id).id, ThemePresets.default.id, "Missing themes fall back to default")
    }

    func testUnknownOrNilThemeFallsBackToDefault() {
        let store = ThemeStore(defaults: freshDefaults())
        XCTAssertEqual(store.theme(withID: nil).id, ThemePresets.default.id)
        XCTAssertEqual(store.theme(withID: "nope").id, ThemePresets.default.id)
    }

    func testColorConversion() {
        let color = RGBAColor(Color(.sRGB, red: 0.2, green: 0.4, blue: 0.6, opacity: 1))
        XCTAssertEqual(color.r, 0.2, accuracy: 0.01)
        XCTAssertEqual(color.g, 0.4, accuracy: 0.01)
        XCTAssertEqual(color.b, 0.6, accuracy: 0.01)
        XCTAssertEqual(RGBAColor(hex: 0xFF8000).g, 128.0 / 255, accuracy: 0.001)
    }
}

final class MoonPhaseTests: XCTestCase {
    private func utc(_ text: String) -> Date {
        let f = ISO8601DateFormatter()
        return f.date(from: text)!
    }

    private func distanceFromNew(_ f: Double) -> Double { min(f, 1 - f) }

    func testKnownNewMoon() {
        // Total solar eclipse, 8 April 2024.
        let phase = MoonPhase(date: utc("2024-04-08T18:21:00Z"))
        XCTAssertLessThan(distanceFromNew(phase.fraction), 0.04)
        XCTAssertLessThan(phase.illumination, 0.03)
        XCTAssertEqual(phase.name, "New Moon")
    }

    func testKnownFullMoon() {
        let phase = MoonPhase(date: utc("2024-04-23T23:49:00Z"))
        XCTAssertEqual(phase.fraction, 0.5, accuracy: 0.04)
        XCTAssertGreaterThan(phase.illumination, 0.97)
        XCTAssertEqual(phase.name, "Full Moon")
    }

    func testNextFullMoonIsWithinOneCycle() {
        let start = utc("2024-04-08T18:21:00Z")
        let next = MoonPhase.next(0.5, after: start)
        let days = next.timeIntervalSince(start) / 86_400
        XCTAssertEqual(days, 14.8, accuracy: 1.2)
    }

    func testShapeAreasMatchIllumination() {
        let rect = CGRect(x: 0, y: 0, width: 100, height: 100)
        XCTAssertEqual(MoonShape(fraction: 0.5).path(in: rect).boundingRect.width, 100, accuracy: 0.5, "Full moon is the whole disc")
        XCTAssertEqual(MoonShape(fraction: 0.25).path(in: rect).boundingRect.width, 50, accuracy: 0.5, "First quarter is half the disc")
        XCTAssertEqual(MoonShape(fraction: 0.25).path(in: rect).boundingRect.minX, 50, accuracy: 0.5, "Waxing moon is lit on the right")
    }
}

final class QuoteStoreTests: XCTestCase {
    private let quotes = [
        Quote(text: "A", author: "1"),
        Quote(text: "B", author: "2"),
        Quote(text: "C", author: "3"),
    ]

    private func makeStore() -> QuoteStore {
        let name = "test-\(UUID().uuidString)"
        return QuoteStore(defaults: UserDefaults(suiteName: name)!, builtIn: quotes)
    }

    private func date(_ day: Int, _ hour: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        return cal.date(from: DateComponents(year: 2024, month: 5, day: day, hour: hour))!
    }

    func testSameQuoteAllDay() {
        let store = makeStore()
        XCTAssertEqual(store.quote(for: date(1, 8), source: .all), store.quote(for: date(1, 22), source: .all))
    }

    func testNewQuoteNextDay() {
        let store = makeStore()
        XCTAssertNotEqual(store.quote(for: date(1, 12), source: .all), store.quote(for: date(2, 12), source: .all))
    }

    func testNextButtonAdvances() {
        let store = makeStore()
        let first = store.quote(for: date(1, 12), source: .all)
        let tomorrow = store.quote(for: date(2, 12), source: .all)
        store.offset += 1
        XCTAssertNotEqual(store.quote(for: date(1, 12), source: .all), first)
        XCTAssertEqual(store.quote(for: date(1, 12), source: .all), tomorrow, "Next skips ahead by one quote")
    }

    func testMyQuotesFallBackToBuiltInWhenEmpty() {
        let store = makeStore()
        XCTAssertEqual(store.quotes(from: .mine), quotes)
        store.userQuotes = [Quote(text: "Mine", author: "Me")]
        XCTAssertEqual(store.quotes(from: .mine).map(\.text), ["Mine"])
        XCTAssertEqual(store.quotes(from: .all).count, 4)
    }

    func testBundledQuotesLoad() {
        XCTAssertGreaterThan(QuoteStore(defaults: UserDefaults(suiteName: "test-bundle")!).builtIn.count, 10)
    }
}

final class WeatherParsingTests: XCTestCase {
    private let json = """
    {
      "latitude": 52.52, "longitude": 13.41, "utc_offset_seconds": 3600, "timezone": "Europe/Berlin",
      "current": { "time": "2024-05-01T10:30", "temperature_2m": 18.4, "weather_code": 2, "is_day": 1 },
      "hourly": {
        "time": ["2024-05-01T09:00","2024-05-01T10:00","2024-05-01T11:00","2024-05-01T12:00","2024-05-01T13:00",
                 "2024-05-01T14:00","2024-05-01T15:00","2024-05-01T16:00","2024-05-01T17:00","2024-05-01T18:00"],
        "temperature_2m": [15.0, 17.0, 19.0, 20.0, 21.0, 22.0, 22.5, 21.0, 19.5, null],
        "weather_code": [0, 1, 2, 3, 61, 61, 2, 1, 0, 0]
      },
      "daily": {
        "time": ["2024-05-01","2024-05-02","2024-05-03","2024-05-04","2024-05-05","2024-05-06"],
        "temperature_2m_max": [23.0, 20.0, 18.0, 25.0, 26.0, 24.0],
        "temperature_2m_min": [11.0, 10.0, 9.0, 12.0, 14.0, 13.0],
        "weather_code": [2, 61, 3, 0, 1, 95]
      }
    }
    """

    func testParsesForecast() throws {
        // 10:30 local (+01:00) = 09:30 UTC.
        let now = ISO8601DateFormatter().date(from: "2024-05-01T09:30:00Z")!
        let s = try WeatherClient.parse(data: Data(json.utf8), place: "Berlin", celsius: true, now: now)

        XCTAssertEqual(s.place, "Berlin")
        XCTAssertEqual(s.temperature, 18.4)
        XCTAssertEqual(s.code, 2)
        XCTAssertTrue(s.isDay)
        XCTAssertEqual(s.high, 23)
        XCTAssertEqual(s.low, 11)

        XCTAssertEqual(s.hourly.count, 6)
        XCTAssertEqual(s.hourly.first?.temperature, 19.0, "First hour should be 11:00, the first after now")
        XCTAssertEqual(s.daily.count, 5)
        XCTAssertEqual(s.daily[1].code, 61)
    }

    func testSkipsNullValues() throws {
        let now = ISO8601DateFormatter().date(from: "2024-05-01T14:30:00Z")!
        let s = try WeatherClient.parse(data: Data(json.utf8), place: "Berlin", celsius: true, now: now)
        // 16:00, 17:00 local are after now; 18:00 is null and skipped.
        XCTAssertEqual(s.hourly.map(\.temperature), [21.0, 19.5])
    }

    func testWeatherCodeSymbols() {
        XCTAssertEqual(WeatherCode.symbol(for: 0, isDay: true), "sun.max.fill")
        XCTAssertEqual(WeatherCode.symbol(for: 0, isDay: false), "moon.stars.fill")
        XCTAssertEqual(WeatherCode.symbol(for: 95), "cloud.bolt.rain.fill")
        XCTAssertEqual(WeatherCode.description(for: 71), "Snow")
    }
}
