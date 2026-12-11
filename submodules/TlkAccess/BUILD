load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The core's sign-in, sessions and push layer (K6, docs/core-access.md): the sign-in flow (phone, code, 2FA password,
# recovery, new account, QR, DC migration), SRP-2048 for the password, the sessions service and sign-out, push payload
# decryption (MTProto 2.0, x = 8) and its meaning, and the push keyring the notification extension reads instead of
# Postbox. The network is a protocol (TlkAuthTransport) the mthell path implements on step 2. Foundation + CryptoKit +
# CommonCrypto only, Swift 6 language mode, so it is tested on the Mac host. No switch (no-legacy rule).
# Step 2: the calls as TL bytes (TlkAuthCodec) over any raw RPC (TlkRawRPC; the app's mthell session is TlkAccessLink),
# the login e-mail and the account reset, push registration, and call signaling (TlkCallSignals, TlkModel's contract).
swift_library(
    name = "TlkAccess",
    module_name = "TlkAccess",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkModel:TlkModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkAccess:TlkAccessTests`.
swift_test(
    name = "TlkAccessTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkAccess",
        "//submodules/TlkModel:TlkModel",
    ],
)
