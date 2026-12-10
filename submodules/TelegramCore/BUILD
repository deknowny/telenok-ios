load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")
load("@build_bazel_rules_apple//apple:ios.bzl", "ios_unit_test")
load("@build_bazel_rules_apple//apple/testing/default_runner:ios_test_runner.bzl", "ios_test_runner")

swift_library(
    name = "TelegramCore",
    module_name = "TlkKernel",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TelegramApi:TelegramApi",
        "//submodules/MediaPreuploadRegistry:MediaPreuploadRegistry",
        "//submodules/WebProxyTransport:WebProxyTransport",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Postbox:Postbox",
        "//submodules/CloudData:CloudData",
        "//submodules/Reachability:Reachability",
        "//submodules/ManagedFile:ManagedFile",
        "//submodules/Utils/RangeSet:RangeSet",
        "//submodules/Emoji",
        "//submodules/TelegramCore/FlatBuffers",
        "//submodules/TelegramCore/FlatSerialization",
        "//submodules/TlkUtils",
        "//submodules/TelenokSecretChatPQ",
        "//submodules/TlkWireCrypto:TlkWireCrypto",
        # Traffic counters (OD-342, plan 1.1 step 3): in place of MtProtoKit's MTNetworkUsageManager.
        "//submodules/TlkNetworkUsage:TlkNetworkUsage",
        # MTContext in Swift (OD-342, plan 1.1 step 3): addresses, keys, api environment, the key coordinator.
        "//submodules/TlkNetContext:TlkNetContext",
        # Backup address discovery (DNS over HTTPS, CloudKit) in place of MTBackupAddressSignals.
        "//submodules/TlkNetBackup:TlkNetBackup",
        # Messages without internet (OD-355): a send confirmed while phones nearby carry this phone keeps the mark.
        "//submodules/TlkNearby:TlkNearby",
    ],
    visibility = [
        "//visibility:public",
    ],
)

swift_library(
    name = "TelegramCoreTestsLib",
    testonly = True,
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":TelegramCore",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramApi:TelegramApi",
        "//submodules/Utils/RangeSet:RangeSet",
        "//submodules/TlkNetContext:TlkNetContext",
        # TlkRpcError (OD-342, plan 1.1 step 2b).
        "//submodules/TlkWireCrypto:TlkWireCrypto",
        "//submodules/TlkNetworkUsage:TlkNetworkUsage",
        "//submodules/Postbox:Postbox",
        "//submodules/WebProxyTransport:WebProxyTransport",
        # InstantPageButtonLinkStyleTests round-trips through the flatc-generated TelegramCore_* types.
        "//submodules/TelegramCore/FlatBuffers",
        "//submodules/TelegramCore/FlatSerialization",
    ],
)

ios_test_runner(
    name = "TelegramCoreTestRunner",
    device_type = "iPhone 17",
    os_version = "26.5",
)

ios_unit_test(
    name = "TelegramCoreTests",
    minimum_os_version = "15.0",
    runner = ":TelegramCoreTestRunner",
    deps = [
        ":TelegramCoreTestsLib",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# MTProtoRustEngine:SingleEngineTests (OD-342) reads how a network picks its engine.
exports_files([
    "Sources/Network/Network.swift",
    "Sources/Network/NetworkEngine.swift",
])

# УДАЛИТЬ ПОСЛЕ ОБНОВЛЕНИЯ ВЛАДЕЛЬЦА (t-telenok-uniq2-key-carry): the old build's sign-in keys read from MtProtoKit's
# archive on the host — the carry's Foundation part only (its Postbox part sits under canImport(Postbox)).
# The account database's schema stamp (t-telenok-ios-db-reset-on-schema): stamp → action, carry before reset, no reset
# when the carry fails.
swift_test(
    name = "TlkStoreSchemaHostTests",
    srcs = [
        "Sources/Account/TlkStoreSchema.swift",
        "Sources/Account/TlkStoreSchemaStamp.swift",
        "HostTests/TlkStoreSchemaTests.swift",
    ],
)

# Local settings through a rename pass and a database reset (t-telenok-ios-settings-carry): earlier type names of the
# settings' inner objects, the JSON copy, the order key → reset → settings.
swift_test(
    name = "TlkSettingsCarryHostTests",
    srcs = [
        "Sources/Account/TlkStoreSchema.swift",
        "Sources/Account/TlkStoreSchemaStamp.swift",
        "Sources/Account/TlkTypeLegend.swift",
        "Sources/Account/TlkSettingsBackup.swift",
        "Sources/Account/TlkAccountThemeCarry.swift",
        "HostTests/TlkSettingsCarryTests.swift",
        "HostTests/TlkAccountThemeCarryTests.swift",
    ],
    deps = [
        "//submodules/TlkUtils",
    ],
)

# A WEB proxy counts as none in an app extension (the Share extension's send, t-telenok-ios-behavior-audit).
swift_test(
    name = "TlkExtensionProxyRuleHostTests",
    srcs = [
        "Sources/Network/TlkExtensionProxyRule.swift",
        "HostTests/TlkExtensionProxyRuleTests.swift",
    ],
)

swift_test(
    name = "TlkLegacyAuthKeyCarryHostTests",
    srcs = [
        "Sources/Account/TlkLegacyAuthKeyCarry.swift",
        "HostTests/TlkLegacyAuthKeyCarryTests.swift",
    ],
    deps = [
        "//submodules/TlkNetContext:TlkNetContext",
    ],
)
