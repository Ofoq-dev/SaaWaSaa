import Foundation
import Combine

final class OverlayViewModel: ObservableObject {
    @Published var message: MotivationalMessage
    @Published var timeRemainingText: String = ""
    @Published var progress: Double = 1.0
    @Published var allowSkip: Bool
    @Published var allowSnooze: Bool
    let theme: OverlayTheme

    private let onSkip: () -> Void
    private let onSnooze: () -> Void

    private var totalDuration: TimeInterval
    private var endDate: Date
    private var displayTimer: Timer?
    private var isCompleted = false

    init(
        message: MotivationalMessage,
        duration: TimeInterval,
        allowSkip: Bool,
        allowSnooze: Bool,
        theme: OverlayTheme,
        onSkip: @escaping () -> Void,
        onSnooze: @escaping () -> Void,
        onComplete: @escaping () -> Void
    ) {
        self.message = message
        self.totalDuration = duration
        self.endDate = Date().addingTimeInterval(duration)
        self.allowSkip = allowSkip
        self.allowSnooze = allowSnooze
        self.theme = theme
        self.onSkip = onSkip
        self.onSnooze = onSnooze

        startCountdown(onComplete: onComplete)
    }

    deinit {
        displayTimer?.invalidate()
    }

    private func startCountdown(onComplete: @escaping () -> Void) {
        updateDisplay()

        displayTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            let remaining = self.endDate.timeIntervalSinceNow

            if remaining <= 0 {
                self.displayTimer?.invalidate()
                self.displayTimer = nil
                self.progress = 0
                self.timeRemainingText = "0:00"
                guard !self.isCompleted else { return }
                self.isCompleted = true
                onComplete()
            } else {
                self.updateDisplay()
            }
        }
        RunLoop.current.add(displayTimer!, forMode: .common)
    }

    private func updateDisplay() {
        let remaining = max(0, endDate.timeIntervalSinceNow)
        timeRemainingText = remaining.formattedAsCountdown
        progress = totalDuration > 0 ? min(1, max(0, remaining / totalDuration)) : 0
    }

    func skip() {
        displayTimer?.invalidate()
        displayTimer = nil
        guard !isCompleted else { return }
        isCompleted = true
        onSkip()
    }

    func snooze() {
        displayTimer?.invalidate()
        displayTimer = nil
        guard !isCompleted else { return }
        isCompleted = true
        onSnooze()
    }
}
