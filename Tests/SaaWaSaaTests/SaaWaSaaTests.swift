import Foundation
import CryptoKit
import Combine

/// In-memory stand-in for the system login item, with switchable failure.
final class FakeLoginItems: LoginItemService {
    var isEnabled = false
    var failRegister = false

    struct RegisterFailed: Error {}

    func register() throws {
        if failRegister { throw RegisterFailed() }
        isEnabled = true
    }

    func unregister() throws {
        isEnabled = false
    }
}

@main
enum TestRunner {
    static var passed = 0
    static var failed = 0
    static var currentTestFailures = 0

    /// Runs `body` with a fresh, empty `UserDefaults` suite so tests never see
    /// state persisted by other tests or earlier runs.
    static func test(_ name: String, _ body: (UserDefaults) -> Void) {
        let suiteName = "SaaWaSaaTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        currentTestFailures = 0
        body(defaults)

        if currentTestFailures == 0 {
            print("  ✓ \(name)")
            passed += 1
        } else {
            print("  ✗ \(name)")
            failed += 1
        }
    }

    static func expect(_ condition: Bool, _ message: String = "") {
        guard condition else {
            print("    FAIL: \(message)")
            currentTestFailures += 1
            return
        }
    }

    /// Performs `action`, then runs the main run loop long enough for the
    /// timer's 1-second ticks to fire, and returns how many warnings were sent.
    static func countPreBreakWarnings(of timer: BreakTimerService, after action: () -> Void) -> Int {
        var count = 0
        let subscription = timer.preBreakWarning.sink { count += 1 }
        action()
        RunLoop.main.run(until: Date().addingTimeInterval(2.5))
        subscription.cancel()
        return count
    }

    static func main() {
        test("Catalog IDs are unique and every verse names its source") { _ in
            let ids = MotivationalMessage.catalog.map(\.id)
            expect(Set(ids).count == ids.count, "Duplicate message IDs in catalog")
            for message in MotivationalMessage.catalog where message.text.hasPrefix("﴿") {
                expect(message.text.hasSuffix("﴾"), "Verse \(message.id) is missing its closing bracket")
                expect(message.source != nil, "Verse \(message.id) has no source")
            }
        }

        test("All messages shown before any repeat") { defaults in
            let service = MessageService(defaults: defaults)
            let catalogSize = MotivationalMessage.catalog.count
            var seenIDs = Set<Int>()

            for _ in 0..<catalogSize {
                let message = service.nextMessage()
                expect(!seenIDs.contains(message.id), "Message \(message.id) repeated before full cycle")
                seenIDs.insert(message.id)
            }

            expect(seenIDs.count == catalogSize, "Expected \(catalogSize) unique messages, got \(seenIDs.count)")
        }

        test("No category back-to-back") { defaults in
            let service = MessageService(defaults: defaults)
            let totalCalls = MotivationalMessage.catalog.count * 2
            var lastCategory: MotivationalMessage.Category?

            for _ in 0..<totalCalls {
                let message = service.nextMessage()
                if let prev = lastCategory {
                    expect(message.category != prev, "Back-to-back category: \(prev.rawValue)")
                }
                lastCategory = message.category
            }
        }

        test("Deck reshuffles after full cycle") { defaults in
            let service = MessageService(defaults: defaults)
            let catalogSize = MotivationalMessage.catalog.count

            for _ in 0..<catalogSize {
                _ = service.nextMessage()
            }

            var secondCycleIDs = Set<Int>()
            for _ in 0..<catalogSize {
                let message = service.nextMessage()
                expect(!secondCycleIDs.contains(message.id), "Message \(message.id) repeated in second cycle")
                secondCycleIDs.insert(message.id)
            }

            expect(secondCycleIDs.count == catalogSize, "Expected \(catalogSize) unique messages in second cycle")
        }

        test("Cross-cycle category transition") { defaults in
            let service = MessageService(defaults: defaults)
            let catalogSize = MotivationalMessage.catalog.count

            var lastMessage: MotivationalMessage?
            for _ in 0..<catalogSize {
                lastMessage = service.nextMessage()
            }

            let firstOfNextCycle = service.nextMessage()
            expect(firstOfNextCycle.category != lastMessage?.category, "Same category across cycle boundary")
        }

        test("Resumes saved deck position across instances") { defaults in
            let catalogSize = MotivationalMessage.catalog.count
            let consumedBefore = 10

            let first = MessageService(defaults: defaults)
            var seenIDs = Set<Int>()
            for _ in 0..<consumedBefore {
                seenIDs.insert(first.nextMessage().id)
            }

            // A new instance (e.g. after app relaunch) continues the same deck.
            let second = MessageService(defaults: defaults)
            for _ in consumedBefore..<catalogSize {
                let message = second.nextMessage()
                expect(!seenIDs.contains(message.id), "Message \(message.id) repeated after relaunch")
                seenIDs.insert(message.id)
            }

            expect(seenIDs.count == catalogSize, "Expected \(catalogSize) unique messages across relaunch, got \(seenIDs.count)")
        }

        test("Pre-break warning fires once near the end of a normal cycle") { _ in
            let timer = BreakTimerService()
            let warnings = countPreBreakWarnings(of: timer) {
                // Just over the warning window, so the threshold is crossed within ~1s.
                timer.start(interval: Constants.preBreakWarningSeconds + 1)
            }
            expect(warnings == 1, "Expected 1 pre-break warning, got \(warnings)")
        }

        test("No pre-break warning right after snooze") { _ in
            let timer = BreakTimerService()
            timer.start(interval: TimeInterval(Constants.defaultBreakIntervalMinutes * 60))
            timer.breakStarted()
            let warnings = countPreBreakWarnings(of: timer) {
                timer.snooze(duration: TimeInterval(Constants.snoozeDurationMinutes * 60))
            }
            expect(warnings == 0, "Expected no pre-break warning after snooze, got \(warnings)")
        }

        test("Launch at login turns on when registration succeeds") { defaults in
            let loginItems = FakeLoginItems()
            let service = SettingsService(defaults: defaults, loginItems: loginItems)
            var config = service.configuration
            config.launchAtLogin = true
            service.update(config)
            expect(service.configuration.launchAtLogin, "Expected launchAtLogin on after successful register")
        }

        test("Launch at login stays off when registration fails") { defaults in
            let loginItems = FakeLoginItems()
            loginItems.failRegister = true
            let service = SettingsService(defaults: defaults, loginItems: loginItems)
            var config = service.configuration
            config.launchAtLogin = true
            service.update(config)
            expect(!service.configuration.launchAtLogin, "Expected launchAtLogin off after failed register")
        }

        test("Settings toggle reverts when enabling launch at login fails") { defaults in
            let loginItems = FakeLoginItems()
            loginItems.failRegister = true
            let service = SettingsService(defaults: defaults, loginItems: loginItems)
            let viewModel = SettingsViewModel(settingsService: service)

            viewModel.launchAtLogin = true
            // Let the 300 ms auto-save debounce and main-queue deliveries run.
            RunLoop.main.run(until: Date().addingTimeInterval(1.0))

            expect(!service.configuration.launchAtLogin, "Service should keep launchAtLogin off")
            expect(!viewModel.launchAtLogin, "Toggle should revert to off, got on")
        }

        test("Sync picks up launch at login changed in System Settings") { defaults in
            let loginItems = FakeLoginItems()
            let service = SettingsService(defaults: defaults, loginItems: loginItems)
            loginItems.isEnabled = true
            service.syncLaunchAtLogin()
            expect(service.configuration.launchAtLogin, "Expected sync to pick up enabled login item")
        }

        test("Update check compares versions numerically") { _ in
            expect(UpdateCheckService.isVersion("v1.10.0", newerThan: "1.9.0"), "1.10.0 should be newer than 1.9.0")
            expect(UpdateCheckService.isVersion("2.0", newerThan: "1.9.9"), "2.0 should be newer than 1.9.9")
            expect(!UpdateCheckService.isVersion("v1.9.0", newerThan: "1.9.0"), "Same version is not newer")
            expect(!UpdateCheckService.isVersion("1.9", newerThan: "1.9.0"), "1.9 equals 1.9.0")
            expect(!UpdateCheckService.isVersion("1.8.5", newerThan: "1.9.0"), "Older version is not newer")
        }

        test("Settings saved before overlay themes keep their values and get the default theme") { _ in
            let old = #"{"breakIntervalMinutes":45,"breakDurationMinutes":5,"allowSkip":false,"allowSnooze":true,"showOnAllScreens":true,"launchAtLogin":false,"soundEnabled":false,"notificationEnabled":true}"#
            let config = try? JSONDecoder().decode(BreakConfiguration.self, from: Data(old.utf8))
            expect(config?.breakIntervalMinutes == 45, "Expected the saved interval to survive")
            expect(config?.allowSkip == false, "Expected the saved skip setting to survive")
            expect(config?.soundEnabled == false, "Expected the saved sound setting to survive")
            expect(config?.overlayTheme == .default, "Expected the default theme")
        }

        test("Unknown overlay theme falls back to the default") { _ in
            let json = #"{"breakIntervalMinutes":30,"overlayTheme":"sunset"}"#
            let config = try? JSONDecoder().decode(BreakConfiguration.self, from: Data(json.utf8))
            expect(config?.breakIntervalMinutes == 30, "Expected the interval to survive")
            expect(config?.overlayTheme == .default, "Expected the default theme for an unknown value")
        }

        test("Overlay theme round-trips through settings") { defaults in
            let service = SettingsService(defaults: defaults, loginItems: FakeLoginItems())
            var config = service.configuration
            config.overlayTheme = .navy
            service.update(config)
            let reloaded = SettingsService(defaults: defaults, loginItems: FakeLoginItems())
            expect(reloaded.configuration.overlayTheme == .navy, "Expected the chosen theme after reload")
        }

        test("Update signature: accepts only the matching key and bytes") { _ in
            let key = Curve25519.Signing.PrivateKey()
            let publicKey = key.publicKey.rawRepresentation.base64EncodedString()
            let archive = Data("SaaWaSaa.zip bytes".utf8)
            let signature = Data(try! key.signature(for: archive).base64EncodedString().utf8)
            expect(UpdateInstaller.isSigned(archive, signature: signature, publicKey: publicKey), "Expected a valid signature")
            expect(!UpdateInstaller.isSigned(Data("tampered".utf8), signature: signature, publicKey: publicKey), "Expected tampered bytes to fail")
            let otherKey = Curve25519.Signing.PrivateKey().publicKey.rawRepresentation.base64EncodedString()
            expect(!UpdateInstaller.isSigned(archive, signature: signature, publicKey: otherKey), "Expected another key to fail")
            expect(!UpdateInstaller.isSigned(archive, signature: Data("garbage".utf8), publicKey: publicKey), "Expected garbage to fail")
            expect(Data(base64Encoded: UpdateInstaller.publicKey)?.count == 32, "Expected the embedded public key to be 32 bytes")
        }

        print("\nResults: \(passed) passed, \(failed) failed")
        fflush(stdout)
        if failed > 0 {
            exit(1)
        }
    }
}
