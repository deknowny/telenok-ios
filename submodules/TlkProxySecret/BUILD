load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# MTProxy secrets of links, QR codes and the proxy settings in Swift, in place of MtProtoKit's MTProxySecret
# (OD-342, plan 1.1; the map: the migration notes). Foundation only, a leaf: UrlHandling, QrCodeUI,
# SettingsUI and TelegramUI's OpenUrl use it without MtProtoKit.
swift_library(
    name = "TlkProxySecret",
    module_name = "TlkProxySecret",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkProxySecret:TlkProxySecretTests`.
swift_test(
    name = "TlkProxySecretTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkProxySecret",
    ],
)
