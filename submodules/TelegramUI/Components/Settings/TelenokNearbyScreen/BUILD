load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# The sheet of messages without internet through phones nearby (OD-355): the title, three points and "Turn On",
# after the pattern of ArchiveInfoScreen. Its button turns the switch on (TlkNearby) and the engine wrapper asks for
# Bluetooth and the local network at once, on screen.

swift_library(
    name = "TelenokNearbyScreen",
    module_name = "TelenokNearbyScreen",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/AsyncDisplayKit",
        "//submodules/Display",
        "//submodules/TelegramCore",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/ComponentFlow",
        "//submodules/Components/ViewControllerComponent",
        "//submodules/Components/ComponentDisplayAdapters",
        "//submodules/Components/MultilineTextComponent",
        "//submodules/TelegramPresentationData",
        "//submodules/AccountContext",
        "//submodules/AppBundle",
        "//submodules/Components/SheetComponent",
        "//submodules/PresentationDataUtils",
        "//submodules/Components/SolidRoundedButtonComponent",
        "//submodules/Components/BundleIconComponent",
        "//submodules/TelegramUI/Components/ButtonComponent",
        "//submodules/Markdown",
        "//submodules/TelegramUI/Components/LottieComponent",
        "//submodules/TlkNearby:TlkNearby",
    ],
    visibility = [
        "//visibility:public",
    ],
)
