import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    private var colorScheme: ColorScheme {
        viewModel.darkMode ? .dark : .light
    }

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
            ToggleRow(title: "السماح بالتأجيل", description: "تأجيل الاستراحة ٥ دقائق", isOn: $viewModel.allowSnooze)
            ToggleRow(title: "العرض على جميع الشاشات", description: "إظهار الاستراحة على كل الشاشات المتصلة", isOn: $viewModel.showOnAllScreens)
            ToggleRow(title: "تنبيه صوتي", description: "تشغيل صوت عند بدء الاستراحة", isOn: $viewModel.soundEnabled)

            SectionDivider()

            // MARK: - النظام

            SectionHeader("النظام")

            ToggleRow(title: "الوضع الليلي", description: "تغيير مظهر القائمة والإعدادات", isOn: $viewModel.darkMode)
            ToggleRow(title: "تشغيل عند بدء الجهاز", description: "فتح التطبيق تلقائياً عند تسجيل الدخول", isOn: $viewModel.launchAtLogin)

            Spacer()

            // MARK: - Footer

            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    Rectangle()
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 20, height: 0.5)
                    Circle()
                        .fill(Color.secondary.opacity(0.3))
                        .frame(width: 3, height: 3)
                    Rectangle()
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 20, height: 0.5)
                }

                Text("أفق — تقنية تخدم الإنسان المسلم")
                    .font(.system(size: 11, weight: .regular, design: .serif))
                    .foregroundColor(.secondary)
                Link("ofoq.dev", destination: URL(string: "https://ofoq.dev")!)
                    .font(.system(size: 11))
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 36)
        .frame(width: 400, height: 540)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(colorScheme)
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
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(.secondary)
            .textCase(.uppercase)
            .padding(.top, 16)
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

private struct ToggleRow: View {
    let title: String
    let description: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Text(description)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 5)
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
