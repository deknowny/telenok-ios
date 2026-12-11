load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# The app's bundle and its image sets (`getAppBundle()`, `UIImage(bundleImageName:)`) in Swift; was the stock
# objc_library AppBundle.m (objc-audit 3). The Swift spelling is unchanged, so its readers do not change.
swift_library(
    name = "AppBundle",
    module_name = "AppBundle",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)
