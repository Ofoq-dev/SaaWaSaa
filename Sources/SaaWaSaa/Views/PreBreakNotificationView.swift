import SwiftUI

struct PreBreakNotificationView: View {
    var onDismiss: () -> Void = {}

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.secondary)
                    .frame(width: 20, height: 20)
                    .background(.quaternary)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 24))
                .foregroundColor(.secondary)

            VStack(alignment: .trailing, spacing: 2) {
                Text("ساعة وساعة")
                    .font(.system(size: 13, weight: .semibold))
                Text("الاستراحة بعد ٥ دقائق")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .environment(\.layoutDirection, .rightToLeft)
    }
}
