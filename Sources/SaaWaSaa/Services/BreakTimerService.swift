import Foundation
import Combine
import AppKit

final class BreakTimerService: ObservableObject {
    enum State: Equatable {
        case idle
        case running
        case paused
        case onBreak
    }

    @Published private(set) var state: State = .idle
    @Published private(set) var nextBreakDate: Date?
    @Published private(set) var timeRemaining: TimeInterval = 0
    @Published private(set) var totalInterval: TimeInterval = 0

    let breakTriggered = PassthroughSubject<Void, Never>()
    let preBreakWarning = PassthroughSubject<Void, Never>()

    private var displayTimer: Timer?
    private var activityToken: NSObjectProtocol?
    private var cancellables = Set<AnyCancellable>()
    private var pausedTimeRemaining: TimeInterval = 0
    private var sleepStartDate: Date?
    private var hasWarnedForCurrentCycle = false

    init() {
        setupSleepWakeObservers()
    }

    deinit {
        stopDisplayTimer()
        endActivity()
    }

    func start(interval: TimeInterval) {
        totalInterval = interval
        hasWarnedForCurrentCycle = false
        let target = Date().addingTimeInterval(interval)
        nextBreakDate = target
        state = .running
        beginActivity()
        startDisplayTimer()
    }

    func pause() {
        guard state == .running, let nextBreak = nextBreakDate else { return }
        pausedTimeRemaining = max(0, nextBreak.timeIntervalSinceNow)
        state = .paused
        stopDisplayTimer()
        endActivity()
    }

    func resume() {
        guard state == .paused else { return }
        nextBreakDate = Date().addingTimeInterval(pausedTimeRemaining)
        state = .running
        beginActivity()
        startDisplayTimer()
    }

    func breakStarted() {
        state = .onBreak
        stopDisplayTimer()
    }

    func breakEnded(nextInterval: TimeInterval) {
        start(interval: nextInterval)
    }

    func snooze(duration: TimeInterval) {
        let savedInterval = totalInterval
        start(interval: duration)
        totalInterval = savedInterval
        // The snooze is already within the warning window and the user just chose it,
        // so skip the "break in 5 minutes" notice (it would fire on the next tick).
        hasWarnedForCurrentCycle = true
    }

    // MARK: - Private

    private func startDisplayTimer() {
        stopDisplayTimer()
        displayTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.current.add(displayTimer!, forMode: .common)
        tick()
    }

    private func stopDisplayTimer() {
        displayTimer?.invalidate()
        displayTimer = nil
    }

    private func tick() {
        guard let nextBreak = nextBreakDate else { return }
        let remaining = nextBreak.timeIntervalSinceNow
        timeRemaining = max(0, remaining)

        if remaining <= 0 {
            stopDisplayTimer()
            state = .onBreak
            breakTriggered.send()
        } else if !hasWarnedForCurrentCycle
            && remaining <= Constants.preBreakWarningSeconds
            && totalInterval > Constants.preBreakWarningSeconds {
            hasWarnedForCurrentCycle = true
            preBreakWarning.send()
        }
    }

    private func beginActivity() {
        guard activityToken == nil else { return }
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: .userInitiated,
            reason: "SaaWaSaa break timer active"
        )
    }

    private func endActivity() {
        if let token = activityToken {
            ProcessInfo.processInfo.endActivity(token)
            activityToken = nil
        }
    }

    private func setupSleepWakeObservers() {
        NSWorkspace.shared.notificationCenter
            .publisher(for: NSWorkspace.willSleepNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.handleSleep()
            }
            .store(in: &cancellables)

        NSWorkspace.shared.notificationCenter
            .publisher(for: NSWorkspace.didWakeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.handleWake()
            }
            .store(in: &cancellables)
    }

    private func handleSleep() {
        if state == .running && sleepStartDate == nil {
            sleepStartDate = Date()
            stopDisplayTimer()
            endActivity()
        }
    }

    private func handleWake() {
        guard state == .running else { return }

        guard let sleepStart = sleepStartDate else {
            if let nextBreak = nextBreakDate, nextBreak.timeIntervalSinceNow <= 0 {
                start(interval: totalInterval)
            } else {
                beginActivity()
                startDisplayTimer()
            }
            return
        }
        sleepStartDate = nil

        let sleepDuration = Date().timeIntervalSince(sleepStart)

        if sleepDuration >= Constants.sleepResetThreshold {
            start(interval: totalInterval)
        } else if let nextBreak = nextBreakDate {
            nextBreakDate = nextBreak.addingTimeInterval(sleepDuration)
            beginActivity()
            startDisplayTimer()
        } else {
            start(interval: totalInterval)
        }
    }
}
