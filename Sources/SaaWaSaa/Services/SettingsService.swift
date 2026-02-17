import Foundation
import Combine
import ServiceManagement

final class SettingsService: ObservableObject {
    @Published private(set) var configuration: BreakConfiguration

    private let defaults = UserDefaults.standard
    private let key = Constants.UserDefaultsKeys.breakConfiguration

    init() {
        if let data = UserDefaults.standard.data(forKey: Constants.UserDefaultsKeys.breakConfiguration),
           let config = try? JSONDecoder().decode(BreakConfiguration.self, from: data) {
            self.configuration = config
        } else {
            self.configuration = .default
        }
    }

    func update(_ configuration: BreakConfiguration) {
        let oldConfig = self.configuration
        self.configuration = configuration
        save()

        if oldConfig.launchAtLogin != configuration.launchAtLogin {
            updateLaunchAtLogin(configuration.launchAtLogin)
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(configuration) {
            defaults.set(data, forKey: key)
        }
    }

    private func updateLaunchAtLogin(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to update launch at login: \(error)")
            }
        }
    }
}
