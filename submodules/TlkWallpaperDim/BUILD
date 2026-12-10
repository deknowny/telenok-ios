load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The wallpaper's dimming in the dark theme (stock WallpaperBackgroundNodeImpl.updateDimming) as a pure function, and the
# edge's copy of it: Foundation only, so it is tested on the Mac host.
swift_library(
    name = "TlkWallpaperDim",
    module_name = "TlkWallpaperDim",
    srcs = glob([
        "Model/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

swift_test(
    name = "TlkWallpaperDimTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkWallpaperDim",
    ],
)
