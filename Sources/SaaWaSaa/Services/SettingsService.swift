import Foundation
import Combine
import ServiceManagement

final class SettingsService: ObservableObject {
    @Published private(set) var configuration: BreakConfiguration

    private let defaults = UserDefaults.standard
    private let key = Constants.UserDefaultsKeys.breakConfiguration

    init() {
        if let data = defaults.data(forKey: key),
           let config = try? JSONDecoder().decode(BreakConfiguration.self, from: data) {
            self.configuration = config
        } else {
            self.configuration = .default
        }

        let registered = SMAppService.mainApp.status == .enabled
        if configuration.launchAtLogin != registered {
            configuration.launchAtLogin = registered
            save()
        }
    }

    func update(_ configuration: BreakConfiguration) {
        let oldConfig = self.configuration
        self.configuration = configuration

        if oldConfig.launchAtLogin != configuration.launchAtLogin {
            if !updateLaunchAtLogin(configuration.launchAtLogin) {
                self.configuration.launchAtLogin = oldConfig.launchAtLogin
            }
        }
        save()
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(configuration)
            defaults.set(data, forKey: key)
        } catch {
            print("Failed to save configuration: \(error)")
        }
    }

    private func updateLaunchAtLogin(_ enabled: Bool) -> Bool {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            return true
        } catch {
            print("Failed to update launch at login: \(error)")
            return false
        }
    }
}
