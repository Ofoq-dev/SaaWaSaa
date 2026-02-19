import SwiftUI

struct TimerProgressView: View {
    let progress: Double
    let timeText: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.2), lineWidth: 5)
                .frame(width: 100, height: 100)

            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(
                    Color.white.opacity(0.8),
                    style: StrokeStyle(lineWidth: 5, lineCap: .round)
                )
                .frame(width: 100, height: 100)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.8), value: progress)

            Text(timeText)
                .font(.system(size: 22, weight: .light, design: .monospaced))
                .foregroundColor(.white)
        }
    }
}
