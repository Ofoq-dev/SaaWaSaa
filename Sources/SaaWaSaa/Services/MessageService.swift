import Foundation

final class MessageService {
    private var deck: [Int]
    private var deckIndex: Int
    private var lastCategory: MotivationalMessage.Category?
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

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

        // Group IDs by category (each group is already shuffled since ids came in shuffled)
        var buckets: [MotivationalMessage.Category: [Int]] = [:]
        for id in ids {
            if let cat = lookup[id] {
                buckets[cat, default: []].append(id)
            }
        }

        var result: [Int] = []
        var lastCategory: MotivationalMessage.Category? = firstForbidden

        while !buckets.isEmpty {
            // Pick the category with the most remaining items that isn't lastCategory
            let candidates = buckets.keys.filter { $0 != lastCategory }
            let chosenCategory: MotivationalMessage.Category

            if let best = (candidates.isEmpty ? Array(buckets.keys) : candidates)
                .max(by: { (buckets[$0]?.count ?? 0) < (buckets[$1]?.count ?? 0) }) {
                chosenCategory = best
            } else {
                break
            }

            if var bucket = buckets[chosenCategory], let id = bucket.popLast() {
                result.append(id)
                lastCategory = chosenCategory
                if bucket.isEmpty {
                    buckets.removeValue(forKey: chosenCategory)
                } else {
                    buckets[chosenCategory] = bucket
                }
            }
        }

        assert(result.count == ids.count, "fixCategoryAdjacency dropped IDs — catalog/lookup mismatch")
        ids = result
    }

    // MARK: - Persistence

    private func persist() {
        defaults.set(deck, forKey: Constants.UserDefaultsKeys.messageDeck)
        defaults.set(deckIndex, forKey: Constants.UserDefaultsKeys.messageDeckIndex)
        if let cat = lastCategory {
            defaults.set(cat.rawValue, forKey: Constants.UserDefaultsKeys.messageLastCategory)
        } else {
            defaults.removeObject(forKey: Constants.UserDefaultsKeys.messageLastCategory)
        }
    }

    private static func isValidDeck(_ deck: [Int]) -> Bool {
        let catalogIDs = Set(MotivationalMessage.catalog.map { $0.id })
        let deckIDs = Set(deck)
        return deckIDs == catalogIDs
    }
}
