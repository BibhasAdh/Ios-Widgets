import SwiftUI
import PhotosUI
import WidgetKit

struct ThemeEditorView: View {
    @Environment(ThemeLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss

    @State private var theme: Theme
    @State private var backgroundItem: PhotosPickerItem?
    @State private var loadingImage = false
    let isNew: Bool

    init(theme: Theme, isNew: Bool) {
        _theme = State(initialValue: theme)
        self.isNew = isNew
    }

    var body: some View {
        Form {
            Section {
                preview
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)

            Section("Name") {
                TextField("Theme name", text: $theme.name)
            }

            Section("Background") {
                Picker("Style", selection: $theme.background) {
                    ForEach(BackgroundStyle.allCases) { style in
                        Text(style.label).tag(style)
                    }
                }

                if theme.background == .image {
                    PhotosPicker(selection: $backgroundItem, matching: .images) {
                        HStack {
                            Label(theme.imageFile == nil ? "Choose image" : "Change image", systemImage: "photo")
                            if loadingImage {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    VStack(alignment: .leading) {
                        Text("Darken: \(Fmt.percent(theme.imageDim))")
                        Slider(value: $theme.imageDim, in: 0...0.8)
                    }
                } else {
                    ForEach(visibleColorIndices, id: \.self) { index in
                        let label: String = theme.background == .solid ? "Color" : "Color \(index + 1)"
                        ColorPicker(label, selection: colorBinding(index), supportsOpacity: false)
                    }
                    if theme.background != .solid {
                        HStack {
                            Button {
                                theme.colors.append(theme.accent)
                            } label: {
                                Label("Add color", systemImage: "plus.circle")
                            }
                            .disabled(theme.colors.count >= 5)
                            Spacer()
                            Button(role: .destructive) {
                                theme.colors.removeLast()
                            } label: {
                                Label("Remove", systemImage: "minus.circle")
                            }
                            .disabled(theme.colors.count <= 2)
                        }
                        .buttonStyle(.borderless)
                    }
                    if theme.background == .linear || theme.background == .angular {
                        VStack(alignment: .leading) {
                            Text("Angle: \(Int(theme.angle))°")
                            Slider(value: $theme.angle, in: 0...360, step: 5)
                        }
                    }
                }
            }

            Section("Text") {
                ColorPicker("Main text", selection: binding(\.foreground), supportsOpacity: false)
                ColorPicker("Secondary text", selection: binding(\.secondary), supportsOpacity: false)
                ColorPicker("Accent", selection: binding(\.accent), supportsOpacity: false)
                Picker("Font", selection: $theme.fontDesign) {
                    ForEach(ThemeFont.allCases) { font in
                        Text(font.label).font(.system(.body, design: font.design)).tag(font)
                    }
                }
                Picker("Weight", selection: $theme.weight) {
                    ForEach(ThemeWeight.allCases) { weight in
                        Text(weight.label).tag(weight)
                    }
                }
            }

            if theme.background != .image {
                Section("Pattern") {
                    Picker("Pattern", selection: $theme.pattern) {
                        ForEach(ThemePattern.allCases) { pattern in
                            Text(pattern.label).tag(pattern)
                        }
                    }
                    if theme.pattern != .none {
                        VStack(alignment: .leading) {
                            Text("Strength: \(Fmt.percent(theme.patternOpacity))")
                            Slider(value: $theme.patternOpacity, in: 0.05...0.8)
                        }
                    }
                }
            }

            if !isNew {
                Section {
                    Button("Delete theme", role: .destructive) {
                        library.delete(theme)
                        dismiss()
                    }
                }
            }
        }
        .navigationTitle(isNew ? "New Theme" : "Edit Theme")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if theme.background == .solid && theme.colors.isEmpty {
                        theme.colors = [RGBAColor(hex: 0x111111)]
                    }
                    library.save(theme)
                    dismiss()
                }
                .bold()
                .disabled(theme.name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onChange(of: theme.background) { _, newValue in
            if newValue != .solid && newValue != .image && theme.colors.count < 2 {
                theme.colors.append(theme.accent)
            }
        }
        .onChange(of: backgroundItem) { _, item in
            guard let item else { return }
            loadingImage = true
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let name = PhotoStore.shared.add(imageData: data, maxDimension: 1000, isThemeBackground: true) {
                    if let old = theme.imageFile { PhotoStore.shared.delete(named: old) }
                    theme.imageFile = name
                }
                loadingImage = false
            }
        }
    }

    private var preview: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                WidgetPreview(family: .systemSmall, scale: 0.85) {
                    DigitalClockView(date: .now, theme: theme, family: .systemSmall)
                }
                WidgetPreview(family: .systemMedium, scale: 0.85) {
                    QuoteView(quote: QuoteStore.shared.quote(for: .now, source: .builtIn), theme: theme, family: .systemMedium)
                }
                WidgetPreview(family: .systemSmall, scale: 0.85) {
                    CalendarView(date: .now, theme: theme, family: .systemSmall)
                }
                WidgetPreview(family: .systemSmall, scale: 0.85) {
                    MoonView(date: .now, theme: theme, family: .systemSmall)
                }
                WidgetPreview(family: .systemMedium, scale: 0.85) {
                    AestheticView(style: .blobs, caption: theme.name, theme: theme, family: .systemMedium)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .accessibilityIdentifier("theme-preview")
    }

    /// A solid background only uses its first color.
    private var visibleColorIndices: [Int] {
        theme.background == .solid ? Array(theme.colors.indices.prefix(1)) : Array(theme.colors.indices)
    }

    private func colorBinding(_ index: Int) -> Binding<Color> {
        Binding(
            get: { index < theme.colors.count ? theme.colors[index].color : .black },
            set: { newValue in
                if index < theme.colors.count { theme.colors[index] = RGBAColor(newValue) }
            }
        )
    }

    private func binding(_ keyPath: WritableKeyPath<Theme, RGBAColor>) -> Binding<Color> {
        Binding(
            get: { theme[keyPath: keyPath].color },
            set: { theme[keyPath: keyPath] = RGBAColor($0) }
        )
    }
}
