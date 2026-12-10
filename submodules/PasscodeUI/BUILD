load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "PasscodeUI",
    module_name = "Koruka",
    srcs = glob([
		"Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/AsyncDisplayKit",
        "//submodules/Display",
        "//submodules/ComponentFlow",
        "//submodules/ContextUI",
        "//submodules/TelegramUI/Components/GlassBackgroundComponent",
        "//submodules/TelegramUI/Components/PasscodeKeyboardComponent",
        "//submodules/TelegramCore",
        "//submodules/TelegramPresentationData",
        "//submodules/PresentationDataUtils",
        "//submodules/TelegramUIPreferences",
        "//submodules/AccountContext",
        "//submodules/LocalAuth",
        "//submodules/TlkMotion:TlkMotion",
        "//submodules/TlkMotion:TlkMotionUI",
        "//submodules/TelegramStringFormatting",
        "//submodules/ImageBlur",
        "//submodules/AppBundle",
        "//submodules/PasscodeInputFieldNode",
        "//submodules/TlkUtils",
        "//submodules/GradientBackground",
        "//submodules/PasscodeCore",
    ],
    visibility = [
        "//visibility:public",
    ],
)
