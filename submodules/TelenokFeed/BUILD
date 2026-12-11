load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# Telenok's feed: the For you source from Telenok's feed server, the «Лента» tab's look and its settings page.
swift_library(
    name = "TelenokFeed",
    module_name = "TelenokFeed",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramCore",
        "//submodules/TelenokFeedProtocol",
        "//submodules/TelenokCallRelay",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The feed's sources, for TelenokStrip's guard test (the feed bot signs in and carries the fallback, it does not take
# posts from the app; owner 01.12, hub 15266).
filegroup(
    name = "feed_sources",
    srcs = glob(["Sources/*.swift"]),
    visibility = ["//visibility:public"],
)
