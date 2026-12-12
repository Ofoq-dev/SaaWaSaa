import SwiftUI

/// Circular progress that always starts at 12 o'clock and runs clockwise.
///
/// Forced to left-to-right: under the app's RTL environment `rotationEffect`
/// is mirrored, which moved the start of the arc to 6 o'clock.
struct ProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat
    let tint: Color
    let track: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}
