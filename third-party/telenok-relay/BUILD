load("@rules_cc//cc:objc_library.bzl", "objc_library")
load("@rules_rust//rust:defs.bzl", "rust_static_library")

# The calls relay's local TURN endpoint (Q-332, OD-271): the loopback UDP ports the call engine gets as
# its TURN servers, the relay channels and frames, and the UDP probe for mode Auto. Std only.
#
# src/proto.rs, src/channels.rs, src/ffi.rs and include/telenok_relay.h are copies from the garvis
# monorepo (telenok/relay, feature `ffi`; tested there by `telenok::relay`): refresh them with
# ./sync.sh, never edit them here. src/lib.rs is this side's crate root. The WebSocket to the relay is
# the app's (submodules/TelenokCallRelay, URLSessionWebSocketTask: iOS's own TLS, OD-279).
#
# Same flags as the other Rust archives (mthell's prebuilt, third-party/mthell-engine): no LTO, so the
# app links one std; panic=abort, as a panic cannot unwind across `extern "C"`.
rust_static_library(
    name = "telenok_relay_ffi_archive",
    crate_name = "telenok_relay_ffi",
    crate_root = "src/lib.rs",
    srcs = glob(["src/**/*.rs"]),
    edition = "2024",
    rustc_flags = [
        "-Copt-level=3",
        "-Ccodegen-units=1",
        "-Cpanic=abort",
    ],
    version = "0.1.0",
)

objc_library(
    name = "TelenokRelayFFI",
    module_name = "TelenokRelayFFI",
    enable_modules = True,
    hdrs = ["include/telenok_relay.h"],
    includes = ["include"],
    deps = [":telenok_relay_ffi_archive"],
    visibility = ["//visibility:public"],
)
