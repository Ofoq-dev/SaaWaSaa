import AppKit
import SwiftUI

final class OverlayWindowService {
    private var windows: [NSWindow] = []
    private var fadingWindows: [NSWindow] = []

    func showOverlay(viewModel: OverlayViewModel, onAllScreens: Bool) {
        dismissOverlay(animated: false)

        let screens = onAllScreens ? NSScreen.screens : [NSScreen.main].compactMap { $0 }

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

    func dismissOverlay(animated: Bool = true) {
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
                if self?.fadingWindows.first === windowsToClose.first {
                    self?.fadingWindows = []
                }
            })
        } else {
            for window in windowsToClose {
                window.orderOut(nil)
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
