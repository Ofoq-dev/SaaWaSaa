import SwiftUI

struct MenuBarView: View {
    @ObservedObject var viewModel: BreakTimerViewModel

    var body: some View {
        VStack(spacing: 12) {
            Text("ساعة وساعة")
                .font(.custom(Theme.wordmarkFont, size: 30))
                .foregroundColor(.primary)

            VStack(spacing: 8) {
                Text(viewModel.isPaused ? "متوقف مؤقتاً" : "الاستراحة القادمة")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)

                ZStack {
                    ProgressRing(
                        progress: viewModel.progress,
                        lineWidth: 3,
                        tint: Theme.accent.opacity(viewModel.isPaused ? 0.4 : 1),
                        track: Color.secondary.opacity(0.14)
                    )

                    Text(viewModel.timeRemainingText)
                        .font(.system(size: 26, weight: .light).monospacedDigit())
                        .foregroundColor(viewModel.isPaused ? .secondary : .primary)
                        .environment(\.layoutDirection, .leftToRight)
                }
                .frame(width: 96, height: 96)
            }
            .padding(.bottom, 4)

            HairlineDivider()

            VStack(spacing: 2) {
                if viewModel.isRunning {
                    PopoverButton(
                        title: viewModel.isPaused ? "استئناف" : "إيقاف مؤقت",
                        icon: viewModel.isPaused ? "play.fill" : "pause.fill",
                        action: { viewModel.togglePause() }
                    )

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

            HairlineDivider()

            VStack(spacing: 2) {
                if let version = viewModel.availableUpdate {
                    PopoverButton(
                        title: viewModel.isInstallingUpdate ? "جارٍ التحديث…" : "تحديث متوفر (\(version))",
                        icon: "arrow.down.circle",
                        action: { viewModel.installUpdate() }
                    )
                    .disabled(viewModel.isInstallingUpdate)
                }

                PopoverButton(
                    title: "الإعدادات",
                    icon: "gearshape",
                    action: { viewModel.openSettings() }
                )

                PopoverButton(
                    title: "إنهاء",
                    icon: "power",
                    action: { viewModel.quit() },
                    isDestructive: true
                )
            }
        }
        .padding(12)
        .frame(width: 260)
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { viewModel.popoverDidShow() }
        .onDisappear { viewModel.popoverDidClose() }
    }
}

private struct HairlineDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.secondary.opacity(0.18))
            .frame(height: 0.5)
            .padding(.horizontal, 6)
    }
}
