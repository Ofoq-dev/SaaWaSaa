import SwiftUI

struct OverlayView: View {
    @ObservedObject var viewModel: OverlayViewModel

    @State private var buttonsVisible = false

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: 32) {
                Spacer()
                Spacer()

                MessageCardView(message: viewModel.message)

                TimerProgressView(
                    progress: viewModel.progress,
                    timeText: viewModel.timeRemainingText
                )

                HStack(spacing: 16) {
                    if viewModel.allowSnooze {
                        Button(action: { viewModel.snooze() }) {
                            Text("تأجيل")
                                .font(.system(size: 16, weight: .regular, design: .serif))
                                .foregroundColor(Theme.textSecondary)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(Theme.buttonBackground)
                                        .overlay(
                                            Capsule()
                                                .stroke(Theme.buttonBorder, lineWidth: 0.5)
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }

                    if viewModel.allowSkip {
                        Button(action: { viewModel.skip() }) {
                            Text("تخطي")
                                .font(.system(size: 16, weight: .regular, design: .serif))
                                .foregroundColor(Theme.textSecondary)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(Theme.buttonBackground)
                                        .overlay(
                                            Capsule()
                                                .stroke(Theme.buttonBorder, lineWidth: 0.5)
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .opacity(buttonsVisible ? 1 : 0)
                .animation(.easeOut(duration: 0.6).delay(0.8), value: buttonsVisible)
                .onAppear { buttonsVisible = true }

                Spacer()
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
