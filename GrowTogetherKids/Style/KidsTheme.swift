import SwiftUI

extension Color {
    static let kidsCoral = Color(red: 0.99, green: 0.47, blue: 0.55)
    static let kidsSun = Color(red: 1.00, green: 0.84, blue: 0.37)
    static let kidsMint = Color(red: 0.44, green: 0.87, blue: 0.73)
    static let kidsOcean = Color(red: 0.39, green: 0.77, blue: 0.98)
    static let kidsPlum = Color(red: 0.70, green: 0.55, blue: 0.99)
    static let kidsInk = Color(red: 0.17, green: 0.19, blue: 0.34)
    static let kidsOutline = Color(red: 0.24, green: 0.22, blue: 0.47)
    static let kidsShadow = Color(red: 0.34, green: 0.24, blue: 0.58)
    static let kidsPaper = Color(red: 0.92, green: 0.97, blue: 1.00)
    static let kidsShell = Color(red: 1.00, green: 0.99, blue: 0.96)
    static let kidsCloud = Color.white
}

extension LinearGradient {
    static let kidsHero = LinearGradient(
        colors: [.kidsPlum, .kidsCoral, .kidsSun],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let kidsBackdrop = LinearGradient(
        colors: [
            Color(red: 0.82, green: 0.93, blue: 1.00),
            Color(red: 0.98, green: 0.92, blue: 0.98),
            Color(red: 1.00, green: 0.97, blue: 0.88)
        ],
        startPoint: .top,
        endPoint: .bottom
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
