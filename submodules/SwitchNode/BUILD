load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "SwitchNode",
    module_name = "Mofunipug",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
    	"//submodules/AsyncDisplayKit:AsyncDisplayKit",
	    "//submodules/Display:Display",
	    "//submodules/TlkMotion:TlkMotion",
    ],
    visibility = [
        "//visibility:public",
    ],
)
