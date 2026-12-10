load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok: the message-tails switch's default and stored form (Foundation only), apart so a host test links it.
swift_library(
    name = "TelenokMessageTails",
    module_name = "TelenokMessageTails",
    srcs = glob([
        "MessageTails/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "TelenokMessageTailsTests",
    srcs = glob(["MessageTailsTests/*.swift"]),
    copts = ["-warnings-as-errors"],
    deps = [":TelenokMessageTails"],
)

swift_library(
    name = "TelegramUIPreferences",
    module_name = "TlkPrefs",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokMessageTails",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TlkNearby:TlkNearby",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
    ],
    visibility = [
        "//visibility:public",
    ],
)
