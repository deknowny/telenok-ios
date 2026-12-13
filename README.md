# Telenok for iOS

Telenok (Телёнок) is an unofficial Telegram client for iPhone and iPad, based on the
[Telegram iOS source](https://github.com/TelegramMessenger/Telegram-iOS). It adds a
combined channel feed, encrypted local storage, post-quantum calls, and nearby messaging.

[Download on the App Store](https://apps.apple.com/us/app/telenok-messenger/id6834926316) ·
[GNU GPL v2](LICENSE)

## Building

Use macOS, Python 3 and the Xcode version pinned in [versions.json](versions.json).
The build wrapper downloads the pinned Bazel version.

```sh
git clone --recursive https://github.com/deknowny/telenok-ios.git
cd telenok-ios
```

1. Copy the [configuration template](build-system/template_minimal_development_configuration.json)
   to `local-configuration.json`. Set your bundle ID, Apple Developer Team ID and
   [Telegram API credentials](https://core.telegram.org/api/obtaining_api_id).
   Follow [Telegram's API terms](https://core.telegram.org/api/terms).
2. Supply an mthell static archive for the target you want to build. The engine is a
   separate component linked through a C ABI. See the [engine integration guide](third-party/mthell-engine/README.md)
   for the archive paths, headers, and how to supply a compatible implementation.

To generate an Xcode project with Xcode-managed signing, run:

```sh
python3 build-system/Make/Make.py \
    --cacheDir="$HOME/telenok-bazel-cache" \
    generateProject \
    --configurationPath=local-configuration.json \
    --xcodeManagedCodesigning
```

To build an IPA for an iOS device, put your signing certificates and provisioning profiles
in a local signing directory. Use a distribution signing setup for `release_arm64`.

```sh
python3 build-system/Make/Make.py \
    --cacheDir="$HOME/telenok-bazel-cache" \
    build \
    --configurationPath=local-configuration.json \
    --codesigningInformationPath=path/to/codesigning \
    --buildNumber=1 \
    --configuration=release_arm64
```

## Source layout

- [Telegram/](Telegram/) contains the iOS app and extensions.
- [submodules/](submodules/) contains the app's Bazel libraries. The
  [Telenok module map](submodules/README.md) lists the project's own modules by subsystem.
- [third-party/](third-party/) contains dependencies and the mthell engine interface.
- [Tests/](Tests/) contains cross-module tests and simulator harnesses.
- [build-system/](build-system/) contains the Bazel build wrapper and build tooling.

## License

The app source is distributed under the [GNU General Public License, version 2](LICENSE).
Third-party dependencies retain their respective licenses.
