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
    name = "CameraNeoMetalResources",
    srcs = glob([
        "MetalResources/**/*.*",
    ]),
    visibility = ["//visibility:public"],
)

plist_fragment(
    name = "CameraNeoBundleInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.CameraNeo</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>CameraNeo</string>
    """,
)

apple_resource_bundle(
    name = "CameraNeoBundle",
    # In the app as TlkCamRound.bundle: a name of Telenok's own, looked up by that name.
    bundle_name = "TlkCamRound",
    infoplists = [
        ":CameraNeoBundleInfoPlist",
    ],
    resources = [
        ":CameraNeoMetalResources",
    ],
)

swift_library(
    name = "CameraNeo",
    module_name = "Duzoron",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":CameraNeoBundle",
    ],
    deps = [
        "//submodules/AppBundle",
        "//submodules/Camera",
        "//submodules/Display:Display",
        "//submodules/TlkUtils",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Utils/DeviceModel",
        "//submodules/LottieBinding:LottieBinding",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# TelenokStripTests (TelenokBundleNamesTests) reads these.
exports_files(["BUILD", "Sources/RoundVideoFrameProcessor.swift"])
