load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "UrlHandling",
    module_name = "Petaze",
    srcs = glob([
		"Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TlkProxySecret:TlkProxySecret",
        "//submodules/AccountContext:AccountContext",
        "//submodules/TelegramUIPreferences:TelegramUIPreferences",
        "//submodules/TelegramNotices:TelegramNotices",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The link parsing, for TelenokStrip's guard test (no route to a screen OD-340 removed).
filegroup(
    name = "link_routing_sources",
    srcs = ["Sources/UrlHandling.swift"],
    visibility = ["//visibility:public"],
)
