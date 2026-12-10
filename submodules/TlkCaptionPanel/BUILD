load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# Telenok's caption panel protocol instead of LegacyComponents' TGCaptionPanelView (plan O3.6, group 13).
swift_library(
    name = "TlkCaptionPanel",
    module_name = "TlkCaptionPanel",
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
