load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load("@build_bazel_rules_apple//apple:ios.bzl", "ios_unit_test")
load("@build_bazel_rules_apple//apple/testing/default_runner:ios_test_runner.bzl", "ios_test_runner")

# OD-340: message widgets are behind //build-system:telenokMessageWidgets (off by default). Off, this module is the
# stub in Stub/: the same public names, a neutral "not supported" line in the bubble, and none of the widget runtime
# (WidgetRuntime, quickjs-ng, twidget, gumbo, widget-sandbox) linked.
WIDGET_DEPS = [
    "//submodules/Display",
    "//submodules/UndoUI",
    "//submodules/AsyncDisplayKit",
    "//submodules/SSignalKit/SwiftSignalKit",
    "//submodules/TelegramCore",
    "//submodules/TelegramPresentationData",
    "//submodules/TelegramUIPreferences",
    "//submodules/AccountContext",
    "//submodules/PresentationDataUtils",
    "//submodules/TelegramUI/Components/Chat/ChatMessageBubbleContentNode",
    "//submodules/TelegramUI/Components/Chat/ChatMessageDateAndStatusNode",
    "//submodules/TelegramUI/Components/Chat/ChatMessageItemCommon",
    "//submodules/TelegramUI/Components/ChatControllerInteraction",
    "//submodules/TelegramUI/Components/MessageWidget/MessageWidget",
    "//submodules/TelegramUI/Components/MessageWidget/MessageWidgetStorage",
    "//submodules/TelegramUI/Components/UnsupportedContentPill",
    "//submodules/TextSelectionNode",
    "//submodules/WallpaperBackgroundNode",
]

STUB_DEPS = [
    "//submodules/Display",
    "//submodules/AsyncDisplayKit",
    "//submodules/TelegramCore",
    "//submodules/TelegramPresentationData",
    "//submodules/AccountContext",
    "//submodules/TelegramUI/Components/Chat/ChatMessageBubbleContentNode",
    "//submodules/TelegramUI/Components/Chat/ChatMessageItemCommon",
    "//submodules/TelenokStrip",
]

WIDGET_SRCS = glob(["Sources/**/*.swift"])

STUB_SRCS = glob(["Stub/**/*.swift"])

swift_library(
    name = "ChatMessageWidgetBubbleContentNode",
    module_name = "Pufono",
    srcs = select({
        "//build-system:messageWidgetsEnabled": WIDGET_SRCS,
        "//conditions:default": STUB_SRCS,
    }),
    copts = [
        "-warnings-as-errors",
    ],
    deps = select({
        "//build-system:messageWidgetsEnabled": WIDGET_DEPS,
        "//conditions:default": STUB_DEPS,
    }),
    visibility = [
        "//visibility:public",
    ],
)

exports_files(["BUILD"])

swift_library(
    name = "ChatMessageWidgetBubbleContentNodeTestsLib",
    testonly = True,
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":ChatMessageWidgetBubbleContentNode",
        "//submodules/AccountContext",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramCore",
        "//submodules/TelegramPresentationData",
        "//submodules/TelegramUIPreferences",
        "//submodules/TelegramUI/Components/Chat/ChatMessageItemCommon",
        "//submodules/TelegramUI/Components/MessageWidget/MessageWidget",
    ],
)

ios_test_runner(
    name = "ChatMessageWidgetBubbleContentNodeTestRunner",
    device_type = "iPhone 17",
    os_version = "26.5",
)

ios_unit_test(
    name = "ChatMessageWidgetBubbleContentNodeTests",
    minimum_os_version = "15.0",
    runner = ":ChatMessageWidgetBubbleContentNodeTestRunner",
    deps = [
        ":ChatMessageWidgetBubbleContentNodeTestsLib",
    ],
    visibility = [
        "//visibility:public",
    ],
)
