import Foundation

final class MessageService {
    private var lastCategory: MotivationalMessage.Category? = nil

    func nextMessage() -> MotivationalMessage {
        let catalog = MotivationalMessage.catalog
        var candidates = catalog.filter { $0.category != lastCategory }
        if candidates.isEmpty {
            candidates = catalog
        }
        guard let message = candidates.randomElement() else {
            return MotivationalMessage.catalog[0]
        }
        lastCategory = message.category
        return message
    }
}
