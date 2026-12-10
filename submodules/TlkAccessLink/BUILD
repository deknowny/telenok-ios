load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# K6 step 2 (docs/core-access.md): the new core's sign-in, sessions and call signaling on the app's real network.
# TlkEngineRPC is TlkAccess's raw RPC over mthell sessions (MTHellEngine) bound to the sign-in network's TlkNetAccount;
# the sign-in controller moves to TlkSignIn with no switch (no-legacy rule, gates in docs/core-access.md). A leaf: only public API of TelegramCore/TlkNetContext is used, no base module changes.
swift_library(
    name = "TlkAccessLink",
    module_name = "TlkAccessLink",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkAccess:TlkAccess",
        "//submodules/TlkModel:TlkModel",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TlkNetContext:TlkNetContext",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/MTProtoRustEngine:MTHellEngine",
    ],
    visibility = [
        "//visibility:public",
    ],
)
