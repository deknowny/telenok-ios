load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The core's own store (K4, docs/core-store.md): one account's peers, chats, messages, read markers, sync state (K3)
# and sign-in key in a SQLite file through the system SQLite3 and a thin layer of our own; the contract's services
# (TlkModel) over it. Foundation and SQLite3 only, Swift 6 language mode, so it is tested on the Mac host. No switch
# (no-legacy rule); TlkDBLocation says where an account's file is.
swift_library(
    name = "TlkDB",
    module_name = "TlkDB",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    linkopts = [
        "-lsqlite3",
    ],
    deps = [
        "//submodules/TlkModel:TlkModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkDB:TlkDBTests`.
swift_test(
    name = "TlkDBTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkDB",
        "//submodules/TlkModel:TlkModel",
    ],
)
