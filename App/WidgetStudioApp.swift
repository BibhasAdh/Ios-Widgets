import SwiftUI
import WidgetKit

@main
struct WidgetStudioApp: App {
    @State private var library = ThemeLibrary()
    @StateObject private var location = LocationHelper()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
                .environmentObject(location)
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            GalleryView()
                .tabItem { Label("Widgets", systemImage: "square.grid.2x2.fill") }
            ThemesView()
                .tabItem { Label("Themes", systemImage: "paintpalette.fill") }
            ContentTabView()
                .tabItem { Label("Content", systemImage: "photo.on.rectangle") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
    }
}

/// App-side list of themes, kept in sync with ThemeStore.
@Observable
final class ThemeLibrary {
    var themes: [Theme] = []

    init() { reload() }

    func reload() {
        themes = ThemeStore.shared.allThemes
    }

    func save(_ theme: Theme) {
        ThemeStore.shared.save(theme)
        reload()
    }

    func delete(_ theme: Theme) {
        ThemeStore.shared.delete(id: theme.id)
        reload()
    }

    var custom: [Theme] { themes.filter { !$0.isBuiltIn } }
    var builtIn: [Theme] { themes.filter { $0.isBuiltIn } }
}
