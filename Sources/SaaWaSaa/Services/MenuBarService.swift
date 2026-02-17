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
        popover.contentSize = NSSize(width: 280, height: 320)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: menuBarView)

        self.statusItem = statusItem
        self.popover = popover

        // Sync dark mode to popover appearance
        updateAppearance(darkMode: settingsService.configuration.darkMode)
        settingsService.$configuration
            .map(\.darkMode)
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] darkMode in
                self?.updateAppearance(darkMode: darkMode)
            }
            .store(in: &cancellables)

        setupEventMonitor()
    }

    private func updateAppearance(darkMode: Bool) {
        popover?.appearance = NSAppearance(named: darkMode ? .darkAqua : .aqua)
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
