import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // MARK: - التوقيت

            SectionHeader("التوقيت")

            SettingsRow(title: "فترة العمل", description: "مدة التركيز") {
                Picker("", selection: $viewModel.breakIntervalMinutes) {
                    ForEach(Constants.availableIntervals, id: \.self) { minutes in
                        Text("\(minutes) دقيقة").tag(minutes)
                    }
                }
                .labelsHidden()
            }

            SettingsRow(title: "مدة الاستراحة", description: "مدة شاشة الاستراحة") {
                Picker("", selection: $viewModel.breakDurationMinutes) {
                    ForEach(Constants.availableDurations, id: \.self) { minutes in
                        Text("\(minutes) دقيقة").tag(minutes)
                    }
                }
                .labelsHidden()
            }

            SectionDivider()

            // MARK: - خيارات الاستراحة

            SectionHeader("خيارات الاستراحة")

            ToggleRow(title: "السماح بالتخطي", description: "إمكانية تخطي الاستراحة", isOn: $viewModel.allowSkip)
            ToggleRow(title: "السماح بالتأجيل", description: "تأجيل الاستراحة \(Constants.snoozeDurationMinutes) دقائق", isOn: $viewModel.allowSnooze)
            ToggleRow(title: "العرض على جميع الشاشات", description: "إظهار الاستراحة على كل الشاشات المتصلة", isOn: $viewModel.showOnAllScreens)
            ToggleRow(title: "تنبيه صوتي", description: "تشغيل صوت عند بدء الاستراحة", isOn: $viewModel.soundEnabled)
            ToggleRow(title: "تنبيه مسبق", description: "إشعار قبل الاستراحة بـ\(Int(Constants.preBreakWarningSeconds / 60)) دقائق", isOn: $viewModel.notificationEnabled)

            SectionDivider()

            // MARK: - المظهر

            SectionHeader("المظهر")

            SettingsRow(title: "لون شاشة الاستراحة", description: viewModel.overlayTheme.displayName) {
                HStack(spacing: 8) {
                    ForEach(OverlayTheme.allCases) { theme in
                        ThemeSwatch(theme: theme, isSelected: viewModel.overlayTheme == theme) {
                            viewModel.overlayTheme = theme
                        }
                    }
                }
            }

            SectionDivider()

            // MARK: - النظام

            SectionHeader("النظام")

            ToggleRow(title: "تشغيل عند بدء الجهاز", description: "فتح التطبيق تلقائياً عند تسجيل الدخول", isOn: $viewModel.launchAtLogin)

            Spacer()

            // MARK: - Footer

            VStack(spacing: 4) {
                Text("أفق — تقنية تخدم الإنسان المسلم")
                    .font(.system(size: 11, weight: .regular, design: .serif))
                    .foregroundColor(.secondary)
                Link("ofoq.dev", destination: URL(string: "https://ofoq.dev")!)
                    .font(.system(size: 11))
                    .foregroundColor(Theme.accent)
                Text("الإصدار \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 36)
        .frame(width: 400, height: 610)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - Components

private struct SectionHeader: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(.secondary)
            .padding(.top, 18)
            .padding(.bottom, 8)
    }
}

private struct SectionDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.secondary.opacity(0.25))
            .frame(height: 0.5)
            .padding(.top, 12)
    }
}

/// A round preview of an overlay theme: its gradient with a dot of its accent colour.
private struct ThemeSwatch: View {
    let theme: OverlayTheme
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let palette = theme.palette
        Button(action: action) {
            Circle()
                .fill(LinearGradient(colors: palette.gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(Circle().fill(palette.accent).frame(width: 7, height: 7))
                .overlay(Circle().stroke(Color.primary.opacity(0.15), lineWidth: 0.5))
                .frame(width: 22, height: 22)
                .padding(3)
                .overlay(Circle().stroke(Theme.accent, lineWidth: isSelected ? 2 : 0))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(theme.displayName)
        .accessibilityLabel(theme.displayName)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ToggleRow: View {
    let title: String
    let description: String
    @Binding var isOn: Bool

    var body: some View {
        SettingsRow(title: title, description: description) {
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(Theme.accent)
        }
    }
}

private struct SettingsRow<Content: View>: View {
    let title: String
    let description: String
    @ViewBuilder let content: Content

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Text(description)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            Spacer(minLength: 20)
            content
                .fixedSize()
        }
        .padding(.vertical, 5)
    }
}
