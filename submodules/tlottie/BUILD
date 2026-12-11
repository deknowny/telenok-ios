load("@rules_cc//cc:objc_library.bzl", "objc_library")

load("@rules_rust//rust:defs.bzl", "rust_static_library", "rust_test")

# Pinned, not inherited. rules_rust follows Bazel's compilation mode, so under
# --configuration=debug_sim_arm64 this rasterizer would otherwise compile at
# -Copt-level=0.
#
# -Cpanic=abort: a Rust panic cannot unwind across `extern "C"` anyway (Rust
# aborts at the boundary), so this costs no recoverability and saves the
# landing-pad tables. Consequence to know: a tlottie bug is an app crash, not a
# garbled frame.
_TLOTTIE_FLAGS = [
    "-Copt-level=3",
    "-Ccodegen-units=1",
    "-Cpanic=abort",
]

_TLOTTIE_SRCS = glob(["tlottie/src/**/*.rs"])

_TLOTTIE_FEATURES = [
    "cpu",
    "std",
    "c-api",
]

rust_static_library(
    name = "tlottie_archive",
    crate_name = "tlottie",
    crate_root = "tlottie/src/lib.rs",
    srcs = _TLOTTIE_SRCS,
    crate_features = _TLOTTIE_FEATURES,
    edition = "2021",
    rustc_flags = _TLOTTIE_FLAGS,
    visibility = ["//visibility:public"],
)

# Tagged manual so it never joins an app build; run explicitly to verify a
# vendored revision.
rust_test(
    name = "tlottie_upstream_test",
    crate_name = "tlottie",
    crate_root = "tlottie/src/lib.rs",
    srcs = _TLOTTIE_SRCS,
    compile_data = glob(
        ["tlottie/src/**/testdata/**"],
        allow_empty = True,
    ),
    crate_features = _TLOTTIE_FEATURES,
    edition = "2021",
    tags = ["manual"],
)


# tlottie's C API as a Clang module for Swift (LottieBinding's TLottieAnimation). Header only: the ObjC++ binding
# that was here (TLottieAnimation.mm@42591cffda) is Swift now, in submodules/LottieBinding.
objc_library(
    name = "TLottieFFI",
    module_name = "TLottieFFI",
    enable_modules = True,
    hdrs = ["tlottie/include/tlottie.h"],
    includes = ["tlottie/include"],
    deps = [
        ":tlottie_archive",
    ],
    visibility = ["//visibility:public"],
)
