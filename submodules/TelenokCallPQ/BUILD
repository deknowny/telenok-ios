load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The post-quantum (ML-KEM-768) hybrid of a Telenok <-> Telenok call (docs/call-pq.md): the sealed signaling frames,
# the key derivations, the per-call exchange (TelenokCallPQGate) and the board where the engine (TelegramVoip) and the
# call screen (TelegramCallsUI) meet. Foundation and CryptoKit only (the KEM seam comes from TelenokSecretChatPQ), so
# it is tested on the Mac host.
swift_library(
    name = "TelenokCallPQ",
    module_name = "TelenokCallPQ",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TelenokSecretChatPQ",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokCallPQ:TelenokCallPQTests`.
swift_test(
    name = "TelenokCallPQTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokCallPQ",
        "//submodules/TelenokSecretChatPQ",
    ],
)
