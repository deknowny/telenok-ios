load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# A voice message or a round video the person taps to download while phones nearby carry the phone (OD-355, backlog
# 1.0 item 12): a download that stops moving is given up with a short hint instead of a spinner that never stops.
# The rules are TlkNearbyFetchWatch (host-tested in TlkNearbyTests).

swift_library(
    name = "TelenokNearbyMediaFetch",
    module_name = "TelenokNearbyMediaFetch",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/Display",
        "//submodules/TelegramCore",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramPresentationData",
        "//submodules/AccountContext",
        "//submodules/UndoUI",
        "//submodules/TlkNearby:TlkNearby",
    ],
    visibility = [
        "//visibility:public",
    ],
)
