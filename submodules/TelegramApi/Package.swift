// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "TelegramApi",
    platforms: [.macOS(.v10_13)],
    products: [
        .library(name: "TelegramApi", targets: ["TelegramApi"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "TelegramApi",
            // Sources/SwiftPMGenerated (and Tests/SwiftPMGenerated) hold the generated sources,
            // written by generate-swiftpm.sh and gitignored: run it before building. Bazel
            // generates its own.
            path: "Sources"),
        .testTarget(
            name: "TelegramApiTests",
            dependencies: ["TelegramApi"],
            path: "Tests",
            linkerSettings: [.linkedLibrary("z")]),
    ]
)
