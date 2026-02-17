import SwiftUI

struct MessageCardView: View {
    let message: MotivationalMessage

    var body: some View {
        VStack(spacing: 24) {
            Text(message.emoji)
                .font(.system(size: 64))

            Text(message.text)
                .font(.system(size: 36, weight: .medium))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(12)
                .padding(.horizontal, 60)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}
