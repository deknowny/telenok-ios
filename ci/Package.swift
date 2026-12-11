// swift-tools-version: 6.0
import PackageDescription

let suites = ["TlkRing", "TlkMotion", "TlkMicGesture", "TlkSlider"]

let package = Package(
    name: "SnapshotHostTests",
    platforms: [.macOS(.v14)],
    targets: suites.flatMap { module in
        [
            .target(name: module, path: "\(module)/Model"),
            .testTarget(name: "\(module)Tests", dependencies: [.byName(name: module)], path: "\(module)/Tests"),
        ]
    }
)
