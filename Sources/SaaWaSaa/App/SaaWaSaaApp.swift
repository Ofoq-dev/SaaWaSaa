import AppKit

/// Plain AppKit entry point; all UI is managed by `AppDelegate`.
///
/// Not a SwiftUI `App`: on macOS 27 an `App` whose only scene is an empty `Settings`
/// opens a blank "<App> Settings" window at launch. With no SwiftUI scenes at all,
/// nothing is shown except the menu bar item.
@main
enum SaaWaSaaApp {
    /// Held here because `NSApplication.delegate` is a weak reference.
    private static let appDelegate = AppDelegate()

    static func main() {
        let app = NSApplication.shared
        app.delegate = appDelegate
        app.run()
    }
}
