load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The network state of an account in Swift — keys and salts per datacenter, auth tokens, addresses, schemes and
# their failure stats, server public keys, time difference — in place of the data part of MtProtoKit's MTContext
# and its MTKeychain records (OD-342, plan 1.1 step 3; the map: the migration notes).
# Foundation only, a leaf: TelegramCore and MTProtoRustEngine move onto it next.
swift_library(
    name = "TlkNetContext",
    module_name = "TlkNetContext",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkNetContext:TlkNetContextTests`.
swift_test(
    name = "TlkNetContextTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkNetContext",
    ],
)
