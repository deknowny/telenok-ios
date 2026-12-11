
load("@rules_cc//cc:objc_library.bzl", "objc_library")
load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# UIKitRuntimeUtils in Swift, file by file (as AsyncDisplayKit, OD-352): the parts already in Swift implement the
# Objective-C headers below (@objc category methods, @_cdecl); no Swift module imports these two, the headers stay
# the API. No Objective-C file is left: Display installs the hooks (tlkInstallUIKitRuntimeHooks) before its first
# window or controller, which is why UIKitRuntimeUtilsHooks is visible to it.
swift_library(
    name = "UIKitRuntimeUtilsRuntime",
    module_name = "UIKitRuntimeUtilsRuntime",
    srcs = glob([
        "Swift/Runtime/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:private",
    ],
)

swift_test(
    name = "UIKitRuntimeUtilsRuntimeTests",
    srcs = glob([
        "Tests/Runtime/**/*.swift",
    ]),
    deps = [
        ":UIKitRuntimeUtilsRuntime",
    ],
)

swift_library(
    name = "UIKitRuntimeUtilsHooks",
    module_name = "UIKitRuntimeUtilsHooks",
    srcs = glob([
        "Swift/Hooks/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":UIKitRuntimeUtilsRuntime",
    ],
    visibility = [
        "//submodules/Display:__pkg__",
    ],
)

objc_library(
    name = "UIKitRuntimeUtils",
    enable_modules = True,
    module_name = "UIKitRuntimeUtils",
    hdrs = glob([
        "Source/UIKitRuntimeUtils/*.h",
    ]),
    includes = [
      "Source",
    ],
    deps = [
        ":UIKitRuntimeUtilsHooks",
    ],
    sdk_frameworks = [
      "Foundation",
      "UIKit",
      "WebKit",
    ],
    visibility = [
        "//visibility:public",
    ],
)
