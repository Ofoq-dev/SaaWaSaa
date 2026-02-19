import SwiftUI

enum Theme {
    // MARK: - Overlay Gradient (warm charcoal)

    static let overlayGradient: [Color] = [
        Color(red: 0.08, green: 0.07, blue: 0.09),
        Color(red: 0.10, green: 0.09, blue: 0.12),
        Color(red: 0.07, green: 0.08, blue: 0.10),
        Color(red: 0.09, green: 0.08, blue: 0.08),
    ]

    // MARK: - Accent

    static let gold = Color(red: 0.76, green: 0.65, blue: 0.42)
    static let goldLight = Color(red: 0.82, green: 0.72, blue: 0.52)

    // MARK: - Text on dark overlay

    static let textPrimary = Color.white.opacity(0.92)
    static let textSecondary = Color.white.opacity(0.55)
    static let textTertiary = Color.white.opacity(0.30)

    // MARK: - Glass card

    static let cardBackground = Color.white.opacity(0.06)
    static let cardBorder = Color.white.opacity(0.10)

    // MARK: - Button

    static let buttonBackground = Color.white.opacity(0.08)
    static let buttonBorder = Color.white.opacity(0.15)
}
