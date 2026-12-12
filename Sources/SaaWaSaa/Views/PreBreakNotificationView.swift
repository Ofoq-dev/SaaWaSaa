import SwiftUI

struct PreBreakNotificationView: View {
    var onDismiss: () -> Void = {}

    private var minutesUntilBreak: Int {
        Int(Constants.preBreakWarningSeconds / 60)
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 20))
                .foregroundColor(Theme.accent)

            VStack(alignment: .leading, spacing: 2) {
                Text("ساعة وساعة")
                    .font(.system(size: 13, weight: .semibold))
                Text("الاستراحة بعد \(minutesUntilBreak) دقائق")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            Spacer(minLength: 0)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
                    .frame(width: 20, height: 20)
                    .background(.quaternary)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .help("إغلاق")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .environment(\.layoutDirection, .rightToLeft)
    }
}
