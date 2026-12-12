import AppKit
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var appState: AppState!
    private var breakTimerVM: BreakTimerViewModel!
    private var overlayVM: OverlayViewModel?
    private var settingsWindow: NSWindow?
    private var previousApp: NSRunningApplication?
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        appState = AppState()

        breakTimerVM = BreakTimerViewModel(
            timerService: appState.breakTimerService,
            updateCheckService: appState.updateCheckService,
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

        appState.breakTimerService.preBreakWarning
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                self?.sendPreBreakNotification()
            }
            .store(in: &cancellables)

        let config = appState.settingsService.configuration
        appState.breakTimerService.start(interval: config.breakIntervalSeconds)
        appState.updateCheckService.startPeriodicChecks()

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

        previousApp = NSWorkspace.shared.frontmostApplication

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
            theme: config.overlayTheme,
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

        overlayVM = nil
        appState.overlayWindowService.dismissOverlay(animated: true) { [weak self] in
            guard let self else { return }
            self.restorePreviousApp()
            self.appState.isBreakActive = false
            self.appState.breakTimerService.breakEnded(nextInterval: config.breakIntervalSeconds)
        }
    }

    private func snoozeBreak() {
        overlayVM = nil
        appState.overlayWindowService.dismissOverlay(animated: true) { [weak self] in
            guard let self else { return }
            self.restorePreviousApp()
            self.appState.isBreakActive = false
            let snoozeDuration = TimeInterval(Constants.snoozeDurationMinutes * 60)
            self.appState.breakTimerService.snooze(duration: snoozeDuration)
        }
    }

    private func restorePreviousApp() {
        guard let app = previousApp, !app.isTerminated else {
            previousApp = nil
            return
        }
        if #available(macOS 14.0, *) {
            app.activate()
        } else {
            app.activate(options: [])
        }
        previousApp = nil
    }

    private var notificationWindow: NSWindow?

    private func sendPreBreakNotification() {
        guard appState.settingsService.configuration.notificationEnabled else { return }

        NSSound(named: "Ping")?.play()
        showNotificationWindow()
    }

    private func showNotificationWindow() {
        notificationWindow?.close()

        guard let screen = NSScreen.main else { return }

        let width: CGFloat = 320
        let height: CGFloat = 70
        let padding: CGFloat = 16
        let x = screen.visibleFrame.midX - width / 2
        let y = screen.visibleFrame.maxY - height - padding

        let window = NSWindow(
            contentRect: NSRect(x: x, y: y, width: width, height: height),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.level = .floating
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = true
        window.collectionBehavior = [.canJoinAllSpaces, .stationary]
        window.isReleasedWhenClosed = false

        let view = NSHostingView(rootView: PreBreakNotificationView(onDismiss: { [weak self] in
            self?.dismissNotificationWindow()
        }))
        window.contentView = view
        window.alphaValue = 0

        window.orderFrontRegardless()
        notificationWindow = window

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.4
            window.animator().alphaValue = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 20) { [weak self] in
            self?.dismissNotificationWindow()
        }
    }

    private func dismissNotificationWindow() {
        guard let window = notificationWindow else { return }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.4
            window.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            window.close()
            self?.notificationWindow = nil
        })
    }

    private func openSettings() {
        appState.settingsService.syncLaunchAtLogin()

        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
        } else {
            let settingsVM = SettingsViewModel(settingsService: appState.settingsService)
            let settingsView = SettingsView(viewModel: settingsVM)

            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 400, height: 610),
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

            window.makeKeyAndOrderFront(nil)
        }

        if #available(macOS 14.0, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}

