load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")
load(
    "@build_bazel_rules_apple//apple:resources.bzl",
    "apple_resource_bundle",
    "apple_resource_group",
)
load("//build-system/bazel-utils:plist_fragment.bzl",
    "plist_fragment",
)

filegroup(
    name = "AnimationCompressionMetalResources",
    srcs = glob([
        "Resources/**/*.metal",
    ]),
    visibility = ["//visibility:public"],
)

plist_fragment(
    name = "AnimationCompressionBundleInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.AnimationCompression</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>AnimationCompression</string>
    """
)

apple_resource_bundle(
    name = "AnimationCompressionBundle",
    # In the app as TlkAnimPack.bundle: a name of Telenok's own, looked up by that name.
    bundle_name = "TlkAnimPack",
    infoplists = [
        ":AnimationCompressionBundleInfoPlist",
    ],
    resources = [
        ":AnimationCompressionMetalResources",
    ],
)

swift_library(
    name = "AnimationCompression",
    module_name = "Razaza",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":AnimationCompressionBundle",
    ],
    deps = [
        ":DctHuffman",
        "//submodules/Components/MetalImageView:MetalImageView",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The coefficient planes' Huffman streams in Swift (replaced DctHuffman.cpp, byte for byte with the stock);
# Foundation only, so it is tested on the Mac host.
swift_library(
    name = "DctHuffman",
    module_name = "Nesagu",
    srcs = glob([
        "DctHuffman/Swift/**/*.swift",
    ]),
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test against the stock's streams, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "DctHuffmanTests",
    srcs = glob([
        "DctHuffman/Tests/**/*.swift",
    ]),
    deps = [
        ":DctHuffman",
    ],
)

# TelenokStripTests (TelenokBundleNamesTests) reads these.
exports_files(["BUILD", "Sources/AnimationCompressor.swift"])
