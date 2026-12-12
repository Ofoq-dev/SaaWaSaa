import AppKit
import SwiftUI

enum Theme {
    // MARK: - Typography

    /// Calligraphic wordmark for "ساعة وساعة"; ships with macOS.
    static let wordmarkFont = "DiwanThuluth"
    /// Reading face for break messages and overlay controls.
    static let messageFont = "Damascus"

    // Overlay gradient and accent colours depend on the chosen theme: see `OverlayPalette`.

    // MARK: - Accent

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
