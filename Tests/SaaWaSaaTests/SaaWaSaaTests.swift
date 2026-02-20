import Foundation

@main
enum TestRunner {
    static var passed = 0
    static var failed = 0

    static func test(_ name: String, _ body: () -> Void) {
        body()
        print("  ✓ \(name)")
        passed += 1
    }

    static func expect(_ condition: Bool, _ message: String = "") {
        guard condition else {
            print("  ✗ FAIL: \(message)")
            failed += 1
            return
        }
    }

    static func main() {
        test("All messages shown before any repeat") {
            let service = MessageService()
            let catalogSize = MotivationalMessage.catalog.count
            var seenIDs = Set<Int>()

            for _ in 0..<catalogSize {
                let message = service.nextMessage()
                expect(!seenIDs.contains(message.id), "Message \(message.id) repeated before full cycle")
                seenIDs.insert(message.id)
            }

            expect(seenIDs.count == catalogSize, "Expected \(catalogSize) unique messages, got \(seenIDs.count)")
        }

        test("No category back-to-back") {
            let service = MessageService()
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

        test("Deck reshuffles after full cycle") {
            let service = MessageService()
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

        test("Cross-cycle category transition") {
            let service = MessageService()
            let catalogSize = MotivationalMessage.catalog.count

            var lastMessage: MotivationalMessage?
            for _ in 0..<catalogSize {
                lastMessage = service.nextMessage()
            }

            let firstOfNextCycle = service.nextMessage()
            expect(firstOfNextCycle.category != lastMessage?.category, "Same category across cycle boundary")
        }

        print("\nResults: \(passed) passed, \(failed) failed")
        if failed > 0 {
            fatalError("\(failed) test(s) failed")
        }
    }
}
