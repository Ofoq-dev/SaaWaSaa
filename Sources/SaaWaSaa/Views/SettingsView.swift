import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    private var colorScheme: ColorScheme {
        viewModel.darkMode ? .dark : .light
    }

    var body: some View {
        Form {
            Section("التوقيت") {
                Picker("فترة العمل", selection: $viewModel.breakIntervalMinutes) {
                    ForEach(Constants.availableIntervals, id: \.self) { minutes in
                        Text("\(minutes) دقيقة").tag(minutes)
                    }
                }

                Picker("مدة الاستراحة", selection: $viewModel.breakDurationMinutes) {
                    ForEach(Constants.availableDurations, id: \.self) { minutes in
                        Text("\(minutes) دقيقة").tag(minutes)
                    }
                }
            }

            Section("خيارات الاستراحة") {
                Toggle("السماح بالتخطي", isOn: $viewModel.allowSkip)
                Toggle("السماح بالتأجيل", isOn: $viewModel.allowSnooze)
                Toggle("العرض على جميع الشاشات", isOn: $viewModel.showOnAllScreens)
                Toggle("تنبيه صوتي", isOn: $viewModel.soundEnabled)
            }

            Section("المظهر") {
                Toggle("الوضع الليلي", isOn: $viewModel.darkMode)
            }

            Section("النظام") {
                Toggle("تشغيل عند بدء الجهاز", isOn: $viewModel.launchAtLogin)
            }

            Section {
                VStack(spacing: 4) {
                    Text("أفق — تقنية تخدم الإنسان المسلم")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Link("ofoq.dev", destination: URL(string: "https://ofoq.dev")!)
                        .font(.system(size: 12))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .formStyle(.grouped)
        .frame(width: 400, height: 440)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(colorScheme)
    }
}
