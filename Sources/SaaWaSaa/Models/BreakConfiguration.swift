import Foundation

struct BreakConfiguration: Codable, Equatable {
    var breakIntervalMinutes: Int
    var breakDurationMinutes: Int
    var allowSkip: Bool
    var allowSnooze: Bool
    var showOnAllScreens: Bool
    var launchAtLogin: Bool
    var soundEnabled: Bool
    var notificationEnabled: Bool

    static let `default` = BreakConfiguration(
        breakIntervalMinutes: Constants.defaultBreakIntervalMinutes,
        breakDurationMinutes: Constants.defaultBreakDurationMinutes,
        allowSkip: true,
        allowSnooze: true,
        showOnAllScreens: true,
        launchAtLogin: false,
        soundEnabled: true,
        notificationEnabled: true
    )

    var breakIntervalSeconds: TimeInterval {
        TimeInterval(max(1, breakIntervalMinutes) * 60)
    }

    var breakDurationSeconds: TimeInterval {
        TimeInterval(max(1, breakDurationMinutes) * 60)
    }
}
