load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "GlobalControlPanelsContext",
    module_name = "Siramoz",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramCore",
        "//submodules/TelegramStringFormatting",
        "//submodules/AccountContext",
        "//submodules/TelegramUIPreferences",
        "//submodules/TelegramCallsUI",
        "//submodules/Display",
        "//submodules/UndoUI",
        "//submodules/TlkNearby:TlkNearby",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# For //submodules/TelenokStrip:TelenokStripTests (OD-340: no purchase, no Passport capture).
exports_files(["Sources/GlobalControlPanelsContext.swift"])
