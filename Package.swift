// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SaaWaSaa",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "SaaWaSaa",
            path: "Sources/SaaWaSaa",
            exclude: ["Resources/Info.plist", "Resources/AppIcon.icns"],
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ],
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Sources/SaaWaSaa/Resources/Info.plist"
                ])
            ]
        ),
    ]
)
