load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "SemanticStatusNode",
    module_name = "Lasizoniv",
    srcs = glob([
		"Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/Display:Display",
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/TlkUtils",
        "//submodules/LottieBinding:LottieBinding",
        "//submodules/AppBundle:AppBundle",
        "//submodules/ManagedAnimationNode:ManagedAnimationNode",
        "//submodules/Components/HierarchyTrackingLayer",
    ],
    visibility = [
        "//visibility:public",
    ],
)
