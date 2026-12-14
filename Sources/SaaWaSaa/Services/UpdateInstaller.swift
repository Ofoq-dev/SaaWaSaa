import AppKit

/// Downloads the latest release and replaces the running app with it, then relaunches.
///
/// The download goes through URLSession, so the new copy carries no quarantine flag and
/// Gatekeeper doesn't ask the user to approve it again in Privacy & Security.
/// On any failure the caller falls back to opening the releases page.
final class UpdateInstaller {
    static let archiveURL = URL(string: "https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa.zip")!

    enum Failure: Error {
        case notInstalledAsApp
        case notWritable
        case download
        case unpack
        case invalidApp
        case replace
    }

    private let session: URLSession
    private let fileManager = FileManager.default

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Installs the update in the background; `completion` runs on the main queue only on failure,
    /// since on success the app quits and relaunches itself.
    func install(currentVersion: String, completion: @escaping (Failure) -> Void) {
        let target = Bundle.main.bundleURL
        do {
            try checkCanReplace(target)
        } catch let failure as Failure {
            DispatchQueue.main.async { completion(failure) }
            return
        } catch {
            DispatchQueue.main.async { completion(.replace) }
            return
        }

        let request = URLRequest(url: Self.archiveURL, timeoutInterval: 120)
        session.downloadTask(with: request) { [self] location, response, _ in
            let result: Failure?
            if let location, let http = response as? HTTPURLResponse, http.statusCode == 200 {
                result = installArchive(at: location, replacing: target, currentVersion: currentVersion)
            } else {
                result = .download
            }
            if let result {
                DispatchQueue.main.async { completion(result) }
            } else {
                DispatchQueue.main.async { Self.relaunch(target) }
            }
        }.resume()
    }

    private func checkCanReplace(_ target: URL) throws {
        // `swift run` / `.build` binaries aren't an app bundle; App Translocation runs a read-only copy.
        guard target.pathExtension == "app", !target.path.contains("/AppTranslocation/") else {
            throw Failure.notInstalledAsApp
        }
        guard fileManager.isWritableFile(atPath: target.deletingLastPathComponent().path),
              fileManager.isWritableFile(atPath: target.path) else {
            throw Failure.notWritable
        }
    }

    /// Returns nil on success.
    private func installArchive(at archive: URL, replacing target: URL, currentVersion: String) -> Failure? {
        guard let work = try? fileManager.url(
            for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: target, create: true
        ) else { return .unpack }
        defer { try? fileManager.removeItem(at: work) }

        guard run("/usr/bin/ditto", ["-x", "-k", archive.path, work.path]) else { return .unpack }

        let newApp = work.appendingPathComponent(target.lastPathComponent)
        guard let info = Bundle(url: newApp)?.infoDictionary,
              info["CFBundleIdentifier"] as? String == Bundle.main.bundleIdentifier,
              let version = info["CFBundleShortVersionString"] as? String,
              UpdateCheckService.isVersion(version, newerThan: currentVersion),
              run("/usr/bin/codesign", ["--verify", "--deep", newApp.path]) else {
            return .invalidApp
        }
        _ = run("/usr/bin/xattr", ["-dr", "com.apple.quarantine", newApp.path])

        do {
            // Swaps the bundles in place; macOS keeps the running process alive until it quits.
            _ = try fileManager.replaceItemAt(target, withItemAt: newApp)
        } catch {
            return .replace
        }
        return nil
    }

    private func run(_ tool: String, _ arguments: [String]) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: tool)
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }

    /// Waits for this process to exit, then opens the new copy.
    private static func relaunch(_ app: URL) {
        let pid = ProcessInfo.processInfo.processIdentifier
        let script = "while /bin/kill -0 \(pid) 2>/dev/null; do /bin/sleep 0.2; done; /usr/bin/open \"$0\""
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", script, app.path]
        try? process.run()
        NSApp.terminate(nil)
    }
}
