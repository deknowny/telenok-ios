load("@build_bazel_rules_swift//swift:swift.bzl", "swift_test")

# Host (macOS) test of the engine's TLS trust (RustStreamTrust.swift): a self-signed or misnamed
# certificate never opens a stream, a valid chain for the SNI does. Its own package so the engine's
# BUILD stays as it is. `build.sh host-tests` runs it.
swift_test(
    name = "StreamTrustTests",
    srcs = glob(["*.swift"]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = ["//submodules/MTProtoRustEngine:MTProtoRustEngineMapping"],
)
