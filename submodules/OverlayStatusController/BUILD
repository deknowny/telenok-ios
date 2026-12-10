load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

filegroup(
    name = "OverlayStatusControllerResources",
    srcs = glob([
        "Resources/**/*",
    ], exclude = ["Resources/**/.*"]),
    visibility = ["//visibility:public"],
)

swift_library(
    name = "OverlayStatusController",
    module_name = "Lotevarus",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/Display:Display",
        "//submodules/TlkHud:TlkHud",
    ],
    visibility = [
        "//visibility:public",
    ],
)
