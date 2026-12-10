load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load(
    "@build_bazel_rules_apple//apple:resources.bzl",
    "apple_resource_bundle",
)
load(
    "//build-system/bazel-utils:plist_fragment.bzl",
    "plist_fragment",
)

filegroup(
    name = "LiquidGlassShapesMetalSources",
    srcs = glob([
        "Metal/**/*.metal",
    ]),
    visibility = ["//visibility:public"],
)

plist_fragment(
    name = "LiquidGlassShapesMetalSourcesBundleInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.LiquidGlassShapesMetalSources</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>LiquidGlassShapes</string>
    """
)

apple_resource_bundle(
    name = "LiquidGlassShapesMetalSourcesBundle",
    # In the app as TlkGlassShaders.bundle: a name of Telenok's own, looked up by that name.
    bundle_name = "TlkGlassShaders",
    infoplists = [
        ":LiquidGlassShapesMetalSourcesBundleInfoPlist",
    ],
    resources = [
        ":LiquidGlassShapesMetalSources",
    ],
)

swift_library(
    name = "LiquidGlassShapes",
    module_name = "Fuzaka",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":LiquidGlassShapesMetalSourcesBundle",
    ],
    deps = [
        "//submodules/Display",
        "//submodules/MetalEngine",
        "//submodules/TelegramUI/Components/GlassBackgroundComponent",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# TelenokStripTests (TelenokBundleNamesTests) reads these.
exports_files(["BUILD", "Sources/LiquidGlassShapesPipelines.swift"])
