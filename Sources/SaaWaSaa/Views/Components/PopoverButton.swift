import SwiftUI

struct PopoverButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    var isDestructive: Bool = false

    @StateObject private var isHovered = ViewState(false)

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(isDestructive ? .secondary : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isHovered.value ? Color.primary.opacity(0.06) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered.value = hovering
        }
    }
}
