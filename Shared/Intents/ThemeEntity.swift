import AppIntents

/// Lets every widget pick a theme from the "Edit Widget" menu.
struct ThemeEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Theme"
    static var defaultQuery = ThemeQuery()

    var id: String
    var name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    init(id: String, name: String) {
        self.id = id
        self.name = name
    }

    init(theme: Theme) {
        self.init(id: theme.id, name: theme.name)
    }
}

struct ThemeQuery: EntityQuery {
    func entities(for identifiers: [ThemeEntity.ID]) async throws -> [ThemeEntity] {
        ThemeStore.shared.allThemes
            .filter { identifiers.contains($0.id) }
            .map(ThemeEntity.init(theme:))
    }

    func suggestedEntities() async throws -> [ThemeEntity] {
        ThemeStore.shared.allThemes.map(ThemeEntity.init(theme:))
    }

    func defaultResult() async -> ThemeEntity? {
        ThemeEntity(theme: ThemePresets.default)
    }
}

extension Optional where Wrapped == ThemeEntity {
    /// The full theme for a widget's chosen entity (default theme when none).
    var resolvedTheme: Theme { ThemeStore.shared.theme(withID: self?.id) }
}

// MARK: - Widget option enums

enum PhotoInterval: String, AppEnum {
    case hourly, threeHours, sixHours, daily

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Change photo"
    static var caseDisplayRepresentations: [PhotoInterval: DisplayRepresentation] = [
        .hourly: "Every hour",
        .threeHours: "Every 3 hours",
        .sixHours: "Every 6 hours",
        .daily: "Every day",
    ]

    var hours: Double {
        switch self {
        case .hourly: return 1
        case .threeHours: return 3
        case .sixHours: return 6
        case .daily: return 24
        }
    }
}

enum AestheticStyle: String, AppEnum, CaseIterable {
    case blobs, rings, waves, plain

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Style"
    static var caseDisplayRepresentations: [AestheticStyle: DisplayRepresentation] = [
        .blobs: "Soft blobs",
        .rings: "Rings",
        .waves: "Waves",
        .plain: "Plain",
    ]
}
