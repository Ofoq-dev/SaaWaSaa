import SwiftUI

struct MessageCardView: View {
    let message: MotivationalMessage

    @Environment(\.overlayScale) private var scale
    @State private var isVisible = false

    var body: some View {
        VStack(spacing: 20 * scale) {
            Text(message.emoji)
                .font(.system(size: 40 * scale))

            Rectangle()
                .fill(Theme.gold.opacity(0.2))
                .frame(width: 40 * scale, height: 0.5)

            Text(message.text)
                .font(.custom("Damascus", size: 34 * scale))
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(14 * scale)
                .padding(.horizontal, 80 * scale)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .padding(.horizontal, 60 * scale)
        .opacity(isVisible ? 1 : 0)
        .scaleEffect(isVisible ? 1 : 0.96)
        .animation(.easeOut(duration: 1.0).delay(0.3), value: isVisible)
        .onAppear { isVisible = true }
    }
}
