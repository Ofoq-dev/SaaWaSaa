import Foundation
import Combine

final class SettingsViewModel: ObservableObject {
    @Published var breakIntervalMinutes: Int
    @Published var breakDurationMinutes: Int
    @Published var allowSkip: Bool
    @Published var allowSnooze: Bool
    @Published var showOnAllScreens: Bool
    @Published var launchAtLogin: Bool
    @Published var darkMode: Bool
    @Published var soundEnabled: Bool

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
        self.darkMode = config.darkMode
        self.soundEnabled = config.soundEnabled

        setupAutoSave()
    }

    private func setupAutoSave() {
        Publishers.CombineLatest4(
            $breakIntervalMinutes,
            $breakDurationMinutes,
            Publishers.CombineLatest4($allowSkip, $allowSnooze, $showOnAllScreens, $launchAtLogin),
            Publishers.CombineLatest($darkMode, $soundEnabled)
        )
        .dropFirst()
        .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
        .sink { [weak self] interval, duration, toggles, appearance in
            guard let self else { return }
            let config = BreakConfiguration(
                breakIntervalMinutes: interval,
                breakDurationMinutes: duration,
                allowSkip: toggles.0,
                allowSnooze: toggles.1,
                showOnAllScreens: toggles.2,
                launchAtLogin: toggles.3,
                darkMode: appearance.0,
                soundEnabled: appearance.1
            )
            self.settingsService.update(config)
        }
        .store(in: &cancellables)
    }
}
