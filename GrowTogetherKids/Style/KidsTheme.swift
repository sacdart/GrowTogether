import SwiftUI

extension Color {
    static let kidsCoral = Color(red: 0.96, green: 0.43, blue: 0.41)
    static let kidsSun = Color(red: 0.98, green: 0.80, blue: 0.35)
    static let kidsMint = Color(red: 0.46, green: 0.82, blue: 0.71)
    static let kidsOcean = Color(red: 0.38, green: 0.71, blue: 0.95)
    static let kidsPlum = Color(red: 0.61, green: 0.49, blue: 0.87)
    static let kidsInk = Color(red: 0.14, green: 0.16, blue: 0.25)
    static let kidsPaper = Color(red: 0.98, green: 0.96, blue: 0.91)
    static let kidsShell = Color.white
}

extension LinearGradient {
    static let kidsHero = LinearGradient(
        colors: [.kidsCoral, .kidsSun, .kidsOcean],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension KidAvatar {
    var tint: Color {
        switch self {
        case .fox: .kidsCoral
        case .panda: .kidsMint
        case .whale: .kidsOcean
        case .bunny: .kidsPlum
        }
    }
}

extension KidMood {
    var tint: Color {
        switch self {
        case .excited: .kidsSun
        case .focused: .kidsOcean
        case .calm: .kidsMint
        case .sleepy: .kidsPlum
        }
    }
}

extension KidAdventureTheme {
    var tint: Color {
        switch self {
        case .coral: .kidsCoral
        case .ocean: .kidsOcean
        case .mint: .kidsMint
        case .plum: .kidsPlum
        }
    }

    var softFill: Color {
        tint.opacity(0.16)
    }
}
