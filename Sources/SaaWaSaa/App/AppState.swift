import Foundation
import Combine

final class AppState: ObservableObject {
    let settingsService: SettingsService
    let breakTimerService: BreakTimerService
    let messageService: MessageService
    let overlayWindowService: OverlayWindowService
    let menuBarService: MenuBarService

    @Published var isBreakActive = false

    init() {
        self.settingsService = SettingsService()
        self.breakTimerService = BreakTimerService()
        self.messageService = MessageService()
        self.overlayWindowService = OverlayWindowService()
        self.menuBarService = MenuBarService()
    }
}
