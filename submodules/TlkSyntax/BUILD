load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")
load(
    "@build_bazel_rules_apple//apple:resources.bzl",
    "apple_resource_bundle",
)
load("//build-system/bazel-utils:plist_fragment.bzl",
    "plist_fragment",
)

# Code-block highlighting, our own Swift engine over ICU (NSRegularExpression) with Prism's grammars
# (Resources/grammars.dat). Replaces the stock libprisma C++ engine and boost_regex
# (third-party/libprisma, third-party/boost_regex @telenok-main). The engine is Foundation only and tested on
# the Mac host; Syntaxer/SyntaxterTheme (UIKit) are the app-facing calls, as the stock ObjC ones were.

plist_fragment(
    name = "TlkSyntaxInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>me.telenok.bundle.TlkSyntax</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>TlkSyntax</string>
    """
)

apple_resource_bundle(
    name = "TlkSyntaxBundle",
    # In the app as TlkSyntax.bundle, looked up by that name (Sources/Syntaxer.swift).
    bundle_name = "TlkSyntax",
    infoplists = [
        ":TlkSyntaxInfoPlist",
    ],
    resources = [
        "Resources/grammars.dat",
    ],
)

swift_library(
    name = "TlkSyntax",
    module_name = "TlkSyntax",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    data = [
        ":TlkSyntaxBundle",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkSyntax:TlkSyntaxTests`.
# Tests/golden.txt is the old C++ engine's output for Tests/corpus.txt.
swift_test(
    name = "TlkSyntaxTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    data = [
        "Resources/grammars.dat",
        "Tests/corpus.txt",
        "Tests/golden.txt",
    ],
    deps = [
        ":TlkSyntax",
    ],
)

# TelenokStripTests (TelenokBundleNamesTests) reads these.
exports_files(["BUILD", "Sources/Syntaxer.swift"])
