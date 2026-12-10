
load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

filegroup(
    name = "LaunchScreen",
    srcs = [
        "Base.lproj/LaunchScreen.xib",
    ],
    visibility = ["//visibility:public"],
)

swift_library(
    name = "Main",
    module_name = "TestAppMain",
    srcs = [
        "Main/TestAppMain.swift",
    ],
    visibility = ["//visibility:public"],
)
