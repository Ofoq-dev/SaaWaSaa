import Foundation

struct BreakConfiguration: Codable, Equatable {
    var breakIntervalMinutes: Int
    var breakDurationMinutes: Int
    var allowSkip: Bool
    var allowSnooze: Bool
    var showOnAllScreens: Bool
    var launchAtLogin: Bool
    var darkMode: Bool
    var soundEnabled: Bool

    static let `default` = BreakConfiguration(
        breakIntervalMinutes: Constants.defaultBreakIntervalMinutes,
        breakDurationMinutes: Constants.defaultBreakDurationMinutes,
        allowSkip: true,
        allowSnooze: true,
        showOnAllScreens: true,
        launchAtLogin: false,
        darkMode: false,
        soundEnabled: true
    )

    var breakIntervalSeconds: TimeInterval {
        TimeInterval(breakIntervalMinutes * 60)
    }

    var breakDurationSeconds: TimeInterval {
        TimeInterval(breakDurationMinutes * 60)
    }
}
