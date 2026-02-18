import SwiftUI

struct MenuBarView: View {
    @ObservedObject var viewModel: BreakTimerViewModel

    var body: some View {
        VStack(spacing: 16) {
            // Header
            Text("ساعة وساعة")
                .font(.system(size: 18, weight: .semibold))

            Divider()

            // Timer display with progress ring
            VStack(spacing: 8) {
                Text("الاستراحة القادمة")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)

                ZStack {
                    Circle()
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 5)

                    Circle()
                        .trim(from: 0, to: CGFloat(viewModel.progress))
                        .stroke(
                            Color.accentColor,
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))

                    Text(viewModel.timeRemainingText)
                        .font(.system(size: 28, weight: .medium, design: .monospaced))
                        .foregroundColor(.primary)
                }
                .frame(width: 100, height: 100)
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
        .onAppear { viewModel.popoverDidShow() }
        .onDisappear { viewModel.popoverDidClose() }
    }
}
