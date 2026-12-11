load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# MtProtoKit's crypto helpers in Swift (OD-342, plan 1.1 step 2; the map: the migration notes): SHA-1/256,
# PBKDF2-HMAC-SHA512, AES-256-IGE (whole buffers and in place with the IV carried on), AES-256-CTR, the DH checks
# (g, p mod g, safe prime, g^a / g^b and SRP's B ranges), modular exponentiation and gzip/zlib. The same results as
# MTEncryption.m / MTGzip.m, byte for byte (the SRP arithmetic too: mod-sub, mod-mul, mul, add). Foundation, CryptoKit, CommonCrypto and the SDK's zlib; the big numbers
# are TlkAccess's TlkBigUInt. TelegramCore and MTHellEngine call it directly; MtProtoKit's helpers are no longer called
# from Swift (no-legacy rule, owner hub 15488).
# Also TlkRpcError, the Swift replacement of MtProtoKit's MTRpcError that TelegramCore's requests fail with (step 2b).
swift_library(
    name = "TlkWireCrypto",
    module_name = "TlkWireCrypto",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkAccess:TlkAccess",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkWireCrypto:TlkWireCryptoTests`.
# The expected values are the standards' vectors (FIPS 180, RFC 6070-style PBKDF2-SHA512, OpenSSL's IGE vectors,
# NIST SP 800-38A CTR) and values computed by MtProtoKit's C on the same inputs, not by this module.
swift_test(
    name = "TlkWireCryptoTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkWireCrypto",
        "//submodules/TlkAccess:TlkAccess",
    ],
)
