import Foundation
import Combine

final class SettingsViewModel: ObservableObject {
    @Published var breakIntervalMinutes: Int
    @Published var breakDurationMinutes: Int
    @Published var allowSkip: Bool
    @Published var allowSnooze: Bool
    @Published var showOnAllScreens: Bool
    @Published var launchAtLogin: Bool
    @Published var soundEnabled: Bool
    @Published var notificationEnabled: Bool
    @Published var overlayTheme: OverlayTheme

    private let settingsService: SettingsService
    private var cancellables = Set<AnyCancellable>()

    init(settingsService: SettingsService) {
        self.settingsService = settingsService

        let config = settingsService.configuration
        self.breakIntervalMinutes = config.breakIntervalMinutes
        self.breakDurationMinutes = config.breakDurationMinutes
        self.allowSkip = config.allowSkip
        self.allowSnooze = config.allowSnooze
        self.showOnAllScreens = config.showOnAllScreens
        self.launchAtLogin = config.launchAtLogin
        self.soundEnabled = config.soundEnabled
        self.notificationEnabled = config.notificationEnabled
        self.overlayTheme = config.overlayTheme

        setupAutoSave()
        observeLaunchAtLogin()
    }

    /// The service may refuse or later change launch at login (failed registration,
    /// or a change in System Settings), so mirror its value back into the toggle.
    /// No `removeDuplicates`: a refused change republishes the same value, and that
    /// is exactly when the toggle must revert.
    private func observeLaunchAtLogin() {
        settingsService.$configuration
            .map(\.launchAtLogin)
            .receive(on: RunLoop.main)
            .sink { [weak self] enabled in
                guard let self, self.launchAtLogin != enabled else { return }
                self.launchAtLogin = enabled
            }
            .store(in: &cancellables)
    }

    private func setupAutoSave() {
        Publishers.CombineLatest4(
            $breakIntervalMinutes,
            $breakDurationMinutes,
            Publishers.CombineLatest4($allowSkip, $allowSnooze, $showOnAllScreens, $launchAtLogin),
            Publishers.CombineLatest3($soundEnabled, $notificationEnabled, $overlayTheme)
        )
        .dropFirst()
        .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
        .sink { [weak self] interval, duration, toggles, extras in
            guard let self else { return }
            let config = BreakConfiguration(
                breakIntervalMinutes: interval,
                breakDurationMinutes: duration,
                allowSkip: toggles.0,
                allowSnooze: toggles.1,
                showOnAllScreens: toggles.2,
                launchAtLogin: toggles.3,
                soundEnabled: extras.0,
                notificationEnabled: extras.1,
                overlayTheme: extras.2
            )
            self.settingsService.update(config)
        }
        .store(in: &cancellables)
    }
}
