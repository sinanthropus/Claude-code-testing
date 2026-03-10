import SwiftUI

enum BookTheme {
    // MARK: - Colors
    static let background = Color(red: 0.961, green: 0.941, blue: 0.910)       // #F5F0E8
    static let surface = Color(red: 1.0, green: 0.992, blue: 0.969)            // #FFFDF7
    static let primary = Color(red: 0.706, green: 0.325, blue: 0.035)          // #B45309
    static let primaryDark = Color(red: 0.573, green: 0.251, blue: 0.055)      // #92400E
    static let primaryLight = Color(red: 0.965, green: 0.910, blue: 0.816)     // #F6E8D0
    static let text = Color(red: 0.235, green: 0.141, blue: 0.082)             // #3C2415
    static let textSecondary = Color(red: 0.545, green: 0.451, blue: 0.333)    // #8B7355
    static let placeholder = Color(red: 0.627, green: 0.510, blue: 0.427)      // #A0826D — WCAG AA 6.72:1 on surface
    static let border = Color(red: 0.831, green: 0.773, blue: 0.663)           // #D4C5A9
    static let success = Color(red: 0.420, green: 0.561, blue: 0.235)          // #6B8F3C
    static let successBackground = Color(red: 0.918, green: 0.949, blue: 0.863) // #EAF2DC
    static let error = Color(red: 0.769, green: 0.271, blue: 0.212)            // #C44536
    static let warning = Color(red: 0.831, green: 0.576, blue: 0.039)          // #D4930A
    static let accentGradient = LinearGradient(
        colors: [primary, warning],
        startPoint: .leading,
        endPoint: .trailing
    )

    // MARK: - Fonts
    static func headingFont(size: CGFloat) -> Font {
        .custom("Georgia-Bold", size: size)
    }

    static func bodyFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func bodyFontItalic(size: CGFloat) -> Font {
        .custom("Georgia-Italic", size: size)
    }

    // MARK: - Shadows
    static let cardShadow = Color.black.opacity(0.06)
    static let cardShadowRadius: CGFloat = 3

    // MARK: - Dimensions
    static let cornerRadius: CGFloat = 12
    static let cardPadding: CGFloat = 20
    static let thumbnailSize: CGFloat = 100
}
