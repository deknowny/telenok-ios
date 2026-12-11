load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Backup address discovery in Swift (OD-342, plan 1.1 step 3; the map: the migration notes): the
# signed backup config (DNS TXT over HTTPS, CloudKit) in place of MtProtoKit's MTIPDataDecode/MTBackupDatacenterData,
# and the discovery run of MTContext + MTBackupAddressSignals over TlkNetState. A leaf: `help.getConfig` at a backup
# address is a closure the network engine (mthell) gives.
swift_library(
    name = "TlkNetBackup",
    module_name = "TlkNetBackup",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkNetContext:TlkNetContext",
        "//submodules/TlkWireCrypto:TlkWireCrypto",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkNetBackup:TlkNetBackupTests`.
swift_test(
    name = "TlkNetBackupTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkNetBackup",
        "//submodules/TlkNetContext:TlkNetContext",
    ],
)
