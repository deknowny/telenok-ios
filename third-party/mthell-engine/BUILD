load("@rules_cc//cc:cc_import.bzl", "cc_import")
load("@rules_cc//cc:objc_library.bzl", "objc_library")

# mthell: the MTProto engine, media, call engine and group-call E2E, a separate prebuilt component (see README.md here).
# Its static archives go under prebuilt/ (gitignored); the build fails without them.
cc_import(
    name = "mthell_engine_ffi_archive",
    static_library = select({
        "//build-system:ios_sim_arm64": "prebuilt/aarch64-apple-ios-sim/libmthell_engine_ffi.a",
        "//conditions:default": "prebuilt/aarch64-apple-ios/libmthell_engine_ffi.a",
    }),
)

# mthell_engine.h is textual: only MTHellEngineFFI.h (which defines MTHELL_ENGINE_HOST_NAMES first)
# may include it, or the module would declare the prefixed spellings instead of the asm-labelled ones.
objc_library(
    name = "MTHellEngineFFI",
    module_name = "MTHellEngineFFI",
    enable_modules = True,
    hdrs = ["include/MTHellEngineFFI.h"],
    textual_hdrs = ["include/mthell_engine.h"],
    includes = ["include"],
    deps = [":mthell_engine_ffi_archive"],
    visibility = ["//visibility:public"],
)

# mthell's media (Ogg/Opus, WebM, VP9): the same archive. Used by submodules/TelenokRustMedia.
objc_library(
    name = "MTHellMediaFFI",
    module_name = "MTHellMediaFFI",
    enable_modules = True,
    hdrs = [
        "include/MTHellMediaFFI.h",
        "include/mthell_media.h",
    ],
    includes = ["include"],
    deps = [":mthell_engine_ffi_archive"],
    visibility = ["//visibility:public"],
)

# Telenok's call engine in the same archive, so the app keeps one Rust std.
objc_library(
    name = "MTHellCallsFFI",
    module_name = "MTHellCallsFFI",
    enable_modules = True,
    hdrs = [
        "include/MTHellCallsFFI.h",
        "include/mthell_calls.h",
    ],
    includes = ["include"],
    deps = [":mthell_engine_ffi_archive"],
    visibility = ["//visibility:public"],
)

# Telenok's group call E2E in the same archive. Used by submodules/TelenokRustTde2e;
# replaces the C++ //third-party/td:TdBinding.
objc_library(
    name = "MTHellTde2eFFI",
    module_name = "MTHellTde2eFFI",
    enable_modules = True,
    hdrs = [
        "include/MTHellTde2eFFI.h",
        "include/mthell_tde2e.h",
    ],
    includes = ["include"],
    deps = [":mthell_engine_ffi_archive"],
    visibility = ["//visibility:public"],
)
