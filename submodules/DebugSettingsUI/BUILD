load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "DebugSettingsUI",
    module_name = "Pinemumom",
    srcs = glob([
		"Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ] + select({
        "//build-system:messageWidgetsEnabled": ["-DTELENOK_MESSAGE_WIDGETS"],
        "//conditions:default": [],
    }),
    deps = [
        "//submodules/BuildConfig:BuildConfig",
        "//submodules/PasscodeCore",
        "//submodules/CrashReporting:CrashReporting",
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Display:Display",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TelegramPresentationData:TelegramPresentationData",
        "//submodules/TelegramUIPreferences:TelegramUIPreferences",
        "//submodules/ItemListUI:ItemListUI",
        "//submodules/PresentationDataUtils:PresentationDataUtils",
        "//submodules/OverlayStatusController:OverlayStatusController",
        "//submodules/UndoUI:UndoUI",
        "//submodules/ContextUI:ContextUI",
        "//submodules/AccountContext:AccountContext",
        "//submodules/AppBundle:AppBundle",
        "//submodules/TlkUtils",
        "//submodules/TelegramVoip",
        "//submodules/TelenokCallPQ",
        "//submodules/ComponentFlow",
        "//submodules/TelegramUI/Components/AlertComponent",
        "//submodules/TelegramUI/Components/AlertComponent/AlertCheckComponent",
        "//submodules/ThreadSampler",
        "//submodules/TelegramUI/Components/MediaEditor/ImageObjectSeparation",
        "//submodules/TelegramUI/Components/MediaEditor/ImageInpainting",
        "//submodules/TelegramUI/Components/FaceScanScreen",
    ] + select({
        # Message widgets (OD-340): the runtime only with --//build-system:telenokMessageWidgets=true.
        "//build-system:messageWidgetsEnabled": [
            "//submodules/TelegramUI/Components/MessageWidget/MessageWidget",
            "//submodules/TelegramUI/Components/MessageWidget/MessageWidgetStress",
        ],
        "//conditions:default": [],
    }),
    visibility = [
        "//visibility:public",
    ],
)

exports_files(["BUILD", "Sources/DebugController.swift"])
