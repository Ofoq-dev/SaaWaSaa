import AppKit

final class SoundService {
    func playBreakStart() {
        NSSound(named: "Glass")?.play()
    }

    func playBreakEnd() {
        NSSound(named: "Blow")?.play()
    }
}
