load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "BundleIconComponent",
    module_name = "Fimevuvi",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/ComponentFlow:ComponentFlow",
        "//submodules/AppBundle:AppBundle",
        "//submodules/Display:Display",
    ],
    visibility = [
        "//visibility:public",
    ],
)
