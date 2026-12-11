load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# The temporary adapter of the core's data contract (K1, docs/core-contract.md): TlkModel's services over the old
# TelegramCore account, for new screens until the Rust core implements them. Engine types only, no Postbox (CLAUDE.md,
# "Postbox → TelegramEngine"). Swift 6 language mode; the old modules come in through @preconcurrency imports. No
# -warnings-as-errors here: the old modules' own deprecations and an unused @preconcurrency must not break the app
# build. Its rules (paging, ordering, read markers) live in TlkModel and are tested there on the host.
swift_library(
    name = "TlkLegacyBridge",
    module_name = "TlkLegacyBridge",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TlkModel:TlkModel",
        # The store (K4): the old sign-in key carried over into it (TlkLegacyLoginKey).
        "//submodules/TlkDB:TlkDB",
        # УДАЛИТЬ ПОСЛЕ ОБНОВЛЕНИЯ ВЛАДЕЛЬЦА (owner hub 15495): the push secret carried into K6's keyring.
        "//submodules/TlkAccess:TlkAccess",
    ],
    visibility = [
        "//visibility:public",
    ],
)
