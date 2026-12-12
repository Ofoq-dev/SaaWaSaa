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

                VStack(spacing: 36 * scale) {
                    Spacer()

                    MessageCardView(message: viewModel.message)

                    TimerProgressView(
                        progress: viewModel.progress,
                        timeText: viewModel.timeRemainingText
                    )

                    HStack(spacing: 14 * scale) {
                        if viewModel.allowSnooze {
                            Button("تأجيل") { viewModel.snooze() }
                                .buttonStyle(OverlayPillButtonStyle())
                        }

                        if viewModel.allowSkip {
                            Button("تخطي") { viewModel.skip() }
                                .buttonStyle(OverlayPillButtonStyle())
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
            .environment(\.overlayPalette, viewModel.theme.palette)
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
                .foregroundColor(isHovered.value ? Theme.textSecondary : Theme.textTertiary)
                .frame(width: 28 * scale, height: 28 * scale)
                .contentShape(Circle())
                .background(
                    Circle()
                        .fill(Theme.buttonBackground)
                        .overlay(Circle().stroke(Theme.buttonBorder, lineWidth: 0.5))
                )
                .animation(.easeOut(duration: 0.15), value: isHovered.value)
        }
        .buttonStyle(.plain)
        .help("حالة طارئة")
        .onHover { hovering in isHovered.value = hovering }
    }
}

// MARK: - Emergency Confirmation Overlay

private struct EmergencyConfirmationOverlay: View {
    let scale: CGFloat
    let onConfirm: () -> Void
    let onCancel: () -> Void

    @Environment(\.overlayPalette) private var palette

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()

            VStack(spacing: 24 * scale) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 26 * scale, weight: .light))
                    .foregroundColor(palette.accent)

                VStack(spacing: 10 * scale) {
                    Text("حالة طارئة؟")
                        .font(.custom(Theme.messageFont, size: 22 * scale))
                        .foregroundColor(Theme.textPrimary)

                    Text("سيتم تأجيل الاستراحة \(Constants.snoozeDurationMinutes) دقائق.")
                        .font(.custom(Theme.messageFont, size: 15 * scale))
                        .foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 12 * scale) {
                    Button("إلغاء", action: onCancel)
                        .buttonStyle(OverlayPillButtonStyle())
                        .keyboardShortcut(.escape, modifiers: [])

                    Button("تأجيل الآن", action: onConfirm)
                        .buttonStyle(OverlayPillButtonStyle(prominent: true))
                }
            }
            .padding(40 * scale)
            .background(
                RoundedRectangle(cornerRadius: 20 * scale)
                    .fill(palette.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20 * scale)
                            .stroke(Theme.cardBorder, lineWidth: 0.5)
                    )
            )
        }
    }
}
