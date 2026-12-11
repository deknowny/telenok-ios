# Telenok for iOS

Telenok is an **unofficial Telegram client** for iOS. It is a fork of the open-source
[Telegram iOS app](https://github.com/TelegramMessenger/Telegram-iOS), heavily modified, and is
distributed under the **GNU General Public License v2** (see [LICENSE](LICENSE)), the same license
as the original. Telenok is not affiliated with, authorized or endorsed by Telegram. Users sign
in with their own Telegram account through Telegram's public API.

This repository contains the source code of the Telenok iOS app (version 1.0) as published to the
App Store.

## What is different from Telegram iOS

- **Own channel feed.** "Your channels, one feed": posts from the channels the user is subscribed
  to are collected into a single feed, read and ranked on the device (`submodules/TelenokFeed*`).
- **Post-quantum calls.** Voice and video calls can be carried over Telenok's relay, with a
  post-quantum (ML-KEM) key exchange on the connection and between two Telenok users
  (`submodules/TelenokCallPQ`, `submodules/TelenokCallRelay`, `submodules/TelenokRustCalls`).
- **Encrypted local database.** The message database on the device is encrypted
  (`submodules/TlkSqlite`, `submodules/TlkDB`).
- **Messaging without internet.** Voice notes and video messages can pass through nearby devices
  when there is no internet connection (`submodules/TlkNearby`, `submodules/TlkMux`).
- Its own onboarding, tab layout and visual design.

## mthell: a separate component

The MTProto engine, the media codecs, the call engine and the group-call end-to-end encryption are
provided by **mthell**, a separate component that is **not part of this repository**. The app links
it as a prebuilt static library through a stable C ABI; any library that implements that ABI can
replace it. The headers, the Bazel targets and the exact way to plug the archives in are described
in [third-party/mthell-engine/README.md](third-party/mthell-engine/README.md).

In short, put the archives here before building:

```
third-party/mthell-engine/prebuilt/aarch64-apple-ios/libmthell_engine_ffi.a
third-party/mthell-engine/prebuilt/aarch64-apple-ios-sim/libmthell_engine_ffi.a
```

## Building

Requirements: macOS with the Xcode version named in [versions.json](versions.json); Bazel is
downloaded by the build scripts (the version is also in `versions.json`).

### Get the code

```
git clone --recursive https://github.com/deknowny/telenok-ios.git
cd telenok-ios
```

The Bazel rules, libvpx and tlottie are git submodules pinned to the same public commits as in
Telegram iOS; `--recursive` fetches them.

### Configuration: api_id and api_hash

Telenok's own `api_id` and `api_hash` are application secrets and are not published, exactly as
in the original Telegram iOS repository. Use your own:

1. Obtain an `api_id` and `api_hash` at <https://my.telegram.org/apps>
   ([how](https://core.telegram.org/api/obtaining_api_id)).
2. Copy `build-system/template_minimal_development_configuration.json` and fill in `bundle_id`,
   `api_id`, `api_hash` and `team_id` (your Apple Developer Team ID).

Please follow Telegram's [API terms](https://core.telegram.org/api/terms): do not call your build
"Telegram" and do not use Telegram's logo.

### Generate an Xcode project

```
python3 build-system/Make/Make.py \
    --cacheDir="$HOME/telenok-bazel-cache" \
    generateProject \
    --configurationPath=path/to/your-configuration.json \
    --xcodeManagedCodesigning
```

### Build an IPA

Signing works as in Telegram iOS: copy `build-system/fake-codesigning`, put your own certificates
and provisioning profiles in it (the `profiles` folder shows the entitlements each target needs),
then run:

```
python3 build-system/Make/Make.py \
    --cacheDir="$HOME/telenok-bazel-cache" \
    build \
    --configurationPath=path/to/your-configuration.json \
    --codesigningInformationPath=path/to/your-codesigning \
    --buildNumber=100001 \
    --configuration=release_arm64
```

Other configurations: `debug_arm64`, `debug_sim_arm64`, `release_sim_arm64` (Apple Silicon
simulator).

## Third-party code

Third-party libraries keep their own licenses, as in Telegram iOS: see the license files in
`submodules/` and `third-party/` and in each git submodule.

## License

GNU General Public License, version 2. See [LICENSE](LICENSE).
