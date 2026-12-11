load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The core's media layer (K5, docs/core-files.md): downloads and uploads in parts, CDN redirects (AES-CTR + SHA-256 part
# hashes), file reference refresh, flood waits and DC migration, a resumable file cache, a transfer queue with
# priorities, sharing and cancellation, and TlkModel's TlkMediaService over all of it. The network is a protocol
# (TlkFileTransport) the mthell path implements on step 2. Foundation (+ CommonCrypto on Apple) only, Swift 6 language
# mode, so it is tested on the Mac host. Behind TlkFilesSwitch (off).
swift_library(
    name = "TlkFiles",
    module_name = "TlkFiles",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkModel:TlkModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkFiles:TlkFilesTests`.
swift_test(
    name = "TlkFilesTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkFiles",
        "//submodules/TlkModel:TlkModel",
    ],
)
