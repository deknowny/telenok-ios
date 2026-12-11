load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The post-quantum (ML-KEM-768) hybrid of a Telenok <-> Telenok secret chat (docs/secret-chat-pq.md): the wire format
# of its two service payloads, the hybrid key derivation, the KEM seam (CryptoKit on iOS/macOS 26+) and the per-chat
# state machine. Foundation and CryptoKit only, so it is tested on the Mac host.
swift_library(
    name = "TelenokSecretChatPQ",
    module_name = "TelenokSecretChatPQ",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokSecretChatPQ:TelenokSecretChatPQTests`.
swift_test(
    name = "TelenokSecretChatPQTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokSecretChatPQ",
    ],
)
