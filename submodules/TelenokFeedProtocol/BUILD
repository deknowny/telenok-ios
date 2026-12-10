load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The feed server's protocol (telenok/server/openapi.yaml in the garvis repository, https://api.telenok.me):
# its JSON, the sign-in initData, the event lines and their outbox, the dwell tracker, and how the server's posts
# and comment scores mix into the app's own. Foundation only, so it is tested on the Mac host.
swift_library(
    name = "TelenokFeedProtocol",
    module_name = "TelenokFeedProtocol",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokFeedProtocol:TelenokFeedProtocolTests`.
swift_test(
    name = "TelenokFeedProtocolTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokFeedProtocol",
    ],
)
