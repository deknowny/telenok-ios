// swift-tools-version: 5.9
import PackageDescription

// Test-only here: Bazel builds the app from `BUILD`. The InputDec engine, its kernel, the engine editor and
// their test oracles were removed in telenok-uniq (OD-349/OD-350).
let package = Package(
    name: "RichTextEditor",
    platforms: [.iOS(.v13), .macOS(. v10_13)],
    products: [
        .library(name: "RichTextEditorCore", targets: ["RichTextEditorCore"]),
        .library(name: "RichTextEditorUIKit", targets: ["RichTextEditorUIKit"]),
    ],
    dependencies: [
        .package(path: "../../../MosaicLayout"),
    ],
    targets: [
        .target(name: "RichTextEditorCore"),
        .testTarget(name: "RichTextEditorCoreTests", dependencies: ["RichTextEditorCore"]),
        .target(name: "RichTextEditorUIKit", dependencies: [
            "RichTextEditorCore",
            .product(name: "MosaicLayout", package: "MosaicLayout"),
        ], resources: [.process("Resources/Media.xcassets")]),
        .testTarget(name: "RichTextEditorUIKitTests", dependencies: [
            "RichTextEditorUIKit",
        ]),
    ]
)
