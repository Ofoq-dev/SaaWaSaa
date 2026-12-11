import SwiftUI

struct OverlayView: View {
    @ObservedObject var viewModel: OverlayViewModel

    @StateObject private var buttonsVisible = ViewState(false)
    @StateObject private var showingEmergencyConfirm = ViewState(false)

    var body: some View {
        GeometryReader { geometry in
            let scale = OverlayScaling.scaleFactor(forScreenHeight: geometry.size.height)

            ZStack {
                GradientBackground()

                VStack(spacing: 32 * scale) {
                    Spacer()

                    MessageCardView(message: viewModel.message)

                    TimerProgressView(
                        progress: viewModel.progress,
                        timeText: viewModel.timeRemainingText
                    )

                    HStack(spacing: 16 * scale) {
                        if viewModel.allowSnooze {
                            Button(action: { viewModel.snooze() }) {
                                Text("تأجيل")
                                    .font(.system(size: 16 * scale, weight: .regular, design: .serif))
                                    .foregroundColor(Theme.textSecondary)
                                    .padding(.horizontal, 28 * scale)
                                    .padding(.vertical, 10 * scale)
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
                                    .font(.system(size: 16 * scale, weight: .regular, design: .serif))
                                    .foregroundColor(Theme.textSecondary)
                                    .padding(.horizontal, 28 * scale)
                                    .padding(.vertical, 10 * scale)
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
                    .opacity(buttonsVisible.value ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(0.8), value: buttonsVisible.value)
                    .onAppear { buttonsVisible.value = true }

                    Spacer()
                    Spacer()
                }

                // Emergency exit button — bottom-right corner (pinned via LTR override)
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        EmergencyExitButton(scale: scale) {
                            showingEmergencyConfirm.value = true
                        }
                        .opacity(buttonsVisible.value ? 0.7 : 0)
                        .animation(.easeOut(duration: 0.6).delay(1.4), value: buttonsVisible.value)
                        .padding(20 * scale)
                    }
                }
                .environment(\.layoutDirection, .leftToRight)

                // Confirmation overlay
                if showingEmergencyConfirm.value {
                    EmergencyConfirmationOverlay(
                        scale: scale,
                        onConfirm: {
                            showingEmergencyConfirm.value = false
                            viewModel.snooze()
                        },
                        onCancel: {
                            showingEmergencyConfirm.value = false
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
            .animation(.easeOut(duration: 0.25), value: showingEmergencyConfirm.value)
            .onChange(of: viewModel.progress) { newValue in
                if newValue == 0 { showingEmergencyConfirm.value = false }
            }
            .environment(\.overlayScale, scale)
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

// MARK: - Emergency Exit Button

private struct EmergencyExitButton: View {
    let scale: CGFloat
    let action: () -> Void
    @StateObject private var isHovered = ViewState(false)

    var body: some View {
        Button(action: action) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 13 * scale, weight: .light))
                .foregroundColor(Theme.textTertiary)
                .frame(width: 28 * scale, height: 28 * scale)
                .contentShape(Circle())
                .background(
                    Circle()
                        .fill(Theme.buttonBackground)
                        .overlay(Circle().stroke(Theme.buttonBorder, lineWidth: 0.5))
                )
                .scaleEffect(isHovered.value ? 1.15 : 1.0)
                .animation(.easeOut(duration: 0.15), value: isHovered.value)
        }
        .buttonStyle(.plain)
        .onHover { hovering in isHovered.value = hovering }
    }
}

// MARK: - Emergency Confirmation Overlay

private struct EmergencyConfirmationOverlay: View {
    let scale: CGFloat
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 24 * scale) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 28 * scale, weight: .light))
                    .foregroundColor(Theme.gold.opacity(0.8))

                VStack(spacing: 10 * scale) {
                    Text("حالة طارئة؟")
                        .font(.system(size: 22 * scale, weight: .regular, design: .serif))
                        .foregroundColor(Theme.textPrimary)

                    Text("سيتم تأجيل الاستراحة \(Constants.snoozeDurationMinutes) دقائق.")
                        .font(.system(size: 15 * scale, weight: .regular, design: .serif))
                        .foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 12 * scale) {
                    Button(action: onCancel) {
                        Text("إلغاء")
                            .font(.system(size: 15 * scale, weight: .regular, design: .serif))
                            .foregroundColor(Theme.textSecondary)
                            .padding(.horizontal, 24 * scale)
                            .padding(.vertical, 10 * scale)
                            .background(
                                Capsule()
                                    .fill(Theme.buttonBackground)
                                    .overlay(Capsule().stroke(Theme.buttonBorder, lineWidth: 0.5))
                            )
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.escape, modifiers: [])

                    Button(action: onConfirm) {
                        Text("تأجيل الآن")
                            .font(.system(size: 15 * scale, weight: .medium, design: .serif))
                            .foregroundColor(Theme.gold)
                            .padding(.horizontal, 24 * scale)
                            .padding(.vertical, 10 * scale)
                            .background(
                                Capsule()
                                    .fill(Theme.gold.opacity(0.12))
                                    .overlay(Capsule().stroke(Theme.gold.opacity(0.35), lineWidth: 0.5))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(40 * scale)
            .background(
                RoundedRectangle(cornerRadius: 20 * scale)
                    .fill(Color(red: 0.12, green: 0.12, blue: 0.18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20 * scale)
                            .stroke(Theme.cardBorder, lineWidth: 0.5)
                    )
            )
        }
    }
}
