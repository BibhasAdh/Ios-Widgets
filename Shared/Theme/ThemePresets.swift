import Foundation

enum ThemePresets {
    static var `default`: Theme { all[0] }

    static let all: [Theme] = [
        make("sunset", "Sunset", .linear, [0xFF7E5F, 0xFEB47B], angle: 120,
             fg: 0xFFFFFF, secondary: 0xFFF1E6, accent: 0xFFF3B0, font: .rounded, weight: .bold),
        make("midnight", "Midnight", .linear, [0x0F2027, 0x203A43, 0x2C5364], angle: 90,
             fg: 0xFFFFFF, secondary: 0xB8C7D1, accent: 0x7FDBFF, font: .standard, weight: .semibold,
             pattern: .stars, patternOpacity: 0.55),
        make("pastel", "Pastel Dream", .linear, [0xFBC2EB, 0xA6C1EE], angle: 135,
             fg: 0x3D3A5C, secondary: 0x6B6890, accent: 0xFF6FA5, font: .rounded, weight: .semibold),
        make("paper", "Paper", .solid, [0xF5EFE6],
             fg: 0x2B2B2B, secondary: 0x7A7268, accent: 0xC0392B, font: .serif, weight: .regular,
             pattern: .dots, patternOpacity: 0.12),
        make("neon", "Neon Grid", .radial, [0x2A0845, 0x08010F],
             fg: 0x39FF14, secondary: 0xB28DFF, accent: 0xFF00E5, font: .monospaced, weight: .bold,
             pattern: .grid, patternOpacity: 0.18),
        make("mono", "Mono", .solid, [0x111111],
             fg: 0xFFFFFF, secondary: 0x9A9A9A, accent: 0xFFFFFF, font: .standard, weight: .light),
        make("ocean", "Ocean", .linear, [0x2193B0, 0x6DD5ED], angle: 100,
             fg: 0xFFFFFF, secondary: 0xE0F7FF, accent: 0xFFFFFF, font: .rounded, weight: .semibold,
             pattern: .waves, patternOpacity: 0.18),
        make("forest", "Forest", .linear, [0x134E5E, 0x71B280], angle: 60,
             fg: 0xF1FFE7, secondary: 0xC9E4C5, accent: 0xFFE66D, font: .serif, weight: .semibold),
        make("aurora", "Aurora", .angular, [0x00C9FF, 0x92FE9D, 0xF9F871, 0xFC5C7D], angle: 0,
             fg: 0xFFFFFF, secondary: 0xF4F4F4, accent: 0x1D1D35, font: .rounded, weight: .heavy),
        make("lavender", "Lavender", .linear, [0xE0C3FC, 0x8EC5FC], angle: 90,
             fg: 0x2E1A47, secondary: 0x5D4A7A, accent: 0x7B2CBF, font: .serif, weight: .medium),
        make("coffee", "Coffee", .linear, [0x3E2723, 0x6D4C41], angle: 90,
             fg: 0xF3E5D8, secondary: 0xC8AD95, accent: 0xD7A86E, font: .serif, weight: .regular),
        make("candy", "Candy", .linear, [0xFF9A9E, 0xFAD0C4], angle: 45,
             fg: 0x5B2333, secondary: 0x8C4A5A, accent: 0xFFFFFF, font: .rounded, weight: .black,
             pattern: .stripes, patternOpacity: 0.12),
        make("matcha", "Matcha", .solid, [0xDDE5B6],
             fg: 0x3A5A40, secondary: 0x588157, accent: 0xA98467, font: .rounded, weight: .medium),
        make("cosmic", "Cosmic", .radial, [0x4E54C8, 0x1B1B3A],
             fg: 0xFFFFFF, secondary: 0xC3C6FF, accent: 0xFFD166, font: .standard, weight: .bold,
             pattern: .stars, patternOpacity: 0.7),
    ]

    private static func make(
        _ id: String,
        _ name: String,
        _ background: BackgroundStyle,
        _ colors: [UInt32],
        angle: Double = 90,
        fg: UInt32,
        secondary: UInt32,
        accent: UInt32,
        font: ThemeFont,
        weight: ThemeWeight,
        pattern: ThemePattern = .none,
        patternOpacity: Double = 0.15
    ) -> Theme {
        Theme(
            id: id,
            name: name,
            background: background,
            colors: colors.map { RGBAColor(hex: $0) },
            angle: angle,
            imageFile: nil,
            imageDim: 0.25,
            foreground: RGBAColor(hex: fg),
            secondary: RGBAColor(hex: secondary),
            accent: RGBAColor(hex: accent),
            fontDesign: font,
            weight: weight,
            pattern: pattern,
            patternOpacity: patternOpacity,
            isBuiltIn: true
        )
    }
}
