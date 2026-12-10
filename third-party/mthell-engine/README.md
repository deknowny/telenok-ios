# mthell — a separate, replaceable prebuilt component

Telenok talks to Telegram through **mthell**, an MTProto engine with a stable C ABI. mthell is not
part of this repository: the app links it as a prebuilt static library, the same way it is linked
in the App Store build. Everything the app needs to compile against it is here:

| Path | What it is |
| --- | --- |
| `include/mthell_engine.h` | MTProto engine C ABI (`MTHELL_ENGINE_ABI_VERSION`, connection, sessions, routes, nearby relay) |
| `include/mthell_media.h` | Media codecs ABI (Ogg/Opus, WebM, VP9) |
| `include/mthell_calls.h` | One-to-one call engine ABI |
| `include/mthell_tde2e.h` | Group call end-to-end encryption ABI |
| `include/MTHell*FFI.h` | Clang module headers that Swift imports (`MTHellEngineFFI`, `MTHellMediaFFI`, `MTHellCallsFFI`, `MTHellTde2eFFI`) |
| `BUILD` | Bazel targets that import the archive and expose the four modules |
| `verify-link.sh` | Checks a linked binary: all engine entry points present, a single Rust std, ARMv8 AES in use |

## Plugging it in

The build expects one static archive per target, which contains all four parts:

```
third-party/mthell-engine/prebuilt/aarch64-apple-ios/libmthell_engine_ffi.a       # device
third-party/mthell-engine/prebuilt/aarch64-apple-ios-sim/libmthell_engine_ffi.a   # Apple Silicon simulator
```

`prebuilt/` is git-ignored. Without these files the Bazel build stops at `:mthell_engine_ffi_archive`.

Requirements for an archive that replaces mthell:

- it exports every function declared in the four `include/mthell_*.h` headers, with the
  `mthell_`-prefixed symbol names that `MTHellEngineFFI.h` maps them to, and reports the ABI
  versions the headers define;
- if it is written in Rust, it is built with the same rustc as the app's `rules_rust` toolchain
  (see `rust.toolchain` in `MODULE.bazel`), `panic=abort`, without LTO, so that every Rust
  library in the app shares one `std`;
- the headers in `include/` are the interface the app was compiled against; an implementation
  that changes them must update the Swift wrappers in `submodules/MTProtoRustEngine`,
  `submodules/TelenokRustMedia`, `submodules/TelenokRustCalls` and `submodules/TelenokRustTde2e`.

After a simulator debug build, `verify-link.sh <unstripped Mach-O>` confirms that the archive was
linked as expected.
