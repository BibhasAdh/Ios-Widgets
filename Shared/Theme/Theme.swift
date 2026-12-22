import SwiftUI
import UIKit

/// A color that can be stored as JSON.
struct RGBAColor: Codable, Hashable {
    var r: Double
    var g: Double
    var b: Double
    var a: Double

    init(r: Double, g: Double, b: Double, a: Double = 1) {
        self.r = r
        self.g = g
        self.b = b
        self.a = a
    }

    init(hex: UInt32, alpha: Double = 1) {
        r = Double((hex >> 16) & 0xFF) / 255
        g = Double((hex >> 8) & 0xFF) / 255
        b = Double(hex & 0xFF) / 255
        a = alpha
    }

    init(_ color: Color) {
        var rr: CGFloat = 0, gg: CGFloat = 0, bb: CGFloat = 0, aa: CGFloat = 1
        UIColor(color).getRed(&rr, green: &gg, blue: &bb, alpha: &aa)
        r = min(max(Double(rr), 0), 1)
        g = min(max(Double(gg), 0), 1)
        b = min(max(Double(bb), 0), 1)
        a = min(max(Double(aa), 0), 1)
    }

    var color: Color { Color(.sRGB, red: r, green: g, blue: b, opacity: a) }

    /// Relative brightness, 0 (black) ... 1 (white).
    var luminance: Double { 0.2126 * r + 0.7152 * g + 0.0722 * b }

    func opacity(_ value: Double) -> RGBAColor {
        RGBAColor(r: r, g: g, b: b, a: value)
    }
}

enum BackgroundStyle: String, Codable, CaseIterable, Identifiable {
    case solid, linear, radial, angular, image

    var id: String { rawValue }

    var label: String {
        switch self {
        case .solid: return "Solid"
        case .linear: return "Linear gradient"
        case .radial: return "Radial gradient"
        case .angular: return "Angular gradient"
        case .image: return "Image"
        }
    }
}

enum ThemeFont: String, Codable, CaseIterable, Identifiable {
    case standard, rounded, serif, monospaced

    var id: String { rawValue }

    var design: Font.Design {
        switch self {
        case .standard: return .default
        case .rounded: return .rounded
        case .serif: return .serif
        case .monospaced: return .monospaced
        }
    }

    var label: String { rawValue.capitalized }
}

enum ThemeWeight: String, Codable, CaseIterable, Identifiable {
    case light, regular, medium, semibold, bold, heavy, black

    var id: String { rawValue }

    var weight: Font.Weight {
        switch self {
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        }
    }

    var label: String { rawValue.capitalized }
}

enum ThemePattern: String, Codable, CaseIterable, Identifiable {
    case none, dots, grid, stripes, waves, stars

    var id: String { rawValue }
    var label: String { rawValue.capitalized }
}

/// The look shared by every widget: background, colors and typography.
struct Theme: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var background: BackgroundStyle
    var colors: [RGBAColor]
    var angle: Double
    var imageFile: String?
    var imageDim: Double
    var foreground: RGBAColor
    var secondary: RGBAColor
    var accent: RGBAColor
    var fontDesign: ThemeFont
    var weight: ThemeWeight
    var pattern: ThemePattern
    var patternOpacity: Double
    var isBuiltIn: Bool

    var fg: Color { foreground.color }
    var fg2: Color { secondary.color }
    var accentColor: Color { accent.color }
    /// Readable text color on top of the accent color.
    var onAccent: Color { accent.luminance > 0.6 ? .black : .white }

    var gradientColors: [Color] {
        let list = colors.map(\.color)
        if list.isEmpty { return [.black, .black] }
        if list.count == 1 { return [list[0], list[0]] }
        return list
    }

    func font(_ size: CGFloat, _ weightOverride: Font.Weight? = nil) -> Font {
        .system(size: size, weight: weightOverride ?? weight.weight, design: fontDesign.design)
    }

    /// Start/end points for a linear gradient at `angle` degrees (90 = top to bottom).
    var gradientPoints: (start: UnitPoint, end: UnitPoint) {
        let radians = angle * .pi / 180
        let dx = cos(radians) / 2
        let dy = sin(radians) / 2
        return (UnitPoint(x: 0.5 - dx, y: 0.5 - dy), UnitPoint(x: 0.5 + dx, y: 0.5 + dy))
    }

    /// A new editable copy with a fresh id.
    func duplicated(named newName: String? = nil) -> Theme {
        var copy = self
        copy.id = "custom-\(UUID().uuidString)"
        copy.name = newName ?? "\(name) Copy"
        copy.isBuiltIn = false
        return copy
    }
}
