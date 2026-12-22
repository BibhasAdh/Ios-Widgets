import Foundation

/// Moon phase from the mean synodic month (accurate to well under a day).
struct MoonPhase {
    static let synodicMonth = 29.530588853
    /// New moon of 2000-01-06 18:14 UTC.
    static let referenceNewMoon = Date(timeIntervalSince1970: 947_182_440)

    /// Position in the cycle: 0 = new, 0.5 = full, approaching 1 = new again.
    let fraction: Double

    init(date: Date) {
        let days = date.timeIntervalSince(MoonPhase.referenceNewMoon) / 86_400
        var f = days.truncatingRemainder(dividingBy: MoonPhase.synodicMonth) / MoonPhase.synodicMonth
        if f < 0 { f += 1 }
        fraction = f
    }

    init(fraction: Double) {
        self.fraction = fraction
    }

    /// Lit part of the disc, 0...1.
    var illumination: Double { (1 - cos(2 * .pi * fraction)) / 2 }

    var ageInDays: Double { fraction * MoonPhase.synodicMonth }

    var name: String {
        switch fraction {
        case ..<0.0339: return "New Moon"
        case ..<0.216: return "Waxing Crescent"
        case ..<0.284: return "First Quarter"
        case ..<0.466: return "Waxing Gibbous"
        case ..<0.534: return "Full Moon"
        case ..<0.716: return "Waning Gibbous"
        case ..<0.784: return "Last Quarter"
        case ..<0.9661: return "Waning Crescent"
        default: return "New Moon"
        }
    }

    /// The next date at which the cycle reaches `target` (0 = new, 0.5 = full).
    static func next(_ target: Double, after date: Date) -> Date {
        let current = MoonPhase(date: date).fraction
        var delta = target - current
        if delta <= 0.0001 { delta += 1 }
        return date.addingTimeInterval(delta * synodicMonth * 86_400)
    }
}
