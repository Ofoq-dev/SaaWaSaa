import AppKit
import SwiftUI
import Combine

final class MenuBarService: NSObject {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var eventMonitor: Any?
    private var cancellables = Set<AnyCancellable>()

    func setup(menuBarView: some View, settingsService: SettingsService) {
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: Constants.menuBarIcon, accessibilityDescription: "SaaWaSaa")
            button.target = self
            button.action = #selector(togglePopover)
        }

        let popover = NSPopover()
        popover.behavior = .transient
        let hostingController = NSHostingController(rootView: menuBarView)
        // Size the popover to the SwiftUI content, so optional rows (e.g. "update available") fit.
        hostingController.sizingOptions = .preferredContentSize
        popover.contentViewController = hostingController

        self.statusItem = statusItem
        self.popover = popover

        setupEventMonitor()
    }

    @objc private func togglePopover() {
        guard let popover = popover, let button = statusItem?.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    private func setupEventMonitor() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            if let popover = self?.popover, popover.isShown {
                popover.performClose(nil)
            }
        }
    }

    deinit {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }
}
