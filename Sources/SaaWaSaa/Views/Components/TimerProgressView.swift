import SwiftUI

struct TimerProgressView: View {
    let progress: Double
    let timeText: String

    @Environment(\.overlayScale) private var scale
    @Environment(\.overlayPalette) private var palette

    var body: some View {
        ZStack {
            ProgressRing(
                progress: progress,
                lineWidth: 2.5 * scale,
                tint: palette.accent,
                track: Theme.ringTrack
            )
            .animation(.easeInOut(duration: 0.8), value: progress)

            Text(timeText)
                .font(.system(size: 24 * scale, weight: .light).monospacedDigit())
                .foregroundColor(Theme.textPrimary)
                .environment(\.layoutDirection, .leftToRight)
        }
        .frame(width: 112 * scale, height: 112 * scale)
    }
}
