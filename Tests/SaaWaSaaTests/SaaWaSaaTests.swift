import Foundation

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

    static func main() {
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

        print("\nResults: \(passed) passed, \(failed) failed")
        fflush(stdout)
        if failed > 0 {
            exit(1)
        }
    }
}
