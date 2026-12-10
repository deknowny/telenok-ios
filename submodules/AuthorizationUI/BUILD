load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load(
    "@build_bazel_rules_apple//apple:resources.bzl",
    "apple_resource_bundle",
)
load("//build-system/bazel-utils:plist_fragment.bzl",
    "plist_fragment",
)

# The avatar editor's «Tools» shader (PGPhotoToolComposer on Metal, audit item 3).
filegroup(
    name = "AuthorizationUIMetalResources",
    srcs = glob([
        "MetalResources/**/*.*",
    ]),
    visibility = ["//visibility:public"],
)

plist_fragment(
    name = "AuthorizationUIBundleInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.AuthorizationUI</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>AuthorizationUI</string>
    """
)

apple_resource_bundle(
    name = "AuthorizationUIBundle",
    # In the app as TlkAvatarTools.bundle, looked up by that name (TlkSignUpAvatarToolsRenderer).
    bundle_name = "TlkAvatarTools",
    infoplists = [
        ":AuthorizationUIBundleInfoPlist",
    ],
    resources = [
        ":AuthorizationUIMetalResources",
    ],
)

swift_library(
    name = "AuthorizationUI",
    module_name = "Suzitado",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":AuthorizationUIBundle",
    ],
    deps = [
        # Telenok's own sign-in screens (S7), behind TlkEntrySwitch.
        "//submodules/TlkEntry:TlkEntry",
        "//submodules/TlkEntry:TlkEntryUI",
        # Sign-in on Telenok's core (K6): the flow and its mthell link.
        "//submodules/TlkAccess:TlkAccess",
        "//submodules/TlkAccessLink:TlkAccessLink",
        # The sign-up avatar sheet's stock constants (audit item 3).
        "//submodules/TlkLens:TlkLens",
        # The camera cell's live front preview (TGAttachmentCameraView).
        "//submodules/TlkLens:TlkLensCapture",
        "//submodules/Camera:Camera",
        "//submodules/TlkMotion:TlkMotion",
        "//submodules/TlkMotion:TlkMotionUI",
        "//submodules/AppBundle",
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/Display:Display",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TextFormat:TextFormat",
        "//submodules/Markdown:Markdown",
        "//submodules/TelegramPresentationData:TelegramPresentationData",
        "//submodules/AccountContext:AccountContext",
        "//submodules/CountrySelectionUI:CountrySelectionUI",
        "//submodules/PhoneNumberFormat:PhoneNumberFormat",
        "//submodules/PasswordSetupUI:PasswordSetupUI",
        "//submodules/TelegramNotices:TelegramNotices",
        "//submodules/ProgressNavigationButtonNode:ProgressNavigationButtonNode",
        "//submodules/AnimatedStickerNode:AnimatedStickerNode",
        "//submodules/TelegramAnimatedStickerNode:TelegramAnimatedStickerNode",
        "//submodules/SolidRoundedButtonNode:SolidRoundedButtonNode",
        "//submodules/ImageCompression:ImageCompression",
        "//submodules/QrCode:QrCode",
        "//submodules/PhoneInputNode:PhoneInputNode",
        "//submodules/CodeInputView:CodeInputView",
        "//submodules/DebugSettingsUI:DebugSettingsUI",
        "//submodules/InvisibleInkDustNode:InvisibleInkDustNode",
        "//submodules/AuthorizationUtils:AuthorizationUtils",
        "//submodules/ManagedAnimationNode:ManagedAnimationNode",
        "//submodules/AlertUI:AlertUI",
        "//submodules/TelegramUI/Components/TextNodeWithEntities:TextNodeWithEntities",
        "//submodules/MoreButtonNode:MoreButtonNode",
        "//submodules/ContextUI:ContextUI",
        "//submodules/TelenokStrip",
        "//submodules/TelegramUI/Components/Premium/PremiumCoinComponent",
        "//submodules/TelegramUI/Components/PlainButtonComponent",
        "//submodules/Utils/DeviceModel",
        "//submodules/PresentationDataUtils",
        "//submodules/TelegramUI/Components/GlassBarButtonComponent",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# For //submodules/TelenokStrip:TelenokStripTests (OD-340: no purchase, no Passport capture).
exports_files(["BUILD", "Sources/AuthorizationSequenceController.swift", "Sources/TlkSignUpAvatarToolsRenderer.swift"])
