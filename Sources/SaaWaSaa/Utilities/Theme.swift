import AppKit
import SwiftUI

enum Theme {
    // MARK: - Typography

    /// Calligraphic wordmark for "ساعة وساعة"; ships with macOS.
    static let wordmarkFont = "DiwanThuluth"
    /// Reading face for break messages and overlay controls.
    static let messageFont = "Damascus"

    // MARK: - Overlay Gradient (warm charcoal)

    static let overlayGradient: [Color] = [
        Color(red: 0.08, green: 0.07, blue: 0.09),
        Color(red: 0.10, green: 0.09, blue: 0.11),
        Color(red: 0.07, green: 0.07, blue: 0.08),
        Color(red: 0.09, green: 0.08, blue: 0.08),
    ]

    /// Soft lamp light behind the message.
    static let overlayGlow = gold.opacity(0.09)

    /// Raised surface on the overlay (confirmation card).
    static let overlaySurface = Color(red: 0.13, green: 0.12, blue: 0.12)

    // MARK: - Accent

    static let gold = Color(red: 0.76, green: 0.65, blue: 0.42)
    static let goldLight = Color(red: 0.82, green: 0.72, blue: 0.52)

    /// Gold that keeps its contrast in both light and dark system appearances
    /// (popover, settings, notification).
    static let accent = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(srgbRed: 0.80, green: 0.69, blue: 0.47, alpha: 1)
            : NSColor(srgbRed: 0.58, green: 0.46, blue: 0.22, alpha: 1)
    })

    // MARK: - Text on dark overlay

    static let textPrimary = Color.white.opacity(0.92)
    static let textSecondary = Color.white.opacity(0.60)
    static let textTertiary = Color.white.opacity(0.35)

    // MARK: - Glass card

    static let cardBackground = Color.white.opacity(0.06)
    static let cardBorder = Color.white.opacity(0.10)

    // MARK: - Button

    static let buttonBackground = Color.white.opacity(0.06)
    static let buttonBackgroundHover = Color.white.opacity(0.11)
    static let buttonBorder = Color.white.opacity(0.14)

    // MARK: - Progress ring

    static let ringTrack = Color.white.opacity(0.08)
}
