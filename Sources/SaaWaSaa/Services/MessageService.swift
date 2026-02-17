import Foundation

final class MessageService {
    private var lastMessageId: Int? = nil

    func nextMessage() -> MotivationalMessage {
        let catalog = MotivationalMessage.catalog
        var candidates = catalog.filter { $0.id != lastMessageId }
        if candidates.isEmpty {
            candidates = catalog
        }
        let message = candidates.randomElement()!
        lastMessageId = message.id
        return message
    }
}
