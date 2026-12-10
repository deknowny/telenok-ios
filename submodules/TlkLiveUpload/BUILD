load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's live upload of a file still being written (video messages): a growth watcher and the upload's
# state instead of LegacyComponents' TGMediaVideoFileWatcher / TGLiveUploadInterface (plan O3, group 13).
# Foundation only, Swift 6, host-tested.
swift_library(
    name = "TlkLiveUpload",
    module_name = "TlkLiveUpload",
    srcs = glob([
        "Model/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkLiveUpload:TlkLiveUploadTests`.
swift_test(
    name = "TlkLiveUploadTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkLiveUpload",
    ],
)
