import SwiftUI
import WidgetKit

struct GalleryView: View {
    @Environment(ThemeLibrary.self) private var library
    @State private var selectedThemeID: String = ThemePresets.default.id
    @State private var showHelp = false

    private var theme: Theme {
        library.themes.first { $0.id == selectedThemeID } ?? ThemePresets.default
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    ThemeChipRow(themes: library.themes, selectedID: $selectedThemeID)

                    ForEach(WidgetCatalog.items) { item in
                        VStack(alignment: .leading, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name).font(.title3.bold())
                                Text(item.summary).font(.subheadline).foregroundStyle(.secondary)
                            }
                            .padding(.horizontal)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(alignment: .top, spacing: 16) {
                                    ForEach(item.families, id: \.self) { family in
                                        WidgetPreview(family: family) {
                                            item.make(family, theme)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 12)
                            }
                        }
                        .accessibilityIdentifier("gallery-\(item.id)")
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
}

struct ThemeChipRow: View {
    let themes: [Theme]
    @Binding var selectedID: String

    var body: some View {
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
                    .accessibilityIdentifier("theme-chip-\(theme.id)")
                }
            }
            .padding(.horizontal)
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
