load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's picked-media models: the ordered selection and the per-item send options (caption, timer, spoiler,
# price, cover, live photo mode, edited thumbnail) instead of LegacyComponents' TGMediaSelectionContext /
# TGMediaEditingContext (plan O3.6, group 13). Foundation only, Swift 6, host-tested.
swift_library(
    name = "TlkMediaPick",
    module_name = "TlkMediaPick",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkMediaPick:TlkMediaPickTests`.
swift_test(
    name = "TlkMediaPickTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkMediaPick",
    ],
)
