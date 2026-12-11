load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Small utilities moved from Objective-C to Swift (t-telenok-ios-objc-swift-1, stage 1; the audit is
# the migration notes): the seeded random of the decorative layouts (was LokiRng), MetalEngine's
# surface packer (ShelfPack), the call key's emoji (CallsEmoji), the device uptime of the passcode lock
# (MonotonicTime) and the secret chat key picture's cells (EncryptionKeyVisualizationImpl). Foundation only, Swift 6
# language mode, so it is tested on the Mac host.
swift_library(
    name = "TlkUtils",
    module_name = "TlkUtils",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkUtils:TlkUtilsTests`. The expected
# values were computed from the removed Objective-C/C++ code's arithmetic, not from this module.
swift_test(
    name = "TlkUtilsTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkUtils",
    ],
)
