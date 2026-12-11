import SwiftUI

private struct OverlayScaleKey: EnvironmentKey {
    static let defaultValue: CGFloat = 1.0
}

extension EnvironmentValues {
    var overlayScale: CGFloat {
        get { self[OverlayScaleKey.self] }
        set { self[OverlayScaleKey.self] = newValue }
    }
}

enum OverlayScaling {
    private static let referenceHeight: CGFloat = 1080
    private static let minScale: CGFloat = 0.85
    private static let maxScale: CGFloat = 1.5

    static func scaleFactor(forScreenHeight height: CGFloat) -> CGFloat {
        let raw = height / referenceHeight
        return min(maxScale, max(minScale, raw))
    }
}
