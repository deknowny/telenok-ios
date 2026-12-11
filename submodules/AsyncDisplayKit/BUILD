load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# AsyncDisplayKit in Swift (OD-352, group 13): the arithmetic on Foundation and Core Graphics only (Mac host test
# below), the display view and layer with their machinery (Core), and the node with the public API (the framework's
# module, last). Core keeps the Objective-C names and selectors of the old headers (@objc(name)), so the runtime sees
# the classes and messages it always did.
swift_library(
    name = "AsyncDisplayKitMath",
    module_name = "TKRenderMath",
    srcs = glob([
        "Swift/Math/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:private",
    ],
)

swift_library(
    name = "AsyncDisplayKitCore",
    module_name = "TKRenderCore",
    srcs = glob([
        "Swift/Core/**/*.swift",
    ]),
    deps = [
        ":AsyncDisplayKitMath",
    ],
    visibility = [
        "//visibility:private",
    ],
)

# The framework itself: ASDisplayNode and the public declarations (Swift/Node), over the parts above. The app's Swift
# imports this module as before; it re-exports AsyncDisplayKitCore (the display view and layer, the async display
# transactions, the pending state). No Objective-C is left (OD-352).
swift_library(
    name = "AsyncDisplayKit",
    module_name = "TKRender",
    srcs = glob([
        "Swift/Node/**/*.swift",
    ]),
    deps = [
        ":AsyncDisplayKitCore",
        ":AsyncDisplayKitMath",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: the Swift arithmetic against the stock's values.
# ./build-input/bazel-9.2.0-darwin-arm64 test //submodules/AsyncDisplayKit:AsyncDisplayKitMathTests
swift_test(
    name = "AsyncDisplayKitMathTests",
    srcs = glob([
        "Tests/Math/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":AsyncDisplayKitMath",
    ],
)
