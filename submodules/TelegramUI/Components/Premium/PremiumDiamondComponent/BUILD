load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load(
    "@build_bazel_rules_apple//apple:resources.bzl",
    "apple_resource_bundle",
)
load("//build-system/bazel-utils:plist_fragment.bzl",
    "plist_fragment",
)

filegroup(
    name = "PremiumDiamondComponentMetalResources",
    srcs = glob([
        "MetalResources/**/*.*",
    ]),
    visibility = ["//visibility:public"],
)

plist_fragment(
    name = "PremiumDiamondComponentBundleInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.PremiumDiamondComponent</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>StoryPeerList</string>
    """
)

apple_resource_bundle(
    name = "PremiumDiamondComponentBundle",
    # In the app as TlkGemShaders.bundle: a name of Telenok's own, looked up by that name.
    bundle_name = "TlkGemShaders",
    infoplists = [
        ":PremiumDiamondComponentBundleInfoPlist",
    ],
    resources = [
        ":PremiumDiamondComponentMetalResources",
    ],
)

swift_library(
    name = "PremiumDiamondComponent",
    module_name = "Fomezir",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":PremiumDiamondComponentBundle",
    ],
    deps = [
        "//submodules/Display",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/MetalEngine",
        "//submodules/ComponentFlow",
        "//submodules/TelegramPresentationData",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# TelenokStripTests (TelenokBundleNamesTests) reads these.
exports_files(["BUILD", "Sources/InteractiveDiamond/DiamondRenderer.swift"])
