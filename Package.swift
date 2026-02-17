// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SaaWaSaa",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "SaaWaSaa",
            path: "Sources/SaaWaSaa",
            exclude: ["Resources/Info.plist", "Resources/AppIcon.icns"],
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Sources/SaaWaSaa/Resources/Info.plist"
                ])
            ]
        ),
        .testTarget(
            name: "SaaWaSaaTests",
            dependencies: ["SaaWaSaa"],
            path: "Tests/SaaWaSaaTests"
        ),
    ]
)
