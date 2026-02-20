import Foundation

final class MessageService {
    private var deck: [Int]
    private var deckIndex: Int
    private var lastCategory: MotivationalMessage.Category?

    init() {
        let defaults = UserDefaults.standard

        if let savedDeck = defaults.array(forKey: Constants.UserDefaultsKeys.messageDeck) as? [Int],
           MessageService.isValidDeck(savedDeck) {
            self.deck = savedDeck
            self.deckIndex = defaults.integer(forKey: Constants.UserDefaultsKeys.messageDeckIndex)
        } else {
            self.deck = []
            self.deckIndex = 0
        }

        if let raw = defaults.string(forKey: Constants.UserDefaultsKeys.messageLastCategory) {
            self.lastCategory = MotivationalMessage.Category(rawValue: raw)
        } else {
            self.lastCategory = nil
        }

        if deck.isEmpty {
            deck = MessageService.buildNewDeck(avoidStartingWith: lastCategory)
        }
    }

    func nextMessage() -> MotivationalMessage {
        if deckIndex >= deck.count {
            deck = MessageService.buildNewDeck(avoidStartingWith: lastCategory)
            deckIndex = 0
        }

        let id = deck[deckIndex]
        deckIndex += 1

        guard let message = MotivationalMessage.catalog.first(where: { $0.id == id }) else {
            return MotivationalMessage.catalog[0]
        }

        lastCategory = message.category
        persist()
        return message
    }

    // MARK: - Deck Building

    private static func buildNewDeck(avoidStartingWith forbidden: MotivationalMessage.Category?) -> [Int] {
        var ids = MotivationalMessage.catalog.map { $0.id }.shuffled()
        fixCategoryAdjacency(in: &ids, firstForbidden: forbidden)
        return ids
    }

    private static func fixCategoryAdjacency(in ids: inout [Int], firstForbidden: MotivationalMessage.Category?) {
        let lookup = Dictionary(uniqueKeysWithValues: MotivationalMessage.catalog.map { ($0.id, $0.category) })

        for i in 0..<ids.count {
            let prevCategory: MotivationalMessage.Category?
            if i == 0 {
                prevCategory = firstForbidden
            } else {
                prevCategory = lookup[ids[i - 1]]
            }

            guard let prev = prevCategory,
                  lookup[ids[i]] == prev else { continue }

            if let j = ((i + 1)..<ids.count).first(where: { lookup[ids[$0]] != prev }) {
                ids.swapAt(i, j)
            }
        }
    }

    // MARK: - Persistence

    private func persist() {
        let defaults = UserDefaults.standard
        defaults.set(deck, forKey: Constants.UserDefaultsKeys.messageDeck)
        defaults.set(deckIndex, forKey: Constants.UserDefaultsKeys.messageDeckIndex)
        if let cat = lastCategory {
            defaults.set(cat.rawValue, forKey: Constants.UserDefaultsKeys.messageLastCategory)
        }
    }

    private static func isValidDeck(_ deck: [Int]) -> Bool {
        let catalogIDs = Set(MotivationalMessage.catalog.map { $0.id })
        let deckIDs = Set(deck)
        return deckIDs == catalogIDs
    }
}
