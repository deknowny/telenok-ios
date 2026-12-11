// swift-tools-version:5.9
import PackageDescription

// Host-buildable package for TlkSqlite: the Swift page-encrypting SQLite VFS
// backed by the *system* SQLite (libsqlite3 from the SDK), plus host unit tests.
// The in-app build is driven by Bazel (see BUILD); this manifest exists so the
// VFS and its tests run with `swift test` on the Mac without Bazel/sim.
let package = Package(
    name: "TlkSqlite",
    platforms: [.macOS(.v12), .iOS(.v15)],
    products: [
        .library(name: "TlkSqliteVFS", targets: ["TlkSqliteVFS"]),
        .library(name: "CTlkSqlite", targets: ["CTlkSqlite"]),
    ],
    targets: [
        .systemLibrary(name: "CTlkSqlite", path: "Sources/CTlkSqlite/include"),
        .target(
            name: "TlkSqliteVFS",
            dependencies: ["CTlkSqlite"],
            linkerSettings: [.linkedLibrary("sqlite3")]
        ),
        .testTarget(
            name: "TlkSqliteVFSTests",
            dependencies: ["TlkSqliteVFS", "CTlkSqlite"],
            linkerSettings: [.linkedLibrary("sqlite3")]
        ),
    ]
)
