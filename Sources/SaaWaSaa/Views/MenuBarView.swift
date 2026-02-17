import SwiftUI

struct MenuBarView: View {
    @ObservedObject var viewModel: BreakTimerViewModel

    var body: some View {
        VStack(spacing: 16) {
            // Header
            Text("ساعة وساعة")
                .font(.system(size: 18, weight: .semibold))

            Divider()

            // Timer display
            VStack(spacing: 8) {
                Text("الاستراحة القادمة")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)

                Text(viewModel.timeRemainingText)
                    .font(.system(size: 36, weight: .medium, design: .monospaced))
                    .foregroundColor(.primary)
            }

            Divider()

            // Controls
            VStack(spacing: 8) {
                if viewModel.isRunning {
                    Button(action: { viewModel.togglePause() }) {
                        Label(
                            viewModel.isPaused ? "استئناف" : "إيقاف مؤقت",
                            systemImage: viewModel.isPaused ? "play.fill" : "pause.fill"
                        )
                        .frame(maxWidth: .infinity)
                    }
                }

                Button(action: { viewModel.triggerBreakNow() }) {
                    Label("استراحة الآن", systemImage: "cup.and.saucer.fill")
                        .frame(maxWidth: .infinity)
                }

                Divider()

                Button(action: { viewModel.openSettings() }) {
                    Label("الإعدادات", systemImage: "gear")
                        .frame(maxWidth: .infinity)
                }

                Button(action: { viewModel.quit() }) {
                    Label("إنهاء", systemImage: "xmark.circle")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(16)
        .frame(width: 280)
        .environment(\.layoutDirection, .rightToLeft)
    }
}
