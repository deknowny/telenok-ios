load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's guest mode (owner 25.11, hub 13055/13059): its texts, the place to come back to after signing in and the
# calf in SwiftUI (no Telegram modules). The screens are Telegram's own (TelegramUI: TelenokGuestRootController.swift
# and TelenokGuestNativeScreens.swift): the tab bar, the navigation bars and the «Лента» / «Чаты» empty states.
swift_library(
    name = "TelenokGuest",
    module_name = "TelenokGuest",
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

# Host (macOS) test: the four pre-login scenes' texts (OD-361) in Russian and English, and the sign-in return value.
# Run with `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokGuest:TelenokGuestTests`.
swift_test(
    name = "TelenokGuestTests",
    srcs = glob([
        "Tests/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [":TelenokGuest"],
)
