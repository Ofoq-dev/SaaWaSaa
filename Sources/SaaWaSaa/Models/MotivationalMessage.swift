import Foundation

struct MotivationalMessage: Identifiable, Equatable {
    let id: Int
    let text: String
    let emoji: String
    let category: Category
    /// Short attribution shown under the text (surah and verse, hadith collection, or author).
    let source: String?

    init(id: Int, text: String, emoji: String, category: Category, source: String? = nil) {
        self.id = id
        self.text = text
        self.emoji = emoji
        self.category = category
        self.source = source
    }

    enum Category: String, CaseIterable {
        case original
        case health
        case spirituality
        case productivity
    }
}
