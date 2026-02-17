import Foundation
import Combine
import AppKit

final class BreakTimerViewModel: ObservableObject {
    @Published var timeRemainingText: String = "--:--"
    @Published var isPaused: Bool = false
    @Published var isRunning: Bool = false

    private let timerService: BreakTimerService
    private let onTriggerBreak: () -> Void
    private let onOpenSettings: () -> Void
    private var cancellables = Set<AnyCancellable>()

    init(timerService: BreakTimerService, onTriggerBreak: @escaping () -> Void, onOpenSettings: @escaping () -> Void) {
        self.timerService = timerService
        self.onTriggerBreak = onTriggerBreak
        self.onOpenSettings = onOpenSettings

        timerService.$timeRemaining
            .receive(on: RunLoop.main)
            .sink { [weak self] remaining in
                self?.timeRemainingText = remaining.formattedAsCountdown
            }
            .store(in: &cancellables)

        timerService.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.isPaused = (state == .paused)
                self?.isRunning = (state == .running || state == .paused)
            }
            .store(in: &cancellables)
    }

    func togglePause() {
        if isPaused {
            timerService.resume()
        } else {
            timerService.pause()
        }
    }

    func triggerBreakNow() {
        onTriggerBreak()
    }

    func openSettings() {
        onOpenSettings()
    }

    func quit() {
        NSApp.terminate(nil)
    }
}
