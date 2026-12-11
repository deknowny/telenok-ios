load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "RadialStatusNode",
    module_name = "Remeze",
    srcs = glob([
		"Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/Display:Display",
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/TlkMotion:TlkMotion",
        "//submodules/TlkMotion:TlkMotionUI",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/ManagedAnimationNode:ManagedAnimationNode"
    ],
    visibility = [
        "//visibility:public",
    ],
)
