import SwiftUI

struct OverlayView: View {
    @ObservedObject var viewModel: OverlayViewModel

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: 40) {
                Spacer()

                MessageCardView(message: viewModel.message)

                TimerProgressView(
                    progress: viewModel.progress,
                    timeText: viewModel.timeRemainingText
                )

                HStack(spacing: 20) {
                    if viewModel.allowSnooze {
                        Button(action: { viewModel.snooze() }) {
                            Text("تأجيل")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 32)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.15))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }

                    if viewModel.allowSkip {
                        Button(action: { viewModel.skip() }) {
                            Text("تخطي")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 32)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.15))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer()
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
