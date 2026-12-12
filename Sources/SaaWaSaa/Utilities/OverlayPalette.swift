import SwiftUI

/// Colours of the break overlay for one `OverlayTheme`.
/// Keep in sync with the `body[data-theme]` rules in `desktop/ui/overlay.css`.
struct OverlayPalette {
    let gradient: [Color]
    /// Ring, source line, prominent button.
    let accent: Color
    let accentLight: Color
    /// Raised surface (confirmation card).
    let surface: Color

    /// Soft lamp light behind the message.
    var glow: Color { accent.opacity(0.09) }
}

extension OverlayTheme {
    var palette: OverlayPalette {
        switch self {
        case .charcoal:
            return OverlayPalette(
                gradient: [rgb(0.08, 0.07, 0.09), rgb(0.10, 0.09, 0.11), rgb(0.07, 0.07, 0.08), rgb(0.09, 0.08, 0.08)],
                accent: Self.gold,
                accentLight: Self.goldLight,
                surface: rgb(0.13, 0.12, 0.12)
            )
        case .navy:
            return OverlayPalette(
                gradient: [rgb(0.05, 0.05, 0.20), rgb(0.10, 0.05, 0.30), rgb(0.00, 0.15, 0.25), rgb(0.08, 0.08, 0.25)],
                accent: Self.gold,
                accentLight: Self.goldLight,
                surface: rgb(0.09, 0.09, 0.24)
            )
        case .forest:
            return OverlayPalette(
                gradient: [rgb(0.06, 0.10, 0.08), rgb(0.07, 0.12, 0.10), rgb(0.04, 0.09, 0.08), rgb(0.07, 0.10, 0.08)],
                accent: rgb(0.70, 0.77, 0.58),
                accentLight: rgb(0.78, 0.84, 0.67),
                surface: rgb(0.10, 0.16, 0.13)
            )
        case .teal:
            return OverlayPalette(
                gradient: [rgb(0.04, 0.10, 0.13), rgb(0.05, 0.13, 0.16), rgb(0.03, 0.09, 0.11), rgb(0.05, 0.11, 0.13)],
                accent: rgb(0.53, 0.78, 0.77),
                accentLight: rgb(0.64, 0.85, 0.83),
                surface: rgb(0.08, 0.16, 0.19)
            )
        case .plum:
            return OverlayPalette(
                gradient: [rgb(0.10, 0.07, 0.13), rgb(0.13, 0.09, 0.16), rgb(0.08, 0.06, 0.11), rgb(0.11, 0.07, 0.12)],
                accent: rgb(0.78, 0.68, 0.85),
                accentLight: rgb(0.85, 0.77, 0.90),
                surface: rgb(0.16, 0.12, 0.19)
            )
        }
    }

    private static let gold = rgb(0.76, 0.65, 0.42)
    private static let goldLight = rgb(0.82, 0.72, 0.52)
}

private func rgb(_ red: Double, _ green: Double, _ blue: Double) -> Color {
    Color(red: red, green: green, blue: blue)
}

private struct OverlayPaletteKey: EnvironmentKey {
    static let defaultValue = OverlayTheme.default.palette
}

extension EnvironmentValues {
    var overlayPalette: OverlayPalette {
        get { self[OverlayPaletteKey.self] }
        set { self[OverlayPaletteKey.self] = newValue }
    }
}
