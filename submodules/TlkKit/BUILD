load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own UI kit (S0, the UI plan's variant B; docs/tlk-kit.md). Core: palettes, text sizes, the list's content
# and geometry (the old item list's numbers), the navigation's motion and swipe-back rules. Foundation, Core
# Graphics and Core Text only, Swift 6 language mode, so it is tested on the Mac host.
swift_library(
    name = "TlkKit",
    module_name = "TlkKit",
    srcs = glob([
        "Core/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The UIKit side: text lines, list rows and the list, the screen base, the image view and the navigation container.
# Swift 6 language mode.
swift_library(
    name = "TlkKitUI",
    module_name = "TlkKitUI",
    srcs = glob([
        "UI/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkKit",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The seam to the old UI: the theme as a palette, a kit screen inside the old navigation and an old screen inside
# the kit's container. Swift 5 like the modules it talks to; it goes away with them.
swift_library(
    name = "TlkKitBridge",
    module_name = "TlkKitBridge",
    srcs = glob([
        "Bridge/**/*.swift",
    ]),
    deps = [
        ":TlkKit",
        ":TlkKitUI",
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/Display:Display",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramPresentationData:TelegramPresentationData",
        "//submodules/ItemListUI:ItemListUI",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkKit:TlkKitTests`.
swift_test(
    name = "TlkKitTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkKit",
    ],
)
