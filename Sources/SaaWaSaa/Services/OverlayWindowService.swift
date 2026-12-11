import AppKit
import SwiftUI

final class OverlayWindowService: NSObject {
    private var windows: [NSWindow] = []
    private var fadingWindows: [NSWindow] = []
    private var activeViewModel: OverlayViewModel?
    private var activeOnAllScreens = false
    private var dismissalID: UUID?

    override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenChange),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func showOverlay(viewModel: OverlayViewModel, onAllScreens: Bool) {
        dismissOverlay(animated: false)

        activeViewModel = viewModel
        activeOnAllScreens = onAllScreens

        let screens = onAllScreens ? NSScreen.screens : [NSScreen.main ?? NSScreen.screens.first].compactMap { $0 }

        for screen in screens {
            let window = createOverlayWindow(for: screen, viewModel: viewModel)
            windows.append(window)
            window.alphaValue = 0
            window.orderFrontRegardless()

            NSAnimationContext.runAnimationGroup { context in
                context.duration = Constants.overlayFadeInDuration
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                window.animator().alphaValue = 1
            }
        }
    }

    func dismissOverlay(animated: Bool = true, completion: (() -> Void)? = nil) {
        activeViewModel = nil
        let currentDismissalID = UUID()
        dismissalID = currentDismissalID

        // Immediately close any still-fading windows from a previous animated dismiss
        for window in fadingWindows {
            window.orderOut(nil)
        }
        fadingWindows = []

        let windowsToClose = windows
        windows = []

        if animated && !windowsToClose.isEmpty {
            fadingWindows = windowsToClose
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = Constants.overlayFadeOutDuration
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                for window in windowsToClose {
                    window.animator().alphaValue = 0
                }
            }, completionHandler: { [weak self] in
                for window in windowsToClose {
                    window.orderOut(nil)
                }
                // Only run completion if this is still the active dismissal
                guard let self, self.dismissalID == currentDismissalID else { return }
                self.fadingWindows = []
                completion?()
            })
        } else {
            for window in windowsToClose {
                window.orderOut(nil)
            }
            completion?()
        }
    }

    @objc private func handleScreenChange() {
        guard let viewModel = activeViewModel else { return }

        let targetScreens = activeOnAllScreens ? NSScreen.screens : [NSScreen.main ?? NSScreen.screens.first].compactMap { $0 }
        let targetFrames = targetScreens.map { $0.frame }

        // Remove windows for disconnected screens
        let removedWindows = windows.filter { window in !targetFrames.contains(where: { $0 == window.frame }) }
        windows.removeAll { window in !targetFrames.contains(where: { $0 == window.frame }) }
        for window in removedWindows {
            window.orderOut(nil)
        }

        // Add windows for new screens
        let coveredFrames = windows.map { $0.frame }
        for screen in targetScreens where !coveredFrames.contains(where: { $0 == screen.frame }) {
            let window = createOverlayWindow(for: screen, viewModel: viewModel)
            windows.append(window)
            window.alphaValue = 0
            window.orderFrontRegardless()

            NSAnimationContext.runAnimationGroup { context in
                context.duration = Constants.overlayFadeInDuration
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                window.animator().alphaValue = 1
            }
        }
    }

    private func createOverlayWindow(for screen: NSScreen, viewModel: OverlayViewModel) -> NSWindow {
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )

        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.maximumWindow)))
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = false
        window.acceptsMouseMovedEvents = false
        window.setFrame(screen.frame, display: true)

        let overlayView = OverlayView(viewModel: viewModel)
        window.contentView = NSHostingView(rootView: overlayView)

        return window
    }

}
