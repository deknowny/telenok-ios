load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load(
    "@build_bazel_rules_apple//apple:resources.bzl",
    "apple_resource_bundle",
    "apple_resource_group",
)
load("//build-system/bazel-utils:plist_fragment.bzl",
    "plist_fragment",
)

filegroup(
    name = "WallpaperBackgroundNodeMetalResources",
    srcs = glob([
        "Resources/**/*.metal",
    ]),
    visibility = ["//visibility:public"],
)

plist_fragment(
    name = "WallpaperBackgroundNodeBundleInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.WallpaperBackgroundNode</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>WallpaperBackgroundNode</string>
    """
)

apple_resource_bundle(
    name = "WallpaperBackgroundNodeBundle",
    # In the app as TlkWallShaders.bundle: a name of Telenok's own, looked up by that name.
    bundle_name = "TlkWallShaders",
    infoplists = [
        ":WallpaperBackgroundNodeBundleInfoPlist",
    ],
    resources = [
        ":WallpaperBackgroundNodeMetalResources",
    ],
)

swift_library(
    name = "WallpaperBackgroundNode",
    module_name = "Vivuzo",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":WallpaperBackgroundNodeBundle",
    ],
    deps = [
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/Display:Display",
        "//submodules/GradientBackground:GradientBackground",
        "//submodules/TelegramPresentationData:TelegramPresentationData",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/AccountContext:AccountContext",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/WallpaperResources:WallpaperResources",
        "//submodules/FastBlur:FastBlur",
        "//submodules/Svg:Svg",
        "//submodules/TlkUtils",
        "//submodules/TlkWallpaperDim",
        "//submodules/AppBundle:AppBundle",
        "//submodules/AnimatedStickerNode:AnimatedStickerNode",
        "//submodules/TelegramAnimatedStickerNode:TelegramAnimatedStickerNode",
        "//submodules/Components/HierarchyTrackingLayer:HierarchyTrackingLayer",
        "//submodules/TelegramUI/Components/EdgeEffect",
        "//submodules/ComponentFlow",
        "//submodules/Components/ComponentDisplayAdapters",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# TelenokStripTests (TelenokBundleNamesTests) reads these.
exports_files(["BUILD"])
