load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load("@build_bazel_rules_apple//apple:ios.bzl", "ios_unit_test")
load("@build_bazel_rules_apple//apple/testing/default_runner:ios_test_runner.bzl", "ios_test_runner")

swift_library(
    name = "NotificationServiceExtensionLib",
    module_name = "Nubebobe",
    srcs = glob([
        "Sources/*.swift",
    ]),
    deps = [
        "//submodules/Postbox:Postbox",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/BuildConfig:BuildConfig",
        # Every network runs mthell, this extension's too (OD-342, plan 1.1 step 1): mthell's route planner
        # replaces the extension's own MTProxy race over MtProtoKit.
        "//submodules/MTProtoRustEngine:MTHellEngine",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/AppLockState:AppLockState",
        "//submodules/NotificationsPresentationData:NotificationsPresentationData",
        "//submodules/TelegramUIPreferences:TelegramUIPreferences",
        "//submodules/WebPBinding:WebPBinding",
        "//submodules/LottieBinding:LottieBinding",
        "//submodules/TlkUtils",
        "//submodules/PersistentStringHash:PersistentStringHash",
        "//submodules/Utils/RangeSet",
        "//submodules/Media/ConvertOpusToAAC",
        "//submodules/PasscodeCore",
        # The new core's push layer (K6, docs/core-access.md): every push opens with TlkPushCipher, the key goes to the keyring.
        "//submodules/TlkAccess:TlkAccess",
    ],
    visibility = [
        "//visibility:public",
    ],
)

swift_library(
    name = "NotificationServiceTestsLib",
    testonly = True,
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":NotificationServiceExtensionLib",
        "//submodules/Postbox:Postbox",
        "//submodules/TelegramCore:TelegramCore",
    ],
)

ios_test_runner(
    name = "NotificationServiceTestRunner",
    device_type = "iPhone 17",
    os_version = "26.5",
)

ios_unit_test(
    name = "NotificationServiceTests",
    minimum_os_version = "15.0",
    runner = ":NotificationServiceTestRunner",
    deps = [
        ":NotificationServiceTestsLib",
    ],
    visibility = [
        "//visibility:public",
    ],
)
