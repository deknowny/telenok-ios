load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "AnimationUI",
    module_name = "Tabemifof",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/LottieBinding:LottieBinding",
        "//submodules/lottie-ios:Lottie",
        "//submodules/TlkUtils",
        "//submodules/AppBundle:AppBundle",
        "//submodules/Display:Display",
    ],
    visibility = [
        "//visibility:public",
    ],
)
