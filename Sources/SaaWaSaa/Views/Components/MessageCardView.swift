import SwiftUI

struct MessageCardView: View {
    let message: MotivationalMessage

    @State private var isVisible = false

    var body: some View {
        VStack(spacing: 20) {
            Text(message.emoji)
                .font(.system(size: 40))

            Rectangle()
                .fill(Theme.gold.opacity(0.2))
                .frame(width: 40, height: 0.5)

            Text(message.text)
                .font(.system(size: 32, weight: .regular, design: .serif))
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(14)
                .padding(.horizontal, 80)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .padding(.horizontal, 60)
        .opacity(isVisible ? 1 : 0)
        .scaleEffect(isVisible ? 1 : 0.96)
        .animation(.easeOut(duration: 1.0).delay(0.3), value: isVisible)
        .onAppear { isVisible = true }
    }
}
