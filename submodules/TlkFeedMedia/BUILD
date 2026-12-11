load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# The chat feed's media bubbles on our own drawer (S2a step 1, task t-telenok-ui-s2a-messages): one photo without a
# caption, behind an internal switch, off by default (`TlkFeedMediaSwitch.isEnabled`). The content decision and the
# arithmetic are TlkFeedCore's (pure, host-tested); this is the adapter from the chat's list item and the list node.
# Swift 5 language mode: it subclasses the chat's list item view (AsyncDisplayKit) and reads the chat's model, which
# are not annotated for strict concurrency. Its operating manual is CLAUDE.md here.
swift_library(
    name = "TlkFeedMedia",
    module_name = "TlkFeedMedia",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkFeedCore:TlkFeedCore",
        "//submodules/TlkModel:TlkModel",
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/Display:Display",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TelegramPresentationData:TelegramPresentationData",
        "//submodules/AccountContext:AccountContext",
        "//submodules/PhotoResources:PhotoResources",
        "//submodules/ChatMessageBackground:ChatMessageBackground",
        "//submodules/TelegramUI/Components/ChatControllerInteraction:ChatControllerInteraction",
        "//submodules/TelegramUI/Components/Chat/ChatHistoryEntry:ChatHistoryEntry",
        "//submodules/TelegramUI/Components/Chat/ChatMessageItem:ChatMessageItem",
        "//submodules/TelegramUI/Components/Chat/ChatMessageItemCommon:ChatMessageItemCommon",
        "//submodules/TelegramUI/Components/Chat/ChatMessageItemView:ChatMessageItemView",
        "//submodules/TelegramUI/Components/Chat/ChatMessageBubbleContentNode:ChatMessageBubbleContentNode",
        "//submodules/TelegramUI/Components/Chat/ChatMessageDateAndStatusNode:ChatMessageDateAndStatusNode",
    ],
    visibility = [
        "//visibility:public",
    ],
)
