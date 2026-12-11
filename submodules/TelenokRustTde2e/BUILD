load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# Group and conference call E2E on Telegram's tde2e in Rust (garvis crates/telegram/mthell-tde2e,
# OD-350) through mthell's archive (MTHellTde2eFFI). Replaced tdlib's C++ tde2e and TdBinding.
swift_library(
    name = "TelenokRustTde2e",
    module_name = "TelenokRustTde2e",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//third-party/mthell-engine:MTHellTde2eFFI",
    ],
    visibility = [
        "//visibility:public",
    ],
)
