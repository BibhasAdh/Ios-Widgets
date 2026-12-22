import Foundation
import AppIntents

struct Quote: Codable, Hashable, Identifiable {
    var text: String
    var author: String

    var id: String { text + "|" + author }
}

enum QuoteSource: String, AppEnum {
    case all, builtIn, mine

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Quotes"
    static var caseDisplayRepresentations: [QuoteSource: DisplayRepresentation] = [
        .all: "All quotes",
        .builtIn: "Built-in quotes",
        .mine: "My quotes",
    ]
}

/// Bundled quotes plus the user's own, and a stable "quote of the day".
final class QuoteStore {
    static let shared = QuoteStore()

    private let defaults: UserDefaults
    private let userKey = "quotes.user.v1"
    private let offsetKey = "quotes.offset"
    let builtIn: [Quote]

    init(defaults: UserDefaults = AppGroup.defaults, builtIn: [Quote]? = nil) {
        self.defaults = defaults
        self.builtIn = builtIn ?? QuoteStore.loadBundled()
    }

    private static func loadBundled() -> [Quote] {
        guard let url = Bundle.main.url(forResource: "quotes", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let quotes = try? JSONDecoder().decode([Quote].self, from: data),
              !quotes.isEmpty else {
            return [Quote(text: "Make today beautiful.", author: "Widget Studio")]
        }
        return quotes
    }

    var userQuotes: [Quote] {
        get {
            guard let data = defaults.data(forKey: userKey),
                  let quotes = try? JSONDecoder().decode([Quote].self, from: data) else { return [] }
            return quotes
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: userKey)
            }
        }
    }

    /// Advanced by the widget's "next" button.
    var offset: Int {
        get { defaults.integer(forKey: offsetKey) }
        set { defaults.set(newValue, forKey: offsetKey) }
    }

    func quotes(from source: QuoteSource) -> [Quote] {
        let list: [Quote]
        switch source {
        case .all: list = userQuotes + builtIn
        case .builtIn: list = builtIn
        case .mine: list = userQuotes
        }
        return list.isEmpty ? builtIn : list
    }

    func quote(for date: Date, source: QuoteSource, calendar: Calendar = .current) -> Quote {
        let list = quotes(from: source)
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        let count = list.count
        let index = (((day + offset) % count) + count) % count
        return list[index]
    }
}

/// Interactive widget button: show the next quote.
struct NextQuoteIntent: AppIntent {
    static var title: LocalizedStringResource = "Next Quote"
    static var description = IntentDescription("Shows the next quote in your quote widgets.")

    func perform() async throws -> some IntentResult {
        QuoteStore.shared.offset += 1
        return .result()
    }
}
