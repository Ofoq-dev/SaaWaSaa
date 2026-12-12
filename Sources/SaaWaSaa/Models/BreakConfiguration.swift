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
    var overlayTheme: OverlayTheme

    static let `default` = BreakConfiguration(
        breakIntervalMinutes: Constants.defaultBreakIntervalMinutes,
        breakDurationMinutes: Constants.defaultBreakDurationMinutes,
        allowSkip: true,
        allowSnooze: true,
        showOnAllScreens: true,
        launchAtLogin: false,
        soundEnabled: true,
        notificationEnabled: true,
        overlayTheme: .default
    )

    var breakIntervalSeconds: TimeInterval {
        TimeInterval(max(1, breakIntervalMinutes) * 60)
    }

    var breakDurationSeconds: TimeInterval {
        TimeInterval(max(1, breakDurationMinutes) * 60)
    }
}

extension BreakConfiguration {
    /// Every field falls back to its default when missing or unreadable, so settings saved
    /// by an older version (e.g. before `overlayTheme` existed) keep their other values.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let fallback = BreakConfiguration.default

        func value<T: Decodable>(_ key: CodingKeys, _ defaultValue: T) -> T {
            (try? container.decodeIfPresent(T.self, forKey: key)) ?? defaultValue
        }

        self.init(
            breakIntervalMinutes: value(.breakIntervalMinutes, fallback.breakIntervalMinutes),
            breakDurationMinutes: value(.breakDurationMinutes, fallback.breakDurationMinutes),
            allowSkip: value(.allowSkip, fallback.allowSkip),
            allowSnooze: value(.allowSnooze, fallback.allowSnooze),
            showOnAllScreens: value(.showOnAllScreens, fallback.showOnAllScreens),
            launchAtLogin: value(.launchAtLogin, fallback.launchAtLogin),
            soundEnabled: value(.soundEnabled, fallback.soundEnabled),
            notificationEnabled: value(.notificationEnabled, fallback.notificationEnabled),
            overlayTheme: value(.overlayTheme, fallback.overlayTheme)
        )
    }
}
