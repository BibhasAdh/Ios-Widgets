import SwiftUI
import WidgetKit

enum GallerySize: String, CaseIterable, Identifiable {
    case small, medium, large

    var id: String { rawValue }
    var label: String { rawValue.capitalized }

    var family: WidgetFamily {
        switch self {
        case .small: return .systemSmall
        case .medium: return .systemMedium
        case .large: return .systemLarge
        }
    }
}

struct GalleryView: View {
    @Environment(ThemeLibrary.self) private var library
    // Launch arguments (-galleryTheme midnight -gallerySize large) set the starting
    // state; the UI screenshot test uses them.
    @State private var selectedThemeID: String =
        UserDefaults.standard.string(forKey: "galleryTheme") ?? ThemePresets.default.id
    @State private var size: GallerySize =
        GallerySize(rawValue: UserDefaults.standard.string(forKey: "gallerySize") ?? "") ?? .small
    @State private var showHelp = false

    private var theme: Theme {
        library.themes.first { $0.id == selectedThemeID } ?? ThemePresets.default
    }

    private var items: [WidgetCatalogItem] {
        WidgetCatalog.items.filter { $0.families.contains(size.family) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ThemeChipRow(themes: library.themes, selectedID: $selectedThemeID)

                    Picker("Size", selection: $size) {
                        ForEach(GallerySize.allCases) { size in
                            Text(size.label).tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .accessibilityIdentifier("gallery-size")

                    if size == .small {
                        smallGrid
                    } else {
                        wideList
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Widget Studio")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showHelp = true
                    } label: {
                        Image(systemName: "questionmark.circle")
                    }
                    .accessibilityLabel("How to add widgets")
                }
            }
            .sheet(isPresented: $showHelp) { AddWidgetHelpView() }
            .onAppear { library.reload() }
        }
    }

    private var smallGrid: some View {
        LazyVGrid(columns: [GridItem(.fixed(158), spacing: 18), GridItem(.fixed(158))], spacing: 22) {
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 8) {
                    WidgetPreview(family: .systemSmall) {
                        item.make(.systemSmall, theme)
                    }
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                        .padding(.leading, 4)
                }
                .accessibilityIdentifier("gallery-\(item.id)")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var wideList: some View {
        VStack(alignment: .leading, spacing: 28) {
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name).font(.title3.bold())
                        Text(item.summary).font(.subheadline).foregroundStyle(.secondary)
                    }
                    WidgetPreview(family: size.family) {
                        item.make(size.family, theme)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
                .accessibilityIdentifier("gallery-\(item.id)")
            }
            if size == .large {
                Text("Countdown, Note, Word and Battery come in Small and Medium.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }
        }
    }
}

struct ThemeChipRow: View {
    let themes: [Theme]
    @Binding var selectedID: String

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(themes) { theme in
                        Button {
                            withAnimation(.snappy) { selectedID = theme.id }
                        } label: {
                            HStack(spacing: 8) {
                                ThemeBackgroundView(theme: theme)
                                    .frame(width: 22, height: 22)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(.white.opacity(0.6), lineWidth: 1))
                                Text(theme.name)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                Capsule().fill(selectedID == theme.id ? Color.accentColor.opacity(0.18) : Color(.secondarySystemGroupedBackground))
                            )
                            .overlay(
                                Capsule().stroke(selectedID == theme.id ? Color.accentColor : .clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                        .id(theme.id)
                        .accessibilityIdentifier("theme-chip-\(theme.id)")
                    }
                }
                .padding(.horizontal)
            }
            .onAppear { proxy.scrollTo(selectedID, anchor: .center) }
        }
    }
}

struct AddWidgetHelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Add a widget") {
                    step(1, "Touch and hold an empty spot on your Home Screen until the apps jiggle.")
                    step(2, "Tap Edit (or +) in the top corner, then Add Widget.")
                    step(3, "Search for Widget Studio, pick a widget and a size, and tap Add Widget.")
                }
                Section("Pick a theme") {
                    step(4, "Touch and hold the widget, choose Edit Widget, and tap Theme.")
                    step(5, "Make your own themes in the Themes tab. Every widget updates when you save.")
                }
                Section("Lock Screen") {
                    step(6, "Clock, Calendar, Countdown, Battery and Moon also work on the Lock Screen: touch and hold the Lock Screen, tap Customize, then tap the widget area.")
                }
            }
            .navigationTitle("How to add widgets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func step(_ n: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(n)")
                .font(.headline)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Color.accentColor.opacity(0.2)))
            Text(text)
        }
        .padding(.vertical, 2)
    }
}
