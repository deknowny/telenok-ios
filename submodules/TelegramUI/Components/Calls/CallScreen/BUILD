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
    name = "CallScreenMetalSources",
    srcs = glob([
        "Metal/**/*.metal",
    ]),
    visibility = ["//visibility:public"],
)

plist_fragment(
    name = "CallScreenMetalSourcesBundleInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.CallScreenMetalSources</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>CallScreen</string>
    """
)

apple_resource_bundle(
    name = "CallScreenMetalSourcesBundle",
    # In the app as TlkCallShaders.bundle: a name of Telenok's own, looked up by that name.
    bundle_name = "TlkCallShaders",
    infoplists = [
        ":CallScreenMetalSourcesBundleInfoPlist",
    ],
    resources = [
        ":CallScreenMetalSources",
    ],
)

filegroup(
    name = "Assets",
    srcs = glob(["CallScreenAssets.xcassets/**"]),
    visibility = ["//visibility:public"],
)

swift_library(
    name = "CallScreen",
    module_name = "Befura",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":CallScreenMetalSourcesBundle",
    ],
    deps = [
        "//submodules/TlkRing:TlkRing",
        "//submodules/Display",
        "//submodules/MetalEngine",
        "//submodules/ComponentFlow",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramUI/Components/AnimatedTextComponent",
        "//submodules/Components/MultilineTextComponent",
        "//submodules/AppBundle",
        "//submodules/UIKitRuntimeUtils",
        "//submodules/TelegramPresentationData",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# TelenokStripTests (TelenokBundleNamesTests) reads these.
exports_files(["BUILD", "Sources/CallScreen.swift"])
