import SwiftUI

struct MessageCardView: View {
    let message: MotivationalMessage

    @Environment(\.overlayScale) private var scale
    @Environment(\.overlayPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var isVisible = ViewState(false)

    var body: some View {
        VStack(spacing: 22 * scale) {
            Text(message.emoji)
                .font(.system(size: 40 * scale))

            Rectangle()
                .fill(palette.accent.opacity(0.45))
                .frame(width: 36 * scale, height: 1)

            Text(message.text)
                .font(.custom(Theme.messageFont, size: 34 * scale))
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(14 * scale)
                .frame(maxWidth: 820 * scale)
                .fixedSize(horizontal: false, vertical: true)
                .environment(\.layoutDirection, .rightToLeft)

            if let source = message.source {
                Text(source)
                    .font(.custom(Theme.messageFont, size: 17 * scale))
                    .foregroundColor(palette.accent.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .environment(\.layoutDirection, .rightToLeft)
                    .padding(.top, -6 * scale)
            }
        }
        .padding(.horizontal, 60 * scale)
        .opacity(isVisible.value ? 1 : 0)
        .scaleEffect(isVisible.value || reduceMotion ? 1 : 0.96)
        .animation(.easeOut(duration: 1.0).delay(0.3), value: isVisible.value)
        .onAppear { isVisible.value = true }
    }
}
