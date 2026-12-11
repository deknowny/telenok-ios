load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load("@build_bazel_rules_apple//apple:ios.bzl", "ios_unit_test")
load("@build_bazel_rules_apple//apple/testing/default_runner:ios_test_runner.bzl", "ios_test_runner")

# The synthetic, loginless app context shared by the test harnesses (WidgetHarness). The composer
# harness app that used to live here drove the InputDec engine editor and was removed with it
# (telenok-uniq, OD-349/OD-350).

# Pinned to a device/OS that actually exists. The default runner picks an invalid device and the
# test process exits 15 with no diagnostic. Mirrors //submodules/TextFormat:TextFormatTestRunner.
ios_test_runner(
    name = "HarnessTestRunner",
    device_type = "iPhone 17",
    os_version = "26.5",
)

swift_library(
    name = "HarnessAppContext",
    module_name = "HarnessAppContext",
    srcs = glob(["AppContext/**/*.swift"]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/Postbox",
        "//submodules/TelegramCore",
        # setupAccountManager lives here, not in TelegramCore.
        "//submodules/PasscodeCore",
        # Every network runs mthell (OD-342, plan 1.1 step 1).
        "//submodules/MTProtoRustEngine:MTHellEngine",
        "//submodules/AccountContext",
        "//submodules/FetchManagerImpl",
        "//submodules/TelegramPresentationData",
        "//submodules/TelegramUIPreferences",
        "//submodules/Display",
        # The generated stubs name every type AccountContext's own protocols mention, so this
        # target needs what //submodules/AccountContext itself deps on.
        "//submodules/AsyncDisplayKit",
        "//submodules/DeviceLocationManager",
        "//submodules/TemporaryCachedPeerDataManager",
        "//submodules/TelegramUI/Components/AnimationCache",
        "//submodules/TelegramUI/Components/MultiAnimationRenderer",
        "//submodules/TelegramUI/Components/DCTAnimationCacheImpl",
        "//submodules/TelegramUI/Components/DCTMultiAnimationRendererImpl",
        "//submodules/TextFormat",
        "//submodules/TelegramAudio",
        "//submodules/MediaPlayer:UniversalMediaPlayer",
        "//submodules/MusicAlbumArtResources",
        "//submodules/Utils/RangeSet",
    ],
    # Also the app's chat-feed benchmark (submodules/TelenokBench), which hosts the real bubbles on this offline context.
    visibility = ["//Tests:__subpackages__", "//submodules/TelenokBench:__pkg__"],
)

swift_library(
    name = "HarnessAppContextTestsLib",
    testonly = True,
    srcs = glob(["AppContextTests/**/*.swift"]),
    deps = [
        ":HarnessAppContext",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/Postbox",
        "//submodules/TelegramCore",
        "//submodules/AccountContext",
    ],
)

ios_unit_test(
    name = "HarnessAppContextTests",
    # Reuse ONE named simulator per device/OS ("BAZEL_TEST_<device>_<os>"). Without it the runner asks
    # xctestrunner for a fresh "New-<device>-<os>" simulator per run, and those were left BOOTED —
    # 23 of them after one session, slowing the machine (2026-09-23).
    env = {"REUSE_GLOBAL_SIMULATOR": "1"},
    # The app target links MediaPlayer implicitly; a standalone test binary does not.
    linkopts = ["-framework", "MediaPlayer"],
    minimum_os_version = "15.0",
    runner = ":HarnessTestRunner",
    deps = [":HarnessAppContextTestsLib"],
    visibility = ["//Tests:__subpackages__"],
)
