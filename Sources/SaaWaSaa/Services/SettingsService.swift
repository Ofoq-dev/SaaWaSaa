import Foundation
import Combine

final class SettingsService: ObservableObject {
    @Published private(set) var configuration: BreakConfiguration

    private let defaults: UserDefaults
    private let loginItems: LoginItemService
    private let key = Constants.UserDefaultsKeys.breakConfiguration

    init(defaults: UserDefaults = .standard, loginItems: LoginItemService = SystemLoginItemService()) {
        self.defaults = defaults
        self.loginItems = loginItems

        if let data = defaults.data(forKey: key),
           let config = try? JSONDecoder().decode(BreakConfiguration.self, from: data) {
            self.configuration = config
        } else {
            self.configuration = .default
        }

        syncLaunchAtLogin()
    }

    func update(_ configuration: BreakConfiguration) {
        var newConfig = configuration

        if newConfig.launchAtLogin != self.configuration.launchAtLogin {
            setLaunchAtLogin(newConfig.launchAtLogin)
            // The system status is the source of truth: it stays unchanged if the call failed.
            newConfig.launchAtLogin = loginItems.isEnabled
        }

        self.configuration = newConfig
        save()
    }

    /// Re-reads the real launch-at-login status, which the user can also change in System Settings.
    func syncLaunchAtLogin() {
        let enabled = loginItems.isEnabled
        guard configuration.launchAtLogin != enabled else { return }
        configuration.launchAtLogin = enabled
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

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try loginItems.register()
            } else {
                try loginItems.unregister()
            }
        } catch {
            print("Failed to update launch at login: \(error)")
        }
    }
}
