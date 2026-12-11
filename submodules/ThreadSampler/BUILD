load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# The debug menu's in-process sampling profiler, in Swift.
# Replaces the stock CpuProfiler (ObjC++), old: submodules/CpuProfiler@c8ddfcb695 (telenok-main).
swift_library(
    name = "ThreadSampler",
    module_name = "ThreadSampler",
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
