// Ed25519 signing for the macOS in-app updater (see UpdateInstaller.swift).
//
//   swift Scripts/update-signing.swift keygen
//       Prints a new private key (base64) on stdout and its public key on stderr.
//       Store the private key as the SAAWASAA_UPDATE_KEY repository secret and paste the
//       public key into UpdateInstaller.publicKey.
//
//   SAAWASAA_UPDATE_KEY=... swift Scripts/update-signing.swift sign SaaWaSaa.zip
//       Writes SaaWaSaa.zip.sig (base64 signature of the file's bytes).
import CryptoKit
import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

let args = CommandLine.arguments
switch args.count > 1 ? args[1] : "" {
case "keygen":
    let key = Curve25519.Signing.PrivateKey()
    print(key.rawRepresentation.base64EncodedString())
    FileHandle.standardError.write(Data("public key: \(key.publicKey.rawRepresentation.base64EncodedString())\n".utf8))

case "sign" where args.count == 3:
    guard let encoded = ProcessInfo.processInfo.environment["SAAWASAA_UPDATE_KEY"],
          let raw = Data(base64Encoded: encoded.trimmingCharacters(in: .whitespacesAndNewlines)),
          let key = try? Curve25519.Signing.PrivateKey(rawRepresentation: raw) else {
        fail("SAAWASAA_UPDATE_KEY is missing or not a base64 Ed25519 private key")
    }
    guard let data = FileManager.default.contents(atPath: args[2]) else { fail("cannot read \(args[2])") }
    let signature = try key.signature(for: data)
    try Data(signature.base64EncodedString().utf8).write(to: URL(fileURLWithPath: args[2] + ".sig"))
    print("public key: \(key.publicKey.rawRepresentation.base64EncodedString())")
    print("signed \(args[2]) -> \(args[2]).sig")

default:
    fail("usage: update-signing.swift keygen | sign <file>")
}
