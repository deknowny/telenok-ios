load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

swift_library(
    name = "ShareItems",
    module_name = "Karulen",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Postbox:Postbox",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/Display:Display",
        "//submodules/TelegramUI/Components/MediaEditor",
        "//submodules/TelegramUI/Components/Resources/FetchVideoMediaResource",
        "//submodules/TlkVideoPreset",
        "//submodules/TlkGifVideo",
        "//submodules/LocalMediaResources:LocalMediaResources",
        "//submodules/Pdf:Pdf",
        "//submodules/AccountContext:AccountContext",
        "//submodules/MimeTypes:MimeTypes",
        "//submodules/AudioWaveform:AudioWaveform",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The Share extension's send rules: image Data, the preparation timeout, the log mirror (t-telenok-ios-behavior-audit).
swift_test(
    name = "TlkShareRulesHostTests",
    srcs = [
        "Sources/TlkShareRules.swift",
        "HostTests/TlkShareRulesTests.swift",
    ],
)
