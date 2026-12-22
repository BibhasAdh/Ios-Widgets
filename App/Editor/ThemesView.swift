import SwiftUI
import WidgetKit

struct ThemesView: View {
    @Environment(ThemeLibrary.self) private var library
    @State private var editing: EditorTarget?

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if !library.custom.isEmpty {
                        section("My Themes", themes: library.custom)
                    }
                    section("Built-in", themes: library.builtIn)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Themes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editing = EditorTarget(theme: ThemePresets.default.duplicated(named: "My Theme"), isNew: true)
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("New theme")
                    .accessibilityIdentifier("new-theme")
                }
            }
            .sheet(item: $editing) { target in
                NavigationStack {
                    ThemeEditorView(theme: target.theme, isNew: target.isNew)
                }
            }
        }
    }

    private func section(_ title: String, themes: [Theme]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.title3.bold())
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(themes) { theme in
                    Button {
                        if theme.isBuiltIn {
                            editing = EditorTarget(theme: theme.duplicated(), isNew: true)
                        } else {
                            editing = EditorTarget(theme: theme, isNew: false)
                        }
                    } label: {
                        ThemeCard(theme: theme)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("theme-card-\(theme.id)")
                    .contextMenu {
                        Button {
                            editing = EditorTarget(theme: theme.duplicated(), isNew: true)
                        } label: {
                            Label("Duplicate", systemImage: "plus.square.on.square")
                        }
                        if !theme.isBuiltIn {
                            Button(role: .destructive) {
                                library.delete(theme)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }
}

struct EditorTarget: Identifiable {
    let theme: Theme
    let isNew: Bool
    var id: String { theme.id }
}

struct ThemeCard: View {
    let theme: Theme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            WidgetPreview(family: .systemSmall, scale: 0.92) {
                CalendarView(date: .now, theme: theme, family: .systemSmall)
            }
            HStack {
                Text(theme.name).font(.subheadline.weight(.semibold))
                Spacer()
                if theme.isBuiltIn {
                    Image(systemName: "lock.fill").font(.caption2).foregroundStyle(.secondary)
                }
            }
            .frame(width: 158 * 0.92)
        }
    }
}
