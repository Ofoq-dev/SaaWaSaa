import Foundation
import Combine

/// Checks GitHub Releases for a newer version (at launch, every 6 hours, and when the popover opens
/// if the last check is over 30 minutes old).
/// Only reads the public "latest release" endpoint; sends nothing about the user.
final class UpdateCheckService: ObservableObject {
    static let releasesPageURL = URL(string: "https://github.com/Ofoq-dev/SaaWaSaa/releases/latest")!
    private static let latestReleaseAPI = URL(string: "https://api.github.com/repos/Ofoq-dev/SaaWaSaa/releases/latest")!
    private static let checkInterval: TimeInterval = 6 * 60 * 60
    private static let staleAfter: TimeInterval = 30 * 60

    /// The newer version available, e.g. "2.0.0"; nil when up to date or unknown.
    @Published private(set) var availableVersion: String?

    let currentVersion: String
    private let session: URLSession
    private var timer: Timer?
    private var lastCheck: Date?

    init(
        currentVersion: String = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0",
        session: URLSession = .shared
    ) {
        self.currentVersion = currentVersion
        self.session = session
    }

    deinit {
        timer?.invalidate()
    }

    func startPeriodicChecks() {
        check()
        timer = Timer.scheduledTimer(withTimeInterval: Self.checkInterval, repeats: true) { [weak self] _ in
            self?.check()
        }
    }

    /// Checks again unless the last check was recent (called when the popover opens).
    func checkIfStale() {
        if let lastCheck, Date().timeIntervalSince(lastCheck) < Self.staleAfter { return }
        check()
    }

    func check() {
        lastCheck = Date()
        var request = URLRequest(url: Self.latestReleaseAPI, timeoutInterval: 20)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")

        session.dataTask(with: request) { [weak self] data, response, _ in
            guard let self,
                  let http = response as? HTTPURLResponse, http.statusCode == 200,
                  let data,
                  let release = try? JSONDecoder().decode(Release.self, from: data),
                  !release.draft, !release.prerelease else { return }

            let remote = Self.normalized(release.tagName)
            let newer = Self.isVersion(remote, newerThan: self.currentVersion) ? remote : nil
            DispatchQueue.main.async { self.availableVersion = newer }
        }.resume()
    }

    // MARK: - Version comparison

    static func normalized(_ tag: String) -> String {
        tag.hasPrefix("v") || tag.hasPrefix("V") ? String(tag.dropFirst()) : tag
    }

    /// Numeric dot-separated comparison: "1.10.0" > "1.9.0", "2.0" == "2.0.0".
    static func isVersion(_ candidate: String, newerThan current: String) -> Bool {
        let lhs = components(of: normalized(candidate))
        let rhs = components(of: normalized(current))
        for index in 0..<max(lhs.count, rhs.count) {
            let a = index < lhs.count ? lhs[index] : 0
            let b = index < rhs.count ? rhs[index] : 0
            if a != b { return a > b }
        }
        return false
    }

    private static func components(of version: String) -> [Int] {
        version.split(separator: ".").map { Int($0.prefix(while: \.isNumber)) ?? 0 }
    }

    private struct Release: Decodable {
        let tagName: String
        let draft: Bool
        let prerelease: Bool

        enum CodingKeys: String, CodingKey {
            case tagName = "tag_name"
            case draft
            case prerelease
        }
    }
}
