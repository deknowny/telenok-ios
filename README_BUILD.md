# Building Telenok

Telenok is an unofficial, independent client built on the open-source Telegram iOS app
(GPL). Its own code — the feed, the call relay, the post-quantum call step, the
phones-nearby link, the UI and the rebrand — is in this repository under the same licence.
See the public repository and the licence for terms and for the sources we publish.

The build itself follows the upstream guide in [README.md](README.md)
(`build-system/Make/Make.py`, Bazel, a configuration and signing folder). This file covers
only what differs from upstream: the network engine.

## The network engine is a replaceable prebuilt component

Telenok talks to the network through **one** engine, `mthell`, behind a **stable C ABI**.
The engine ships as a **prebuilt static archive**, not as source in this repository, and is
treated as a separate, swappable component: the app depends on the interface, not on this
particular implementation.

- **The interface.** The ABI the app calls is declared in
  [`third-party/mthell-engine/include/mthell_engine.h`](third-party/mthell-engine/include/mthell_engine.h)
  (and the matching `mthell_media.h`, `mthell_calls.h`, `mthell_tde2e.h` for media, calls and
  group-call end-to-end encryption). The Swift side that binds to it is
  `submodules/MTProtoRustEngine` (module `MTHellEngine`); `AppDelegate` hands the app its
  `RustNetworkEngineFactory`. These headers and the Swift wrapper are the contract.
- **The prebuilt archive.** `third-party/mthell-engine/prebuilt/` holds the archives (gitignored,
  fetched, not committed). `third-party/mthell-engine/prebuilt.pin` records which build they are,
  and `third-party/mthell-engine/fetch-prebuilt.sh` fetches/builds them for a checkout.
  `third-party/mthell-engine/verify-link.sh <framework>` checks that the entry points are present,
  that no other MTProto engine is linked, and that one Rust `std` is used.
- **The symbols.** Entry points are exported prefixed (`_mthell_mt_*`) and bound to the plain
  `mt_*` names the wrapper calls via `MTHELL_ENGINE_HOST_NAMES` in `MTHellEngineFFI.h`. The
  archive is built with the same rustc and flags Bazel uses here (see
  `third-party/mthell-engine/CLAUDE.md`) so one `std` links.

## Building your own engine for this interface

Because the app depends only on the ABI above, you can supply your own engine implementation:

1. Build a static library that exports the symbols declared in
   `third-party/mthell-engine/include/mthell_engine.h` (and, if you use them, the media, calls
   and tde2e headers). Match the symbol-prefixing contract in `MTHellEngineFFI.h`, or adjust that
   header to the names your library exports.
2. Produce it for both targets the app links (`aarch64-apple-ios` and
   `aarch64-apple-ios-sim`), with a Rust `std` that links cleanly next to the Bazel-built Rust
   libraries (same rustc version and the flags in `CLAUDE.md`), or provide a C/C++ library that
   exposes the same ABI.
3. Place the archives where `prebuilt/` expects them (or point `fetch-prebuilt.sh` at your
   build) and run `verify-link.sh` against the built framework.
4. Implement the behaviour the wrapper expects: the MTProto transport, the route planner and the
   connectivity config it reads, and — if you keep those features — the media, call and group-call
   entry points. The wrapper (`submodules/MTProtoRustEngine`, `submodules/TelenokRustMedia`,
   `submodules/TelenokRustCalls`, `submodules/TelenokRustTde2e`) shows exactly which calls are made
   and when.

The app builds and runs against any library that satisfies this interface; `mthell` is one
implementation of it.
