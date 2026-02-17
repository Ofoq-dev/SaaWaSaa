import SwiftUI

@main
struct SaaWaSaaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No visible scenes — menu bar and settings window are managed by AppDelegate
        Settings {
            EmptyView()
        }
    }
}
