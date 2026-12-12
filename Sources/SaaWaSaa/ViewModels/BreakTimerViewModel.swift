import Foundation
import Combine
import AppKit

final class BreakTimerViewModel: ObservableObject {
    @Published var timeRemainingText: String = "--:--"
    @Published var progress: Double = 0.0
    @Published var isPaused: Bool = false
    @Published var isRunning: Bool = false
    /// Newer version on GitHub, shown as a row in the popover.
    @Published var availableUpdate: String?

    private let timerService: BreakTimerService
    private let onTriggerBreak: () -> Void
    private let onOpenSettings: () -> Void
    private var cancellables = Set<AnyCancellable>()
    private var isPopoverVisible = false

    init(
        timerService: BreakTimerService,
        updateCheckService: UpdateCheckService,
        onTriggerBreak: @escaping () -> Void,
        onOpenSettings: @escaping () -> Void
    ) {
        self.timerService = timerService
        self.onTriggerBreak = onTriggerBreak
        self.onOpenSettings = onOpenSettings

        Publishers.CombineLatest(timerService.$timeRemaining, timerService.$totalInterval)
            .receive(on: RunLoop.main)
            .sink { [weak self] remaining, total in
                guard let self, self.isPopoverVisible else { return }
                self.timeRemainingText = remaining.formattedAsCountdown
                self.progress = total > 0 ? min(1, max(0, 1.0 - (remaining / total))) : 0.0
            }
            .store(in: &cancellables)

        updateCheckService.$availableVersion
            .receive(on: RunLoop.main)
            .sink { [weak self] version in self?.availableUpdate = version }
            .store(in: &cancellables)

        timerService.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.isPaused = (state == .paused)
                self?.isRunning = (state == .running || state == .paused)
            }
            .store(in: &cancellables)
    }

    func popoverDidShow() {
        isPopoverVisible = true
        // Immediately refresh with current values
        let remaining = timerService.timeRemaining
        let total = timerService.totalInterval
        timeRemainingText = remaining.formattedAsCountdown
        progress = total > 0 ? min(1, max(0, 1.0 - (remaining / total))) : 0.0
    }

    func popoverDidClose() {
        isPopoverVisible = false
    }

    func togglePause() {
        if isPaused {
            timerService.resume()
        } else {
            timerService.pause()
        }
    }

    func restartTimer() {
        timerService.start(interval: timerService.totalInterval)
    }

    func triggerBreakNow() {
        onTriggerBreak()
    }

    func openSettings() {
        onOpenSettings()
    }

    func openUpdatePage() {
        NSWorkspace.shared.open(UpdateCheckService.releasesPageURL)
    }

    func quit() {
        NSApp.terminate(nil)
    }
}
