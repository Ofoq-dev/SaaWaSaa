import SwiftUI

/// Menu-style row in the popover: icon column, then label, aligned to the leading edge.
struct PopoverButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    var isDestructive: Bool = false

    @StateObject private var isHovered = ViewState(false)

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
                    .frame(width: 18)

                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(isDestructive ? .secondary : .primary)

                Spacer(minLength: 0)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isHovered.value ? Color.primary.opacity(0.07) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered.value = hovering
        }
    }
}
