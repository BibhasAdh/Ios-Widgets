import SwiftUI
import WidgetKit
import AppIntents

// MARK: - Photo frame

struct PhotoFrameView: View {
    let image: UIImage?
    let date: Date
    let caption: String
    let showDate: Bool
    let theme: Theme
    let family: WidgetFamily

    var body: some View {
        Group {
            if image == nil {
                VStack(spacing: 8) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(theme.accentColor)
                    Text("Add photos in Widget Studio")
                        .font(theme.font(13, .semibold))
                        .foregroundStyle(theme.fg)
                        .multilineTextAlignment(.center)
                }
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Spacer(minLength: 0)
                    if !caption.isEmpty {
                        Text(caption)
                            .font(theme.font(family == .systemSmall ? 14 : 17, .semibold))
                            .lineLimit(2)
                    }
                    if showDate {
                        Text(Fmt.template(date, "EEEEMMMd"))
                            .font(theme.font(12, .medium))
                            .opacity(0.85)
                    }
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.4), radius: 3, y: 1)
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
        }
        .widgetBackground(padded: false) {
            if let image {
                Color.black
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
                    .overlay {
                        if !caption.isEmpty || showDate {
                            LinearGradient(colors: [.clear, .black.opacity(0.45)],
                                           startPoint: .center, endPoint: .bottom)
                        }
                    }
                    .clipped()
            } else {
                ThemeBackgroundView(theme: theme)
            }
        }
    }
}

// MARK: - Quote

struct QuoteView: View {
    let quote: Quote
    let theme: Theme
    let family: WidgetFamily

    private var textSize: CGFloat {
        switch family {
        case .systemSmall: return 15
        case .systemLarge: return 26
        default: return 18
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "quote.opening")
                .font(.system(size: family == .systemLarge ? 28 : 16, weight: .bold))
                .foregroundStyle(theme.accentColor)
            Text(quote.text)
                .font(theme.font(textSize))
                .foregroundStyle(theme.fg)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 0)
            HStack(alignment: .center) {
                Text("— \(quote.author)")
                    .font(theme.font(family == .systemSmall ? 11 : 13, .medium))
                    .foregroundStyle(theme.fg2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 4)
                Button(intent: NextQuoteIntent()) {
                    Image(systemName: "arrow.forward.circle.fill")
                        .font(.system(size: family == .systemSmall ? 20 : 24))
                        .foregroundStyle(theme.accentColor)
                }
                .buttonStyle(.plain)
            }
        }
        .themedBackground(theme)
    }
}

// MARK: - Note

struct NoteView: View {
    let text: String
    let title: String
    let theme: Theme
    let family: WidgetFamily

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !title.isEmpty {
                HStack(spacing: 6) {
                    Circle()
                        .fill(theme.accentColor)
                        .frame(width: 8, height: 8)
                    Text(title.uppercased())
                        .font(theme.font(12, .bold))
                        .tracking(1.2)
                        .foregroundStyle(theme.accentColor)
                        .lineLimit(1)
                }
            }
            Text(text)
                .font(theme.font(family == .systemSmall ? 17 : 22))
                .foregroundStyle(theme.fg)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .themedBackground(theme)
    }
}

// MARK: - Word / emoji

struct WordView: View {
    let word: String
    let theme: Theme
    let family: WidgetFamily

    var body: some View {
        Text(word.isEmpty ? "✨" : word)
            .font(theme.font(family == .systemSmall ? 64 : 96))
            .foregroundStyle(theme.fg)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .minimumScaleFactor(0.15)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .themedBackground(theme)
    }
}
