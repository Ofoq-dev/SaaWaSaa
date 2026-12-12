import SwiftUI

/// Overlay backdrop: the theme's gradient with a soft lamp-like glow behind the message.
struct GradientBackground: View {
    @Environment(\.overlayScale) private var scale
    @Environment(\.overlayPalette) private var palette

    var body: some View {
        ZStack {
            LinearGradient(
                colors: palette.gradient,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [palette.glow, .clear],
                center: UnitPoint(x: 0.5, y: 0.42),
                startRadius: 0,
                endRadius: 560 * scale
            )
        }
        .ignoresSafeArea()
    }
}
