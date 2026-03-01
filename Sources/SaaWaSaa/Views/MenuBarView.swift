import SwiftUI

struct MenuBarView: View {
    @ObservedObject var viewModel: BreakTimerViewModel

    var body: some View {
        VStack(spacing: 14) {
            Text("ساعة وساعة")
                .font(.system(size: 16, weight: .semibold, design: .serif))
                .foregroundColor(.primary)

            Rectangle()
                .fill(Color.secondary.opacity(0.2))
                .frame(height: 0.5)
                .padding(.horizontal, 8)

            VStack(spacing: 6) {
                Text("الاستراحة القادمة")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)

                ZStack {
                    Circle()
                        .stroke(Color.secondary.opacity(0.12), lineWidth: 3)

                    Circle()
                        .trim(from: 0, to: CGFloat(viewModel.progress))
                        .stroke(
                            Color.accentColor,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))

                    Text(viewModel.timeRemainingText)
                        .font(.system(size: 26, weight: .light, design: .monospaced))
                        .foregroundColor(.primary)
                }
                .frame(width: 90, height: 90)
            }

            Rectangle()
                .fill(Color.secondary.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 8)

            VStack(spacing: 4) {
                if viewModel.isRunning {
                    PopoverButton(
                        title: viewModel.isPaused ? "استئناف" : "إيقاف مؤقت",
                        icon: viewModel.isPaused ? "play.fill" : "pause.fill",
                        action: { viewModel.togglePause() }
                    )
                }

                if viewModel.isRunning {
                    PopoverButton(
                        title: "بدء من جديد",
                        icon: "arrow.counterclockwise",
                        action: { viewModel.restartTimer() }
                    )
                }

                PopoverButton(
                    title: "استراحة الآن",
                    icon: "cup.and.saucer.fill",
                    action: { viewModel.triggerBreakNow() }
                )
            }

            Rectangle()
                .fill(Color.secondary.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 8)

            VStack(spacing: 4) {
                PopoverButton(
                    title: "الإعدادات",
                    icon: "gear",
                    action: { viewModel.openSettings() }
                )

                PopoverButton(
                    title: "إنهاء",
                    icon: "xmark.circle",
                    action: { viewModel.quit() },
                    isDestructive: true
                )
            }
        }
        .padding(14)
        .frame(width: 260)
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { viewModel.popoverDidShow() }
        .onDisappear { viewModel.popoverDidClose() }
    }
}
