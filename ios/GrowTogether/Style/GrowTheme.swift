import SwiftUI

extension Color {
    static let growPrimary = Color(red: 0.16, green: 0.58, blue: 0.52)
    static let growPrimarySoft = Color(red: 0.87, green: 0.96, blue: 0.93)
    static let growSun = Color(red: 0.98, green: 0.79, blue: 0.35)
    static let growSky = Color(red: 0.70, green: 0.85, blue: 0.98)
    static let growBerry = Color(red: 0.83, green: 0.46, blue: 0.60)
    static let growInk = Color(red: 0.14, green: 0.20, blue: 0.26)
    static let growPaper = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let growCard = Color.white
}

extension LinearGradient {
    static let growHero = LinearGradient(
        colors: [.growPrimary, .growSky],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension DevelopmentalArea {
    var tint: Color {
        switch self {
        case .language: .growPrimary
        case .emotion: .growBerry
        case .counting: .orange
        case .calming: .indigo
        case .creativity: .pink
        case .movement: .blue
        case .science: .mint
        }
    }
}

extension ParentSupportMode {
    var tint: Color {
        switch self {
        case .fullCoViewing: .growPrimary
        case .lightTouch: .orange
        case .guidedIndependent: .indigo
        }
    }
}

extension RoutineMoment {
    var tint: Color {
        switch self {
        case .busyHome: .growSun
        case .bedtime: .indigo
        case .travel: .blue
        case .calmDown: .mint
        }
    }
}
