load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own sign-in screens (S7, the UI plan's variant B; docs/tlk-entry.md): what each screen shows, where every
# element sits and the rules its fields follow. Foundation, Core Graphics and Core Text only, Swift 6 language mode,
# so it is tested on the Mac host.
swift_library(
    name = "TlkEntry",
    module_name = "TlkEntry",
    srcs = glob([
        "Model/**/*.swift",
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

# The screens drawn with SwiftUI inside UIKit views (TlkEntryPasswordView, TlkEntryNameView): the bridge into the
# sign-in sequence.
swift_library(
    name = "TlkEntryUI",
    module_name = "TlkEntryUI",
    srcs = glob([
        "UI/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkEntry",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkEntry:TlkEntryTests`.
swift_test(
    name = "TlkEntryTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkEntry",
    ],
)
