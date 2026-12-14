import AppKit
import CryptoKit

/// Downloads the latest release and replaces the running app with it, then relaunches.
///
/// The download goes through URLSession, so the new copy carries no quarantine flag and
/// Gatekeeper doesn't ask the user to approve it again in Privacy & Security.
/// The archive must carry an Ed25519 signature (`SaaWaSaa.zip.sig`, made in the release workflow
/// with `Scripts/update-signing.swift`) that matches `publicKey`; otherwise nothing is installed.
/// On any failure the caller falls back to opening the releases page.
final class UpdateInstaller {
    static let archiveURL = URL(string: "https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa.zip")!
    static let signatureURL = URL(string: "https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa.zip.sig")!
    /// Public half of the SAAWASAA_UPDATE_KEY repository secret.
    static let publicKey = "+e3X0FRo8OKMPi4faaDq/zxpFYkhEAvMSiSOaCy447M="

    enum Failure: Error {
        case notInstalledAsApp
        case notWritable
        case download
        case badSignature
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

        fetch(Self.signatureURL) { [self] signature in
            guard let signature else {
                DispatchQueue.main.async { completion(.download) }
                return
            }
            fetch(Self.archiveURL) { [self] archive in
                let result: Failure? = archive.map {
                    installArchive($0, signature: signature, replacing: target, currentVersion: currentVersion)
                } ?? .download
                DispatchQueue.main.async {
                    if let result { completion(result) } else { Self.relaunch(target) }
                }
            }
        }
    }

    private func fetch(_ url: URL, completion: @escaping (Data?) -> Void) {
        session.dataTask(with: URLRequest(url: url, timeoutInterval: 120)) { data, response, _ in
            let ok = (response as? HTTPURLResponse)?.statusCode == 200
            completion(ok ? data : nil)
        }.resume()
    }

    /// True when `signature` (base64, as written by `update-signing.swift sign`) signs `data` with `publicKey`.
    static func isSigned(_ data: Data, signature: Data, publicKey: String = publicKey) -> Bool {
        guard let keyData = Data(base64Encoded: publicKey),
              let key = try? Curve25519.Signing.PublicKey(rawRepresentation: keyData),
              let text = String(data: signature, encoding: .utf8),
              let raw = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return false
        }
        return key.isValidSignature(raw, for: data)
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
    private func installArchive(_ archive: Data, signature: Data, replacing target: URL, currentVersion: String) -> Failure? {
        guard Self.isSigned(archive, signature: signature) else { return .badSignature }
        guard let work = try? fileManager.url(
            for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: target, create: true
        ) else { return .unpack }
        defer { try? fileManager.removeItem(at: work) }

        let zip = work.appendingPathComponent("SaaWaSaa.zip")
        guard (try? archive.write(to: zip)) != nil,
              run("/usr/bin/ditto", ["-x", "-k", zip.path, work.path]) else { return .unpack }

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
