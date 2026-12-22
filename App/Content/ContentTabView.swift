import SwiftUI
import PhotosUI
import WidgetKit

struct ContentTabView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        PhotosView()
                    } label: {
                        Label("Photos", systemImage: "photo.stack")
                    }
                    NavigationLink {
                        QuotesView()
                    } label: {
                        Label("My Quotes", systemImage: "quote.bubble")
                    }
                } footer: {
                    Text("Countdowns, notes and words are set right on the widget: touch and hold it and choose Edit Widget.")
                }
            }
            .navigationTitle("Content")
        }
    }
}

// MARK: - Photos

struct PhotosView: View {
    @State private var files: [String] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var importing = false

    private let columns = [GridItem(.adaptive(minimum: 100), spacing: 4)]

    var body: some View {
        ScrollView {
            if files.isEmpty && !importing {
                ContentUnavailableView("No photos yet",
                                       systemImage: "photo.on.rectangle.angled",
                                       description: Text("Add photos for the Photo Frame widget. They're resized and kept on this device."))
                    .padding(.top, 60)
            }
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(files, id: \.self) { file in
                    Color.gray.opacity(0.2)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay {
                            if let image = PhotoStore.shared.image(named: file) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                            }
                        }
                        .clipped()
                        .contextMenu {
                            Button(role: .destructive) {
                                PhotoStore.shared.delete(named: file)
                                refresh()
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(4)
        }
        .navigationTitle("Photos")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                PhotosPicker(selection: $pickerItems, maxSelectionCount: 20, matching: .images) {
                    if importing {
                        ProgressView()
                    } else {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .onAppear(perform: refresh)
        .onChange(of: pickerItems) { _, items in
            guard !items.isEmpty else { return }
            importing = true
            Task {
                for item in items {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        PhotoStore.shared.add(imageData: data)
                    }
                }
                pickerItems = []
                importing = false
                refresh()
            }
        }
    }

    private func refresh() {
        let current = PhotoStore.shared.photoFiles()
        if current != files {
            files = current
            WidgetCenter.shared.reloadTimelines(ofKind: "PhotoFrameWidget")
        }
    }
}

// MARK: - Quotes

struct QuotesView: View {
    @State private var quotes: [Quote] = QuoteStore.shared.userQuotes
    @State private var newText = ""
    @State private var newAuthor = ""

    var body: some View {
        List {
            Section("Add a quote") {
                TextField("Quote", text: $newText, axis: .vertical)
                    .lineLimit(2...5)
                TextField("Author (optional)", text: $newAuthor)
                Button("Add") {
                    let text = newText.trimmingCharacters(in: .whitespacesAndNewlines)
                    let author = newAuthor.trimmingCharacters(in: .whitespacesAndNewlines)
                    quotes.insert(Quote(text: text, author: author.isEmpty ? "Me" : author), at: 0)
                    newText = ""
                    newAuthor = ""
                    save()
                }
                .disabled(newText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Section {
                if quotes.isEmpty {
                    Text("Your quotes show up in the Quote widget alongside the built-in ones. Choose \"My quotes\" in Edit Widget to show only yours.")
                        .foregroundStyle(.secondary)
                }
                ForEach(quotes) { quote in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(quote.text)
                        Text("— \(quote.author)").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .onDelete { offsets in
                    quotes.remove(atOffsets: offsets)
                    save()
                }
            } header: {
                Text("My quotes")
            }
        }
        .navigationTitle("My Quotes")
    }

    private func save() {
        QuoteStore.shared.userQuotes = quotes
        WidgetCenter.shared.reloadTimelines(ofKind: "QuoteWidget")
    }
}
