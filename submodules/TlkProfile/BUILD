load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own profile rows (S3, the UI plan's variant B; docs/tlk-profile.md): which rows the information block
# shows from the core's contract (K1) and where every element of a row sits. Foundation and Core Graphics only,
# Swift 6 language mode, so it is tested on the Mac host.
swift_library(
    name = "TlkProfile",
    module_name = "TlkProfile",
    srcs = glob([
        "Model/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkModel:TlkModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The rows drawn with Core Text in UIKit views (TlkProfileFieldView): the bridge into the existing profile screen.
swift_library(
    name = "TlkProfileUI",
    module_name = "TlkProfileUI",
    srcs = glob([
        "UI/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkProfile",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkProfile:TlkProfileTests`.
swift_test(
    name = "TlkProfileTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkProfile",
        "//submodules/TlkModel:TlkModel",
    ],
)
