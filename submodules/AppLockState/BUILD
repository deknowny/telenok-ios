load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "AppLockState",
    module_name = "Rusisa",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    deps = [
        "//submodules/TlkUtils",
    ],
    visibility = [
        "//visibility:public",
    ],
)
