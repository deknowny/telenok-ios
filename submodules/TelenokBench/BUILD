load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The chat-feed benchmark (M0 of the UI plan, task t-telenok-ui-m0-bench): inert unless the app is launched with
# `-tkbench <scenario>` or `-tkbenchColdStart 1`. Its operating manual is CLAUDE.md here; the runner is
# telenok-scripts/tkbench/tkbench.py.

# Pure arithmetic of the measurements (hitch ratio, frames over 16.7/33 ms, percentiles): no UIKit, host-tested.
swift_library(
    name = "TelenokBenchStats",
    module_name = "TelenokBenchStats",
    srcs = glob(["Stats/**/*.swift"]),
    visibility = ["//visibility:public"],
)

# Host (macOS) test of the arithmetic, in `build.sh host-tests`:
# `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokBench:TelenokBenchStatsTests`.
swift_test(
    name = "TelenokBenchStatsTests",
    srcs = glob(["Tests/*.swift"]),
    deps = [":TelenokBenchStats"],
)

swift_library(
    name = "TelenokBench",
    module_name = "TelenokBench",
    srcs = glob(["Sources/**/*.swift"]),
    deps = [
        ":TelenokBenchStats",
        # The offline account and context the widget harness hosts the real bubbles on (no login, no network).
        "//Tests/ComposerHarness:HarnessAppContext",
        "//submodules/AsyncDisplayKit",
        "//submodules/Display",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramCore",
        "//submodules/TelegramPresentationData",
        "//submodules/TelegramUIPreferences",
        "//submodules/AccountContext",
        "//submodules/ChatPresentationInterfaceState",
        "//submodules/TelegramUI/Components/ChatControllerInteraction",
        "//submodules/TelegramUI/Components/Chat/ChatHistoryEntry",
        "//submodules/TelegramUI/Components/Chat/ChatMessageItem",
        "//submodules/TelegramUI/Components/Chat/ChatMessageItemCommon",
        "//submodules/TelegramUI/Components/Chat/ChatMessageItemImpl",
        "//submodules/TelegramUI/Components/Chat/ChatHistoryListViewBackend",
    ],
    visibility = ["//visibility:public"],
)
