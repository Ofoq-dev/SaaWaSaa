import SwiftUI

/// Capsule button used on the break overlay.
/// `prominent` marks the action the screen is asking for (theme accent).
struct OverlayPillButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        PillBody(configuration: configuration, prominent: prominent)
    }

    private struct PillBody: View {
        let configuration: ButtonStyleConfiguration
        let prominent: Bool

        @Environment(\.overlayScale) private var scale
        @Environment(\.overlayPalette) private var palette
        @StateObject private var isHovered = ViewState(false)

        var body: some View {
            configuration.label
                .font(.custom(Theme.messageFont, size: 15 * scale))
                .foregroundColor(foreground)
                .padding(.horizontal, 28 * scale)
                .padding(.vertical, 10 * scale)
                .background(
                    Capsule()
                        .fill(fill)
                        .overlay(Capsule().stroke(stroke, lineWidth: 0.5))
                )
                .contentShape(Capsule())
                .opacity(configuration.isPressed ? 0.7 : 1)
                .animation(.easeOut(duration: 0.15), value: isHovered.value)
                .onHover { isHovered.value = $0 }
        }

        private var foreground: Color {
            if prominent { return isHovered.value ? palette.accentLight : palette.accent }
            return isHovered.value ? Theme.textPrimary : Theme.textSecondary
        }

        private var fill: Color {
            if prominent { return palette.accent.opacity(isHovered.value ? 0.18 : 0.12) }
            return isHovered.value ? Theme.buttonBackgroundHover : Theme.buttonBackground
        }

        private var stroke: Color {
            prominent ? palette.accent.opacity(0.35) : Theme.buttonBorder
        }
    }
}
