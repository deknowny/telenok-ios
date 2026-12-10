load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The core's account circle (K7, docs/core-circle.md): contacts (the server list, adding and deleting, the device
# address book imported only with the user's explicit consent), privacy (who sees what, phone discovery, the account's
# self-destruct period), the block list, and the account's own profile (name, bio, username). The network is a
# protocol (TlkCircleTransport) the mthell path implements on step 2. Foundation only, Swift 6 language
# mode, so it is tested on the Mac host. Behind TlkCircleSwitch (off).
swift_library(
    name = "TlkCircle",
    module_name = "TlkCircle",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkCircle:TlkCircleTests`.
swift_test(
    name = "TlkCircleTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkCircle",
    ],
)
