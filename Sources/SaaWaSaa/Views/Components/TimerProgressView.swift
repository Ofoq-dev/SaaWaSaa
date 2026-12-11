import SwiftUI

struct TimerProgressView: View {
    let progress: Double
    let timeText: String

    @Environment(\.overlayScale) private var scale

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.2), lineWidth: 5 * scale)
                .frame(width: 100 * scale, height: 100 * scale)

            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(
                    Color.white.opacity(0.8),
                    style: StrokeStyle(lineWidth: 5 * scale, lineCap: .round)
                )
                .frame(width: 100 * scale, height: 100 * scale)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.8), value: progress)

            Text(timeText)
                .font(.system(size: 22 * scale, weight: .light, design: .monospaced))
                .foregroundColor(.white)
        }
    }
}
