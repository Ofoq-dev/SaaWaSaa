import AppKit
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var appState: AppState!
    private var breakTimerVM: BreakTimerViewModel!
    private var overlayVM: OverlayViewModel?
    private var settingsWindow: NSWindow?
    private var cancellables = Set<AnyCancellable>()
    private var settingsAppearanceCancellable: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        appState = AppState()

        breakTimerVM = BreakTimerViewModel(
            timerService: appState.breakTimerService,
            onTriggerBreak: { [weak self] in
                self?.triggerBreak()
            },
            onOpenSettings: { [weak self] in
                self?.openSettings()
            }
        )

        let menuBarView = MenuBarView(viewModel: breakTimerVM)
        appState.menuBarService.setup(menuBarView: menuBarView, settingsService: appState.settingsService)

        appState.breakTimerService.breakTriggered
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                self?.triggerBreak()
            }
            .store(in: &cancellables)

        let config = appState.settingsService.configuration
        appState.breakTimerService.start(interval: config.breakIntervalSeconds)

        // Watch for work interval changes only to restart timer
        appState.settingsService.$configuration
            .map(\.breakIntervalMinutes)
            .removeDuplicates()
            .dropFirst()
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self else { return }
                let timerState = self.appState.breakTimerService.state
                if timerState == .running {
                    let newConfig = self.appState.settingsService.configuration
                    self.appState.breakTimerService.start(interval: newConfig.breakIntervalSeconds)
                }
                // If paused or onBreak, the new interval will apply on the next cycle
            }
            .store(in: &cancellables)
    }

    private func triggerBreak() {
        guard !appState.isBreakActive else { return }
        appState.isBreakActive = true

        let config = appState.settingsService.configuration
        let message = appState.messageService.nextMessage()

        appState.breakTimerService.breakStarted()

        if config.soundEnabled {
            appState.soundService.playBreakStart()
        }

        let vm = OverlayViewModel(
            message: message,
            duration: config.breakDurationSeconds,
            allowSkip: config.allowSkip,
            allowSnooze: config.allowSnooze,
            onSkip: { [weak self] in
                self?.endBreak()
            },
            onSnooze: { [weak self] in
                self?.snoozeBreak()
            },
            onComplete: { [weak self] in
                self?.endBreak()
            }
        )
        self.overlayVM = vm

        appState.overlayWindowService.showOverlay(
            viewModel: vm,
            onAllScreens: config.showOnAllScreens
        )
    }

    private func endBreak() {
        let config = appState.settingsService.configuration
        if config.soundEnabled {
            appState.soundService.playBreakEnd()
        }

        appState.overlayWindowService.dismissOverlay(animated: true)
        appState.isBreakActive = false
        overlayVM = nil

        appState.breakTimerService.breakEnded(nextInterval: config.breakIntervalSeconds)
    }

    private func snoozeBreak() {
        appState.overlayWindowService.dismissOverlay(animated: true)
        appState.isBreakActive = false
        overlayVM = nil

        let snoozeDuration = TimeInterval(Constants.snoozeDurationMinutes * 60)
        appState.breakTimerService.snooze(duration: snoozeDuration)
    }

    private func openSettings() {
        if let window = settingsWindow, window.isVisible {
            window.makeKeyAndOrderFront(nil)
        } else {
            let settingsVM = SettingsViewModel(settingsService: appState.settingsService)
            let settingsView = SettingsView(viewModel: settingsVM)

            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 400, height: 540),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "ساعة وساعة — الإعدادات"
            window.titleVisibility = .visible
            let toolbar = NSToolbar()
            toolbar.showsBaselineSeparator = false
            window.toolbar = toolbar
            window.contentView = NSHostingView(rootView: settingsView)
            window.center()
            window.isReleasedWhenClosed = false
            self.settingsWindow = window

            let darkMode = appState.settingsService.configuration.darkMode
            window.appearance = NSAppearance(named: darkMode ? .darkAqua : .aqua)
            settingsAppearanceCancellable = appState.settingsService.$configuration
                .map(\.darkMode)
                .removeDuplicates()
                .receive(on: RunLoop.main)
                .sink { [weak window] darkMode in
                    window?.appearance = NSAppearance(named: darkMode ? .darkAqua : .aqua)
                }

            window.makeKeyAndOrderFront(nil)
        }

        if #available(macOS 14.0, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
