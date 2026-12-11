load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "TelegramVoip",
    module_name = "Vokibup",
    srcs = glob([
        "Sources/**/*.swift",
    ], exclude = [
        "Sources/macOS/**/*",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TelegramUIPreferences:TelegramUIPreferences",
        "//submodules/TelenokRustMedia",
        "//submodules/ManagedFile",
        "//submodules/AppBundle",
        "//submodules/TelenokCallRelay",
        "//submodules/TelenokCallPQ",
        "//submodules/TelenokRustCalls",
        "//submodules/TelenokRustCalls:TelenokRustCallsCore",
    ],
    visibility = [
        "//visibility:public",
    ],
)
