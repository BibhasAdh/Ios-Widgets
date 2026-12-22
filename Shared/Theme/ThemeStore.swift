import Foundation
import WidgetKit

/// Loads and saves custom themes in the shared App Group.
final class ThemeStore {
    static let shared = ThemeStore()

    private let defaults: UserDefaults
    private let key = "customThemes.v1"

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    var customThemes: [Theme] {
        guard let data = defaults.data(forKey: key),
              let themes = try? JSONDecoder().decode([Theme].self, from: data) else {
            return []
        }
        return themes
    }

    /// Custom themes first, then built-in presets.
    var allThemes: [Theme] { customThemes + ThemePresets.all }

    func theme(withID id: String?) -> Theme {
        guard let id else { return ThemePresets.default }
        return allThemes.first { $0.id == id } ?? ThemePresets.default
    }

    func save(_ theme: Theme) {
        var themes = customThemes
        var copy = theme
        copy.isBuiltIn = false
        if let index = themes.firstIndex(where: { $0.id == copy.id }) {
            themes[index] = copy
        } else {
            themes.insert(copy, at: 0)
        }
        write(themes)
    }

    func delete(id: String) {
        let themes = customThemes
        if let removed = themes.first(where: { $0.id == id }), let file = removed.imageFile {
            PhotoStore.shared.delete(named: file)
        }
        write(themes.filter { $0.id != id })
    }

    private func write(_ themes: [Theme]) {
        if let data = try? JSONEncoder().encode(themes) {
            defaults.set(data, forKey: key)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
