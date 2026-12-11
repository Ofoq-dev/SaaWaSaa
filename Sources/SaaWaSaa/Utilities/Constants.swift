import Foundation

enum Constants {
    static let defaultBreakIntervalMinutes: Int = 25
    static let defaultBreakDurationMinutes: Int = 3

    static let overlayFadeInDuration: Double = 0.8
    static let overlayFadeOutDuration: Double = 0.6

    static let menuBarIcon = "cup.and.saucer.fill"

    static let availableIntervals: [Int] = [15, 25, 30, 45, 60, 90, 120]
    static let availableDurations: [Int] = [1, 2, 3, 5, 10, 15, 30]

    static let snoozeDurationMinutes: Int = 5
    static let preBreakWarningSeconds: TimeInterval = 300.0
    static let sleepResetThreshold: TimeInterval = 300.0

    enum UserDefaultsKeys {
        static let breakConfiguration = "breakConfiguration"
        static let messageDeck = "messageDeck"
        static let messageDeckIndex = "messageDeckIndex"
        static let messageLastCategory = "messageLastCategory"
    }
}
