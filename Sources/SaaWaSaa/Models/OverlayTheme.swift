import Foundation

/// Colour scheme of the break overlay. The raw values are stored in settings and shared
/// with the Windows/Linux app (`desktop/src-tauri/src/config.rs`, `desktop/ui/overlay.css`).
enum OverlayTheme: String, Codable, CaseIterable, Identifiable {
    case charcoal
    case navy
    case forest
    case teal
    case plum

    static let `default` = OverlayTheme.charcoal

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .charcoal: return "بني دافئ"
        case .navy: return "أزرق ليلي"
        case .forest: return "أخضر زيتوني"
        case .teal: return "فيروزي"
        case .plum: return "بنفسجي هادئ"
        }
    }
}
