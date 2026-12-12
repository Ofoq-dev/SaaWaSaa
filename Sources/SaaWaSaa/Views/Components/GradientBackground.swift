import SwiftUI

/// Overlay backdrop: warm charcoal with a soft lamp-like glow behind the message.
struct GradientBackground: View {
    @Environment(\.overlayScale) private var scale

    var body: some View {
        ZStack {
            LinearGradient(
                colors: Theme.overlayGradient,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [Theme.overlayGlow, .clear],
                center: UnitPoint(x: 0.5, y: 0.42),
                startRadius: 0,
                endRadius: 560 * scale
            )
        }
        .ignoresSafeArea()
    }
}
