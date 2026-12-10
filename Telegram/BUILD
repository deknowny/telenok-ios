load(":framework_exported_symbols.bzl", "framework_exported_symbols")

load("@bazel_skylib//rules:common_settings.bzl",
    "bool_flag",
)

load("@bazel_skylib//lib:selects.bzl", "selects")

load("@build_bazel_rules_apple//apple:ios.bzl",
    "ios_application",
    "ios_extension",
    "ios_framework",
    "ios_ui_test",
    "ios_ui_test_suite",
    "ios_unit_test",
)

load(
    "@build_bazel_rules_apple//apple/testing/default_runner:ios_test_runner.bzl",
    "ios_test_runner",
)

load("@build_bazel_rules_apple//apple:resources.bzl",
    "swift_intent_library",
)

load("@build_bazel_rules_swift//swift:swift.bzl",
    "swift_library",
)

load("@rules_shell//shell:sh_binary.bzl", "sh_binary")

load(
    "@rules_xcodeproj//xcodeproj:defs.bzl",
    "top_level_targets",
    "top_level_target",
    "xcodeproj",
    "xcode_provisioning_profile",
)

load("@build_bazel_rules_apple//apple:apple.bzl", "local_provisioning_profile")

load("//build-system/bazel-utils:plist_fragment.bzl",
    "plist_fragment",
)

load("//Telegram:app_version.bzl", "app_version_variable")

load(
    "@build_configuration//:variables.bzl",
    "telegram_bazel_path",
    "telegram_use_xcode_managed_codesigning",
    "telegram_bundle_id",
    "telegram_aps_environment",
    "telegram_team_id",
    "telegram_enable_icloud",
    "telegram_enable_siri",
    "telegram_app_specific_url_scheme",
)

load("@build_bazel_rules_apple//apple:resources.bzl",
    "swift_intent_library",
)

config_setting(
    name = "debug",
    values = {
        "compilation_mode": "dbg",
    },
)

bool_flag(
    name = "disableExtensions",
    build_setting_default = False,
    visibility = ["//visibility:public"],
)

bool_flag(
    name = "disableProvisioningProfiles",
    build_setting_default = False,
    visibility = ["//visibility:public"],
)

bool_flag(
    name = "projectIncludeRelease",
    build_setting_default = False,
    visibility = ["//visibility:public"],
)

config_setting(
    name = "disableExtensionsSetting",
    flag_values = {
        ":disableExtensions": "True",
    },
)

config_setting(
    name = "disableProvisioningProfilesSetting",
    flag_values = {
        ":disableProvisioningProfiles": "True",
    },
)

config_setting(
    name = "projectIncludeReleaseSetting",
    flag_values = {
        ":projectIncludeRelease": "True",
    },
)

bool_flag(
    name = "disableStripping",
    build_setting_default = False,
    visibility = ["//visibility:public"],
)

config_setting(
    name = "disableStrippingSetting",
    flag_values = {
        ":disableStripping": "True",
    },
)

genrule(
    name = "empty",
    outs = ["empty.swift"],
    cmd = "touch $(OUTS)",
)

genrule(
    name = "GeneratedPresentationStrings",
    srcs = [
        "//build-system:GenerateStrings/GenerateStrings.py",
        "Telegram-iOS/en.lproj/Localizable.strings",
    ],
    cmd = '''
        python3 $(location //build-system:GenerateStrings/GenerateStrings.py) \\
            --source=$(location Telegram-iOS/en.lproj/Localizable.strings) \\
            --outSwift=$(location GeneratedPresentationStrings/Sources/TlkStringAccessors.swift) \\
            --outData=$(location GeneratedPresentationStrings/Resources/PresentationStrings.data) \\
    ''',
    outs = [
        "GeneratedPresentationStrings/Sources/TlkStringAccessors.swift",
        "GeneratedPresentationStrings/Resources/PresentationStrings.data",
    ],
    # //Tests/ComposerHarness bundles the .data output. TlkStringTable's key ids come from it (an assertion when it
    # cannot load it), so a standalone app that builds a PresentationData needs it.
    visibility = ["//Tests:__subpackages__"],
)

minimum_os_version = "15.0"

notificationServiceExtensionVersion = "v1"

# Telenok: Russian and English only (owner 26.11, hub 13263), so the App Store and iOS list just these two. English is
# the bundled language; Russian comes from the server's pack (and TelenokBrandStrings), its .lproj marks it supported.
telenok_languages = ["en", "ru"]

empty_languages = [
    "ru",
]

# The English the app bundles: Localizable.strings with its dotted keys under Telenok's names ("Tlk~Chat.Title"),
# texts unchanged. The Swift names come from the source file (GeneratedPresentationStrings), so they stay; the readers
# drop the marker (build-system/GenerateStrings/EncodeBundledKeys.py says which; telenok-scripts/uniq/uniq_assets.py).
genrule(
    name = "BundledEnglishStrings",
    srcs = [
        "//build-system:GenerateStrings/EncodeBundledKeys.py",
        "Telegram-iOS/en.lproj/Localizable.strings",
    ],
    cmd = '''
        python3 $(location //build-system:GenerateStrings/EncodeBundledKeys.py) \\
            --source=$(location Telegram-iOS/en.lproj/Localizable.strings) \\
            --out=$(location en.lproj/Localizable.strings)
    ''',
    outs = ["en.lproj/Localizable.strings"],
)

[
    genrule(
        name = "Localizable_{}.strings".format(language),
        outs = ["{}.lproj/Localizable.strings".format(language)],
        cmd = "touch $(OUTS)",
    ) for language in empty_languages
]

# The app's strings table in Swift (objc-audit stage 2; was the objc_library of the generated PresentationStrings.m):
# the runtime Telegram/TlkStrings/TlkStringTable.swift and the accessors GenerateStrings.py writes. Its own module
# name, so no stock module name shows in the binary; TelegramPresentationData keeps the PresentationStrings names as
# typealiases.
swift_library(
    name = "PresentationStrings",
    module_name = "TlkStrings",
    srcs = [
        "TlkStrings/TlkStringTable.swift",
        "GeneratedPresentationStrings/Sources/TlkStringAccessors.swift",
    ],
    deps = [
        "//submodules/AppBundle:AppBundle",
        "//submodules/TlkUtils",
    ],
    visibility = [
        "//visibility:public",
    ],
)

swift_library(
    name = "_LocalDebugOptions",
    srcs = [":empty"],
    copts = [
        "-Xfrontend",
        "-serialize-debugging-options",
    ],
    deps = [
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/AppBundle:AppBundle",
        "//submodules/UIKitRuntimeUtils:UIKitRuntimeUtils",
        "//submodules/TlkSqlite:CTlkSqlite",
    ],
    module_name = "_LocalDebugOptions",
    tags = ["no-remote"],
    visibility = ["//visibility:public"],
)

debug_deps = select({
    ":debug": [":_LocalDebugOptions"],
    "//conditions:default": [],
})

selects.config_setting_group(
    name = "resolvedDisableStrippingSetting",
    match_any = [":debug", ":disableStrippingSetting"],
)

strip_framework = select({
    ":resolvedDisableStrippingSetting": None,
    "//conditions:default": ":StripFramework",
})

filegroup(
    name = "AppResources",
    srcs = glob([
        "Telegram-iOS/Resources/**/*",
    ], exclude = ["Telegram-iOS/Resources/**/.*"]),
)

filegroup(
    name = "AppStringResources",
    srcs = [
        ":en.lproj/Localizable.strings",
    ] + [
        "{}.lproj/Localizable.strings".format(language) for language in empty_languages
    ],
    # //Tests/ComposerHarness bundles these. `defaultPresentationStrings` FORCE-UNWRAPS
    # `getAppBundle().path(forResource: "Localizable" …)`, so any standalone app that builds a
    # PresentationData traps at launch without them.
    visibility = ["//Tests:__subpackages__"],
)

filegroup(
    name = "AppIntentVocabularyResources",
    srcs = glob([
        "Telegram-iOS/{}.lproj/AppIntentVocabulary.plist".format(language) for language in telenok_languages
    ], exclude = ["Telegram-iOS/*.lproj/**/.*"]),
)

filegroup(
    name = "InfoPlistStringResources",
    srcs = glob([
        "Telegram-iOS/{}.lproj/InfoPlist.strings".format(language) for language in telenok_languages
    ], exclude = ["Telegram-iOS/*.lproj/**/.*"]),
)

filegroup(
    name = "Icons",
    srcs = glob([
        "Telegram-iOS/Icons.xcassets/**/*",
    ], exclude = ["Telegram-iOS/Icons.xcassets/**/.*"]),
)

filegroup(
    name = "AppIcons",
    srcs = glob([
        "Telegram-iOS/AppIcons.xcassets/**/*",
    ], exclude = ["Telegram-iOS/AppIcons.xcassets/**/.*"]),
)

filegroup(
    name = "DefaultAppIcon",
    srcs = glob([
        "Telegram-iOS/DefaultAppIcon.xcassets/**/*",
    ], exclude = ["Telegram-iOS/DefaultAppIcon.xcassets/**/.*"]),
)

filegroup(
    name = "DefaultIcon",
    srcs = glob([
        "Telegram-iOS/AppIcons.xcassets/BlueIcon.appiconset/*.png",
    ]),
)

# Telenok: no alternate icons. Telegram's ones (its logo in every variant) are not ours to ship, and
# AppDelegate's getAvailableAlternateIcons returns none, so Appearance shows no icon picker.
alternate_icon_folders = []

composer_icon_folders = ["Telenok"]

[
    filegroup(
        name = "{}".format(name),
        srcs = glob([
            "Telegram-iOS/{}.alticon/*.png".format(name),
        ]),
    ) for name in alternate_icon_folders
]

[
    filegroup(
        name = "{}_icon".format(name),
        srcs = glob([
            "Telegram-iOS/{}.icon/**/*".format(name),
        ]),
    ) for name in composer_icon_folders
]

filegroup(
    name = "LaunchScreen",
    srcs = glob([
        "Telegram-iOS/Base.lproj/StartBoard.xib",
    ]),
)

swift_library(
    name = "Lib",
    module_name = "Lib",
    srcs = glob([
        "Telegram-iOS/Application.swift",
    ]),
    data = [
        ":Icons",
        ":AppResources",
        ":AppIntentVocabularyResources",
        ":InfoPlistStringResources",
        "//submodules/OverlayStatusController:OverlayStatusControllerResources",
        "//submodules/PasswordSetupUI:PasswordSetupUIResources",
        "//submodules/PasswordSetupUI:PasswordSetupUIAssets",
        "//submodules/PremiumUI:PremiumUIResources",
        "//submodules/DrawingUI:DrawingUIResources",
        "//submodules/TelegramUI:TelegramUIResources",
        "//submodules/TelegramUI:TelegramUIAssets",
        "//submodules/TelegramUI/Components/Calls/CallScreen:Assets",
        ":GeneratedPresentationStrings/Resources/PresentationStrings.data",
    ],
    deps = [
        "//submodules/TelegramUI:TelegramUI",
    ],
)

plist_fragment(
    name = "BuildNumberInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleVersion</key>
    <string>{buildNumber}</string>
    """,
    defaults = {"buildNumber": "1"},
)

# Telenok fork: which APNs environment the app is signed for (the aps-environment entitlement), so that
# account.registerDevice tells Telegram the matching app_sandbox. Telegram ties it to DEBUG, which is wrong
# for a release build signed with a development profile (all Telenok builds so far): Telegram would then
# push to production APNs with a sandbox token.
plist_fragment(
    name = "ApsEnvironmentInfoPlist",
    extension = "plist",
    template =
    """
    <key>PushGatewayMode</key>
    <string>{telegram_aps_environment}</string>
    """.format(telegram_aps_environment = telegram_aps_environment),
)

# Telenok (OD-340): the app registers its own scheme (telenok://, the configuration's app_specific_url_scheme), not
# Telegram's tg:// and telegram://. It still reads tg:// links inside itself (messages, QR codes, the browser): those
# never go through the system. Whatever opens the app from outside (the share extension) uses telenok://
# (UrlWhitelist.appSchemeUrl). //submodules/TelenokStrip:TelenokStripTests reads the generated plists.
plist_fragment(
    name = "UrlTypesInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleURLTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>CFBundleURLName</key>
            <string>{telegram_bundle_id}</string>
            <key>CFBundleURLSchemes</key>
            <array>
                <string>{telegram_app_specific_url_scheme}</string>
            </array>
        </dict>
        <dict>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>CFBundleURLName</key>
            <string>{telegram_bundle_id}.compatibility</string>
            <key>CFBundleURLSchemes</key>
            <array>
                <string>tonsite</string>
                <string>ton</string>
                <string>tc</string>
            </array>
        </dict>
    </array>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
        telegram_app_specific_url_scheme = telegram_app_specific_url_scheme,
    ),
    visibility = ["//submodules/TelenokStrip:__pkg__"],
)

official_bundle_ids = [
    "ph.telegra.Telegraph",
    "org.telegram.Telegram-iOS",
]

store_bundle_ids = [
    "ph.telegra.Telegraph",
]

official_unrestricted_voip_fragment = """
<key>com.apple.developer.pushkit.unrestricted-voip</key>
<true/>
"""
unrestricted_voip_fragment = official_unrestricted_voip_fragment if telegram_bundle_id in official_bundle_ids else ""

official_carplay_fragment = """
<key>com.apple.developer.carplay-messaging</key>
<true/>
"""
carplay_fragment = official_carplay_fragment if telegram_bundle_id in official_bundle_ids else ""

icloud_fragment = "" if not telegram_enable_icloud else """
<key>com.apple.developer.icloud-services</key>
<array>
    <string>CloudKit</string>
    <string>CloudDocuments</string>
</array>
<key>com.apple.developer.icloud-container-identifiers</key>
<array>
    <string>iCloud.{telegram_bundle_id}</string>
</array>
<key>com.apple.developer.ubiquity-kvstore-identifier</key>
<string>{telegram_team_id}.{telegram_bundle_id}</string>
<key>com.apple.developer.icloud-container-environment</key>
<string>{telegram_icloud_environment}</string>
""".format(
    telegram_team_id=telegram_team_id,
    telegram_bundle_id=telegram_bundle_id,
    telegram_icloud_environment="Production" if telegram_aps_environment == "production" else "Development"
)

associated_domains_fragment = "" if telegram_bundle_id not in official_bundle_ids else """
<key>com.apple.developer.associated-domains</key>
<array>
    <string>applinks:telegram.me</string>
    <string>applinks:t.me</string>
    <string>applinks:*.t.me</string>
    <string>webcredentials:t.me</string>
    <string>webcredentials:telegram.org</string>
</array>
"""

siri_fragment = "" if not telegram_enable_siri else """
<key>com.apple.developer.siri</key>
<true/>
"""

aps_fragment = "" if telegram_aps_environment == "" else """
<key>aps-environment</key>
<string>{telegram_aps_environment}</string>
""".format(telegram_aps_environment=telegram_aps_environment)

# Telenok fork: the App Group is back for push notifications. The NotificationService extension reads the
# account data from group.<bundle id> and the notification keys from the keychain group <team>.<bundle id>
# (BuildConfig.keychainAccessGroup), as in Telegram. Both need explicit App IDs with App Groups and Push
# Notifications in the Apple team and profiles that carry them (telenok-scripts/build-device.sh). Builds
# 100000-100017 kept their data in the app's own container; AppDelegate moves it into the group once.
app_groups_fragment = """
    <key>application-identifier</key>
    <string>{telegram_team_id}.{telegram_bundle_id}</string>
    <key>com.apple.security.application-groups</key>
    <array>
        <string>group.{telegram_bundle_id}</string>
    </array>
    <key>keychain-access-groups</key>
    <array>
        <string>{telegram_team_id}.{telegram_bundle_id}</string>
    </array>
""".format(
    telegram_team_id=telegram_team_id,
    telegram_bundle_id=telegram_bundle_id
)

official_communication_notifications_fragment = """
<key>com.apple.developer.usernotifications.communication</key>
<true/>
"""
communication_notifications_fragment = official_communication_notifications_fragment if telegram_bundle_id in official_bundle_ids else ""

official_notification_filtering_fragment = """
<key>com.apple.developer.usernotifications.filtering</key>
<true/>
"""
notification_filtering_fragment = official_notification_filtering_fragment if telegram_bundle_id == "ph.telegra.Telegraph" else ""

official_background_gpu_fragment = """
<key>com.apple.developer.background-tasks.continued-processing.gpu</key>
<true/>
"""
background_gpu_fragment = official_background_gpu_fragment if telegram_bundle_id == "ph.telegra.Telegraph" else ""

plist_fragment(
    name = "TelegramEntitlements",
    extension = "entitlements",
    template = "".join([
        aps_fragment,
        app_groups_fragment,
        siri_fragment,
        associated_domains_fragment,
        icloud_fragment,
        unrestricted_voip_fragment,
        carplay_fragment,
        communication_notifications_fragment,
        notification_filtering_fragment,
        background_gpu_fragment,
    ])
)

app_version_variable(
    name = "AppVersionVariable",
)

genrule(
    name = "VersionInfoPlist",
    srcs = ["//:versions.json"],
    outs = ["VersionInfoPlist.plist"],
    toolchains = [":AppVersionVariable"],
    cmd = """
        version="$(TELENOK_APP_VERSION)"
        if [ -z "$$version" ]; then
            version=$$(python3 -c "import json; print(json.load(open('$(location //:versions.json)'))['app'])")
        fi
        cat > $@ <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleShortVersionString</key>
    <string>$$version</string>
</dict>
</plist>
PLIST
    """,
)

plist_fragment(
    name = "RequiredDeviceCapabilitiesPlist",
    extension = "plist",
    template =
    """
    <key>UIRequiredDeviceCapabilities</key>
    <array>
        <string>arm64</string>
    </array>
    """
)

plist_fragment(
    name = "AppNameInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleDisplayName</key>
    <string>Telenok</string>
    """,
    visibility = ["//submodules/TelenokStrip:__pkg__"],
)

plist_fragment(
    name = "SwiftSignalKitInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.TlkSignals</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>TlkSignals</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

ios_framework(
    name = "SwiftSignalKitFramework",
    # In the app as TlkSignals.framework (OD-340 names; the Swift module stays SwiftSignalKit).
    bundle_name = "TlkSignals",
    bundle_id = "{telegram_bundle_id}.TlkSignals".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":SwiftSignalKitInfoPlist",
        ":BuildNumberInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
    ],
    minimum_os_version = minimum_os_version,
    extension_safe = True,
    ipa_post_processor = strip_framework,
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
    ],
)

plist_fragment(
    name = "PostboxInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.TlkStore</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>TlkStore</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

ios_framework(
    name = "PostboxFramework",
    # In the app as TlkStore.framework (OD-340 names; the Swift module stays Postbox).
    bundle_name = "TlkStore",
    bundle_id = "{telegram_bundle_id}.TlkStore".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":PostboxInfoPlist",
        ":BuildNumberInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
    ],
    frameworks = [
        ":SwiftSignalKitFramework",
    ],
    minimum_os_version = minimum_os_version,
    extension_safe = True,
    ipa_post_processor = strip_framework,
    deps = [
        "//submodules/Postbox:Postbox",
    ],
)

plist_fragment(
    name = "TelegramCoreInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.TlkCore</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>TlkCore</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

# TelegramCoreFramework exports only what its clients use: TelegramUI (linked into
# TelegramUIFramework), the app binary and every extension. See framework_exported_symbols.bzl.
framework_exported_symbols(
    name = "TelegramCoreFrameworkExportedSymbols",
    framework_deps = [
        "//submodules/TelegramCore:TelegramCore",
    ],
    provided_by_frameworks = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Postbox:Postbox",
    ],
    clients = [
        "//submodules/TelegramUI:TelegramUI",
        ":Lib",
        ":ShareExtensionLib",
        ":NotificationContentExtensionLib",
        ":BroadcastUploadExtensionLib",
        ":WidgetExtensionLib",
        ":IntentsExtensionLib",
        "//Telegram/NotificationService:NotificationServiceExtensionLib",
    ],
)

ios_framework(
    name = "TelegramCoreFramework",
    # In the app as TlkCore.framework (OD-340 names; the Swift module stays TelegramCore).
    bundle_name = "TlkCore",
    bundle_id = "{telegram_bundle_id}.TlkCore".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":TelegramCoreInfoPlist",
        ":BuildNumberInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
    ],
    frameworks = [
        ":SwiftSignalKitFramework",
        ":PostboxFramework",
    ],
    minimum_os_version = minimum_os_version,
    extension_safe = True,
    ipa_post_processor = strip_framework,
    # Exports only what TelegramUI, the app binary and the extensions use. TelegramApi, private to
    # TelegramCore, is therefore never exported (it used to need -unexported_symbol patterns).
    # Release only: debug keeps every symbol exported (debugger, faster edit-build cycle).
    exported_symbols_lists = select({
        ":debug": [],
        "//conditions:default": [":TelegramCoreFrameworkExportedSymbols"],
    }),
    deps = [
        "//submodules/TelegramCore:TelegramCore",
    ],
    visibility = [
        "//visibility:public",
    ]
)

# `strip -x -S`: drops every local symbol (what the exported-symbols lists hid) and the debug ones. Never `-T`:
# it deletes *exported* Swift symbols from the nlist, which sets MH_NLIST_OUTOFSYNC_WITH_DYLDINFO, and then
# `nm` rebuilds names from dyld info and ObjC metadata (every ObjC class, method and ivar, hidden Swift
# classes as _OBJC_CLASS_$__TtC...). With -x -S the nlist is exactly the export trie (uniq-surface, OD-349).
genrule(
    name = "StripFramework",
    cmd_bash =
"""
    echo 'for f in $$1/*.framework; do binary_name=`echo $$(basename $$f) | sed -e "s/\\\\.framework//"`; strip -x -S $$f/$$binary_name; done;' > $(location StripFramework.sh)
    echo '' >> $(location StripFramework.sh)
""",
    outs = [
        "StripFramework.sh",
    ],
    executable = True,
    visibility = [
        "//visibility:public",
    ]
)

genrule(
    name = "GenerateAddAlternateIcons",
    srcs = [
        "Telegram-iOS/AddAlternateIcons.sh",
    ],
    cmd_bash =
"""
    cat $(location Telegram-iOS/AddAlternateIcons.sh) >> $(location AddAlternateIcons.sh)
""",
    outs = [
        "AddAlternateIcons.sh",
    ],
    executable = True,
    visibility = [
        "//visibility:public",
    ]
)

sh_binary(
    name = "AddAlternateIcons",
    data = [
        "Telegram-iOS/AlternateIcons.plist",
        "Telegram-iOS/AlternateIcons-iPad.plist",
    ],
    srcs = [":GenerateAddAlternateIcons"],
)

plist_fragment(
    name = "TelegramUIInfoPlist",
    extension = "plist",
    template =
    """
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.TlkUI</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleName</key>
    <string>TlkUI</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

# TelegramUIFramework (TlkUI) is the app's only framework (uniq-surface, OD-349): SwiftSignalKit,
# Postbox and TelegramCore are linked into it statically, and so is the code of the Share and
# NotificationService extensions, whose own binaries are empty stubs (:ExtensionStub). Its clients (the app
# binary and the stubs) import nothing from it, so it exports nothing: no Swift type, ObjC class or C symbol
# of the app is left in any symbol table. See framework_exported_symbols.bzl and Telegram/CLAUDE.md.
framework_exported_symbols(
    name = "TelegramUIFrameworkExportedSymbols",
    framework_deps = [
        "//submodules/TelegramUI:TelegramUI",
        ":ShareExtensionLib",
        "//Telegram/NotificationService:NotificationServiceExtensionLib",
    ],
    clients = [
        ":Lib",
        ":ExtensionStub",
    ],
)

ios_framework(
    name = "TelegramUIFramework",
    # In the app as TlkUI.framework (OD-340 names; the Swift module stays TelegramUI).
    bundle_name = "TlkUI",
    bundle_id = "{telegram_bundle_id}.TlkUI".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":TelegramUIInfoPlist",
        ":BuildNumberInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
    ],
    minimum_os_version = minimum_os_version,
    extension_safe = True,
    ipa_post_processor = strip_framework,
    # Release only: debug keeps every symbol exported (debugger, faster edit-build cycle).
    exported_symbols_lists = select({
        ":debug": [],
        "//conditions:default": [":TelegramUIFrameworkExportedSymbols"],
    }),
    deps = [
        "//submodules/TelegramUI:TelegramUI",
        # The extensions' code lives here; their binaries are :ExtensionStub. The principal classes are
        # found by their ObjC names (Sebosav, Merimam) in every loaded image.
        ":ShareExtensionLib",
        "//Telegram/NotificationService:NotificationServiceExtensionLib",
    ] + debug_deps,
)

# The whole binary of the Share and NotificationService extensions: their code is in TelegramUIFramework,
# which every extension links (rules_apple always links a `frameworks` dylib, and nothing passes
# -dead_strip_dylibs). The entry point is NSExtensionMain; it loads NSExtensionPrincipalClass by name.
swift_library(
    name = "ExtensionStub",
    module_name = "ExtensionStub",
    srcs = [
        "Telegram-iOS/ExtensionStub.swift",
    ],
)

plist_fragment(
    name = "ShareInfoPlist",
    extension = "plist",
    template = 
    """
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.Share</string>
    <key>CFBundleName</key>
    <string>Telenok</string>
    <key>CFBundlePackageType</key>
    <string>XPC!</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionAttributes</key>
        <dict>
            <key>IntentsSupported</key>
            <array>
                <string>INSendMessageIntent</string>
            </array>
            <key>NSExtensionActivationRule</key>
            <string>SUBQUERY (
    extensionItems,
    $extensionItem,
    SUBQUERY (
        $extensionItem.attachments,
        $attachment,
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.file-url" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.movie" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.image" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.url" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.text" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.audio" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.data" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "public.vcard" ||
        ANY $attachment.registeredTypeIdentifiers UTI-CONFORMS-TO "com.apple.pkpass"
    ).@count == $extensionItem.attachments.@count
).@count &gt; 0</string>
        </dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.share-services</string>
        <key>NSExtensionPrincipalClass</key>
        <string>Sebosav</string>
    </dict>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    visibility = ["//submodules/TelenokStrip:__pkg__"],
)

swift_library(
    name = "ShareExtensionLib",
    module_name = "Tefimelo",
    srcs = glob([
        "Share/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TelegramUI",
        "//submodules/PasscodeCore",
        "//submodules/TelegramUI/Components/ShareExtensionContext"
    ],
)

# Telenok fork: like the NotificationService extension, the Share extension states its App Group (account data)
# and keychain group (device encryption parameters, BuildConfig.keychainAccessGroup) explicitly.
plist_fragment(
    name = "ShareExtensionEntitlements",
    extension = "entitlements",
    template = """
<key>application-identifier</key>
<string>{telegram_team_id}.{telegram_bundle_id}.Share</string>
<key>com.apple.security.application-groups</key>
<array>
    <string>group.{telegram_bundle_id}</string>
</array>
<key>keychain-access-groups</key>
<array>
    <string>{telegram_team_id}.{telegram_bundle_id}</string>
</array>
""".format(
        telegram_team_id = telegram_team_id,
        telegram_bundle_id = telegram_bundle_id,
    ),
)

ios_extension(
    name = "ShareExtension",
    # In the app as PlugIns/TlkShare.appex (executable TlkShare). Signing goes by bundle_id, which stays.
    bundle_name = "TlkShare",
    entitlements = ":ShareExtensionEntitlements.entitlements",
    bundle_id = "{telegram_bundle_id}.Share".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":ShareInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":BuildNumberInfoPlist",
        ":AppNameInfoPlist",
    ],
    minimum_os_version = minimum_os_version,
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": "@build_configuration//provisioning:Share.mobileprovision",
    }),
    deps = [":ExtensionStub"],
    frameworks = [
        ":TelegramUIFramework"
    ],
)

plist_fragment(
    name = "NotificationContentInfoPlist",
    extension = "plist",
    template = 
    """
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.NotificationContent</string>
    <key>CFBundleName</key>
    <string>Telenok</string>
    <key>CFBundlePackageType</key>
    <string>XPC!</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionAttributes</key>
        <dict>
            <key>UNNotificationExtensionCategory</key>
            <array>
                <string>withReplyMedia</string>
                <string>withMuteMedia</string>
            </array>
            <key>UNNotificationExtensionInitialContentSizeRatio</key>
            <real>0.0001</real>
        </dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.usernotifications.content-extension</string>
        <key>NSExtensionPrincipalClass</key>
        <string>NotificationViewController</string>
    </dict>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

swift_library(
    name = "NotificationContentExtensionLib",
    module_name = "NotificationContentExtensionLib",
    srcs = glob([
        "NotificationContent/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TelegramUI:TelegramUI",
        "//submodules/PasscodeCore",
    ],
)

'''genrule(
    name = "SetMinOsVersionNotificationContentExtension",
    cmd_bash =
"""
    name=NotificationContentExtension.appex
    cat $(location PatchMinOSVersion.source.sh) | sed -e "s/<<<MIN_OS_VERSION>>>/10\\.0/g" | sed -e "s/<<<NAME>>>/$$name/g" > $(location SetMinOsVersionNotificationContentExtension.sh)
""",
    srcs = [
        "PatchMinOSVersion.source.sh",
    ],
    outs = [
        "SetMinOsVersionNotificationContentExtension.sh",
    ],
    executable = True,
    visibility = [
        "//visibility:public",
    ]
)'''

ios_extension(
    name = "NotificationContentExtension",
    bundle_id = "{telegram_bundle_id}.NotificationContent".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":NotificationContentInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":BuildNumberInfoPlist",
        ":AppNameInfoPlist",
    ],
    minimum_os_version = minimum_os_version, # maintain the same minimum OS version across extensions
    #ipa_post_processor = ":SetMinOsVersionNotificationContentExtension",
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": "@build_configuration//provisioning:NotificationContent.mobileprovision",
    }),
    deps = [":NotificationContentExtensionLib"],
    frameworks = [
        ":TelegramUIFramework"
    ],
)

plist_fragment(
    name = "WidgetInfoPlist",
    extension = "plist",
    template = 
    """
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.Widget</string>
    <key>CFBundleName</key>
    <string>Telenok</string>
    <key>CFBundlePackageType</key>
    <string>XPC!</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.widgetkit-extension</string>
    </dict>
    <key>UIRequiredDeviceCapabilities</key>
    <array>
        <string>arm64</string>
    </array>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

filegroup(
    name = "WidgetAssets",
    srcs = glob(["WidgetKitWidget/WidgetImages.xcassets/**"]),
    visibility = ["//visibility:public"],
)

swift_library(
    name = "WidgetExtensionLib",
    module_name = "WidgetExtensionLib",
    srcs = glob([
        "WidgetKitWidget/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = [
        ":WidgetAssets",
    ],
    deps = [
        "//submodules/BuildConfig:BuildConfig",
        "//submodules/WidgetItems:WidgetItems_iOS14",
        "//submodules/WidgetItemsUtils:WidgetItemsUtils",
        "//submodules/AppLockState:AppLockState",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/PasscodeCore",
        "//Telegram:GeneratedSources",
    ],
)

genrule(
    name = "SetMinOsVersionWidgetExtension",
    cmd_bash =
"""
    name=WidgetExtension.appex
    cat $(location PatchMinOSVersion.source.sh) | sed -e "s/<<<MIN_OS_VERSION>>>/14\\.0/g" | sed -e "s/<<<NAME>>>/$$name/g" > $(location SetMinOsVersionWidgetExtension.sh)
""",
    srcs = [
        "PatchMinOSVersion.source.sh",
    ],
    outs = [
        "SetMinOsVersionWidgetExtension.sh",
    ],
    executable = True,
    visibility = [
        "//visibility:public",
    ]
)

ios_extension(
    name = "WidgetExtension",
    bundle_id = "{telegram_bundle_id}.Widget".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":WidgetInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":BuildNumberInfoPlist",
        ":AppNameInfoPlist",
    ],
    minimum_os_version = minimum_os_version, # maintain the same minimum OS version across extensions
    # Deliberately NOT patched down: this used to stamp MinimumOSVersion=14.0 so a WidgetKit
    # extension could ship while the app min was 13.0. Now that the app min is >= 14, stamping
    # a plist minimum *below* the binary's minos makes App Store validation reject the bundle
    # (error 90208). Same reason the other extensions' patches are commented out.
    #ipa_post_processor = ":SetMinOsVersionWidgetExtension",
    #provides_main = True,
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": "@build_configuration//provisioning:Widget.mobileprovision",
    }),
    deps = [
        ":WidgetExtensionLib",
    ],
    frameworks = [
        ":SwiftSignalKitFramework",
        ":PostboxFramework",
        ":TelegramCoreFramework",
    ],
    visibility = [
        "//visibility:public",
    ]
)

plist_fragment(
    name = "IntentsInfoPlist",
    extension = "plist",
    template = 
    """
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.SiriIntents</string>
    <key>CFBundleName</key>
    <string>Telenok</string>
    <key>CFBundlePackageType</key>
    <string>XPC!</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionAttributes</key>
        <dict>
            <key>IntentsRestrictedWhileLocked</key>
            <array/>
            <key>IntentsRestrictedWhileProtectedDataUnavailable</key>
            <array/>
            <key>IntentsSupported</key>
            <array>
                <string>INSendMessageIntent</string>
                <string>INStartAudioCallIntent</string>
                <string>INSearchForMessagesIntent</string>
                <string>INSetMessageAttributeIntent</string>
                <string>INSearchCallHistoryIntent</string>
                <string>SelectFriendsIntent</string>
                <string>SelectAvatarFriendsIntent</string>
            </array>
        </dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.intents-service</string>
        <key>NSExtensionPrincipalClass</key>
        <string>IntentHandler</string>
    </dict>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

swift_intent_library(
    name = "GeneratedSources",
    src = "SiriIntents/en.lproj/Intents.intentdefinition",
    module_name = "GeneratedSources",
    visibility = ["//visibility:public"],
)

filegroup(
    name = "IntentsAssets",
    srcs = glob(["SiriIntents/IntentsImages.xcassets/**"]),
    visibility = ["//visibility:public"],
)

swift_library(
    name = "IntentsExtensionLib",
    module_name = "IntentsExtensionLib",
    srcs = glob([
        "SiriIntents/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    data = glob([
        "SiriIntents/{}.lproj/Intents.intentdefinition".format(language) for language in telenok_languages
    ]) + [
        ":IntentsAssets"
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Postbox:Postbox",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/BuildConfig:BuildConfig",
        # Every network runs mthell, the extensions' too (OD-342, plan 1.1 step 1).
        "//submodules/MTProtoRustEngine:MTHellEngine",
        "//submodules/AppLockState:AppLockState",
        "//submodules/PasscodeCore",
        "//Telegram:GeneratedSources",
        "//submodules/WidgetItems:WidgetItems",
    ],
)

swift_library(
    name = "IntentsExtensionTestsLib",
    testonly = True,
    srcs = glob([
        "SiriIntentsTests/**/*.swift",
    ]),
    deps = [
        ":IntentsExtensionLib",
        "//submodules/Postbox:Postbox",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
    ],
)

ios_test_runner(
    name = "IntentsExtensionTestRunner",
    device_type = "iPhone 17",
    os_version = "26.5",
)

ios_unit_test(
    name = "IntentsExtensionTests",
    minimum_os_version = minimum_os_version,
    runner = ":IntentsExtensionTestRunner",
    deps = [
        ":IntentsExtensionTestsLib",
    ],
    visibility = [
        "//visibility:public",
    ],
)

'''genrule(
    name = "SetMinOsVersionIntentsExtension",
    cmd_bash =
"""
    name=IntentsExtension.appex
    cat $(location PatchMinOSVersion.source.sh) | sed -e "s/<<<MIN_OS_VERSION>>>/10\\.0/g" | sed -e "s/<<<NAME>>>/$$name/g" > $(location SetMinOsVersionIntentsExtension.sh)
""",
    srcs = [
        "PatchMinOSVersion.source.sh",
    ],
    outs = [
        "SetMinOsVersionIntentsExtension.sh",
    ],
    executable = True,
    visibility = [
        "//visibility:public",
    ]
)'''

ios_extension(
    name = "IntentsExtension",
    bundle_id = "{telegram_bundle_id}.SiriIntents".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":IntentsInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":BuildNumberInfoPlist",
        ":AppNameInfoPlist",
    ],
    minimum_os_version = minimum_os_version, # maintain the same minimum OS version across extensions
    #ipa_post_processor = ":SetMinOsVersionIntentsExtension",
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": "@build_configuration//provisioning:Intents.mobileprovision",
    }),
    deps = [":IntentsExtensionLib"],
    frameworks = [
        ":SwiftSignalKitFramework",
        ":PostboxFramework",
        ":TelegramCoreFramework",
    ],
)

plist_fragment(
    name = "BroadcastUploadInfoPlist",
    extension = "plist",
    template = 
    """
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.BroadcastUpload</string>
    <key>CFBundleName</key>
    <string>Telenok</string>
    <key>CFBundlePackageType</key>
    <string>XPC!</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.broadcast-services-upload</string>
        <key>NSExtensionPrincipalClass</key>
        <string>BroadcastUploadSampleHandler</string>
        <key>RPBroadcastProcessMode</key>
        <string>RPBroadcastProcessModeSampleBuffer</string>
    </dict>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    )
)

swift_library(
    name = "BroadcastUploadExtensionLib",
    module_name = "BroadcastUploadExtensionLib",
    srcs = glob([
        "BroadcastUpload/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TelegramUI:TelegramUI",
        "//submodules/TelegramVoip:TelegramVoip",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/BuildConfig:BuildConfig",
        "//submodules/WidgetItems:WidgetItems",
    ],
)

'''genrule(
    name = "SetMinOsVersionBroadcastUploadExtension",
    cmd_bash =
"""
    name=BroadcastUploadExtension.appex
    cat $(location PatchMinOSVersion.source.sh) | sed -e "s/<<<MIN_OS_VERSION>>>/11\\.0/g" | sed -e "s/<<<NAME>>>/$$name/g" > $(location SetMinOsVersionBroadcastUploadExtension.sh)
""",
    srcs = [
        "PatchMinOSVersion.source.sh",
    ],
    outs = [
        "SetMinOsVersionBroadcastUploadExtension.sh",
    ],
    executable = True,
    visibility = [
        "//visibility:public",
    ]
)'''

ios_extension(
    name = "BroadcastUploadExtension",
    bundle_id = "{telegram_bundle_id}.BroadcastUpload".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":BroadcastUploadInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":BuildNumberInfoPlist",
        ":AppNameInfoPlist",
    ],
    minimum_os_version = minimum_os_version, # maintain the same minimum OS version across extensions
    #ipa_post_processor = ":SetMinOsVersionBroadcastUploadExtension",
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": "@build_configuration//provisioning:BroadcastUpload.mobileprovision",
    }),
    deps = [":BroadcastUploadExtensionLib"],
    frameworks = [
        ":TelegramUIFramework",
    ],
)

plist_fragment(
    name = "NotificationServiceInfoPlist",
    extension = "plist",
    template = 
    """
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}.NotificationService</string>
    <key>CFBundleName</key>
    <string>Telenok</string>
    <key>CFBundlePackageType</key>
    <string>XPC!</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.usernotifications.service</string>
        <key>NSExtensionPrincipalClass</key>
        <string>Merimam</string>
        <key>NSExtensionAttributes</key>
        <dict>
            <key>IntentsSupported</key>
            <array>
                <string>INSendMessageIntent</string>
            </array>
        </dict>
    </dict>
    """.format(
        telegram_bundle_id = telegram_bundle_id
    ),
    visibility = ["//submodules/TelenokStrip:__pkg__"],
)

# Telenok fork: explicit, not taken from the profile, so the extension shares exactly the app's App Group
# (account data) and keychain group (notification keys, BuildConfig.keychainAccessGroup).
plist_fragment(
    name = "NotificationServiceEntitlements",
    extension = "entitlements",
    template = "".join([
        aps_fragment,
        """
    <key>application-identifier</key>
    <string>{telegram_team_id}.{telegram_bundle_id}.NotificationService</string>
    <key>com.apple.security.application-groups</key>
    <array>
        <string>group.{telegram_bundle_id}</string>
    </array>
    <key>keychain-access-groups</key>
    <array>
        <string>{telegram_team_id}.{telegram_bundle_id}</string>
    </array>
""".format(
            telegram_team_id = telegram_team_id,
            telegram_bundle_id = telegram_bundle_id,
        ),
    ]),
)

ios_extension(
    name = "NotificationServiceExtension" + notificationServiceExtensionVersion,
    entitlements = ":NotificationServiceEntitlements.entitlements",
    bundle_id = "{telegram_bundle_id}.NotificationService".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = [
        "iphone",
        "ipad",
    ],
    infoplists = [
        ":NotificationServiceInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":BuildNumberInfoPlist",
        ":AppNameInfoPlist",
    ],
    minimum_os_version = minimum_os_version, # maintain the same minimum OS version across extensions
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": "@build_configuration//provisioning:NotificationService.mobileprovision",
    }),
    deps = [":ExtensionStub"],
    frameworks = [
        ":TelegramUIFramework",
    ],
)

plist_fragment(
    name = "TelegramInfoPlist",
    extension = "plist",
    template = 
    """
    <key>BGTaskSchedulerPermittedIdentifiers</key>
    <array>
        <string>{telegram_bundle_id}.refresh</string>
        <string>{telegram_bundle_id}.cleanup</string>
        <string>{telegram_bundle_id}.upload.*</string>
    </array>
    <key>CFBundleAllowMixedLocalizations</key>
    <true/>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>ru</string>
    </array>
    <key>CFBundleDisplayName</key>
    <string>Telenok</string>
    <key>CFBundleIdentifier</key>
    <string>{telegram_bundle_id}</string>
    <key>CFBundleName</key>
    <string>Telenok</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleSignature</key>
    <string>????</string>
    <key>ITSAppUsesNonExemptEncryption</key>
    <false/>
    <key>LSApplicationQueriesSchemes</key>
    <array>
        <string>instagram</string>
        <string>comgooglemaps-x-callback</string>
        <string>foursquare</string>
        <string>here-location</string>
        <string>yandexmaps</string>
        <string>yandexnavi</string>
        <string>yandextaxi</string>
        <string>yangoride</string>
        <string>comgooglemaps</string>
        <string>youtube</string>
        <string>twitter</string>
        <string>vk</string>
        <string>waze</string>
        <string>googlechrome</string>
        <string>firefox</string>
        <string>touch-http</string>
        <string>yandexbrowser-open-url</string>
        <string>vimeo</string>
        <string>vine</string>
        <string>coub</string>
        <string>uber</string>
        <string>citymapper</string>
        <string>lyft</string>
        <string>opera-http</string>
        <string>firefox-focus</string>
        <string>ddgQuickLink</string>
        <string>moovit</string>
        <string>alook</string>
        <string>dgis</string>
        <string>microsoft-edge-http</string>
        <string>brave</string>
        <string>onionhttp</string>
        <string>ucbrowser</string>
        <string>dolphin</string>
        <string>instagram-stories</string>
        <string>yangomaps</string>
        <string>vivaldi</string>
        <string>rizogo</string>
    </array>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
    <key>NSBluetoothAlwaysUsageDescription</key>
    <string>To send messages through nearby phones when you have no signal, and to help them the same way.</string>
    <key>NSBonjourServices</key>
    <array>
        <string>_tlnr._tcp</string>
    </array>
    <key>NSCameraUsageDescription</key>
    <string>Telenok needs this so that you can take and share photos and videos and make video calls.</string>
    <key>NSContactsUsageDescription</key>
    <string>Telenok syncs your contacts so you can find your friends who are already here.</string>
    <key>NSFaceIDUsageDescription</key>
    <string>Face ID lets you open Telenok when a passcode is set.</string>
    <key>NSLocalNetworkUsageDescription</key>
    <string>To pass messages quickly to phones nearby.</string>
    <key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
    <string>When you choose to share your live location with friends in a chat, Telenok needs background access to your location to keep them updated for the duration of the live sharing.</string>
    <key>NSLocationAlwaysUsageDescription</key>
    <string>When you choose to share your live location with friends in a chat, Telenok needs background access to your location to keep them updated for the duration of the live sharing.</string>
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>Telenok uses your location only when you share it in a chat or look for places nearby.</string>
    <key>NSMicrophoneUsageDescription</key>
    <string>Telenok needs this so that you can record voice messages and videos with sound and make calls.</string>
    <key>NSMotionUsageDescription</key>
    <string>Telenok uses your phone's motion so that the camera, QR codes and mini apps can react when you tilt or turn it.</string>
    <key>NSPhotoLibraryAddUsageDescription</key>
    <string>Telenok needs this so that you can save photos and videos to your photo library.</string>
    <key>NSPhotoLibraryUsageDescription</key>
    <string>Telenok needs this so that you can share photos and videos from your library, set chat wallpapers and post stories.</string>
    <key>NSSiriUsageDescription</key>
    <string>Siri can send and read Telenok messages for you.</string>
    <key>NSSpeechRecognitionUsageDescription</key>
    <string>Telenok needs this to transcribe voice messages when you ask for it.</string>
    <key>NSUserActivityTypes</key>
    <array>
        <string>INSendMessageIntent</string>
    </array>
    <key>UIApplicationSceneManifest</key>
    <dict>
        <key>UIApplicationSupportsMultipleScenes</key>
        <false/>
        <key>UISceneConfigurations</key>
        <dict>
            <key>UIWindowSceneSessionRoleApplication</key>
            <array>
                <dict>
                    <key>UISceneConfigurationName</key>
                    <string>Vozuripa</string>
                    <key>UISceneDelegateClassName</key>
                    <string>Ginutuk</string>
                </dict>
            </array>
        </dict>
    </dict>
    <key>UIBackgroundModes</key>
    <array>
        <string>audio</string>
        <string>bluetooth-central</string>
        <string>bluetooth-peripheral</string>
        <string>fetch</string>
        <string>location</string>
        <string>remote-notification</string>
        <string>voip</string>
        <string>processing</string>
    </array>
    <key>UIDeviceFamily</key>
    <array>
        <integer>1</integer>
        <integer>2</integer>
    </array>
    <key>UIFileSharingEnabled</key>
    <false/>
    <key>UILaunchStoryboardName</key>
    <string>StartBoard</string>
    <key>UIRequiresPersistentWiFi</key>
    <true/>
    <key>UIStatusBarStyle</key>
    <string>UIStatusBarStyleDefault</string>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>
    <key>UISupportedInterfaceOrientations~ipad</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationPortraitUpsideDown</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>
    <key>UIViewControllerBasedStatusBarAppearance</key>
    <true/>
    <key>UIViewEdgeAntialiasing</key>
    <false/>
    <key>UIViewGroupOpacity</key>
    <false/>
    <key>UTImportedTypeDeclarations</key>
    <array>
        <dict>
            <key>UTTypeConformsTo</key>
            <array>
                <string>public.data</string>
            </array>
            <key>UTTypeDescription</key>
            <string>Telenok Color Theme File</string>
            <key>UTTypeIconFiles</key>
            <array>
                <string>Telenok60x60@2x.png</string>
            </array>
            <key>UTTypeIdentifier</key>
            <string>me.telenok.theme</string>
            <key>UTTypeTagSpecification</key>
            <dict>
                <key>public.filename-extension</key>
                <array>
                    <string>tgios-theme</string>
                </array>
            </dict>
        </dict>
    </array>
    <key>CADisableMinimumFrameDurationOnPhone</key>
    <true/>
    <key>UIApplicationSupportsIndirectInputEvents</key>
    <true/>
    """.format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    visibility = ["//submodules/TelenokStrip:__pkg__"],
)

local_provisioning_profile(
    name = "Telegram_local_profile",
    profile_name = "iOS Team Provisioning Profile: {}".format(telegram_bundle_id),
    team_id = telegram_team_id,
)

xcode_provisioning_profile(
   name = "Telegram_xcode_profile",
   managed_by_xcode = True,
   provisioning_profile = ":Telegram_local_profile",
)

ios_application(
    name = "Telegram",
    # Telenok (OD-340): the bundle is Telenok.app with the executable Telenok; the target (and so
    # bazel-bin/Telegram/Telegram.ipa) keeps its name for Make.py. The bundle id, App Group and keychain group stay:
    # an update over an installed build keeps its data and login.
    bundle_name = "Telenok",
    bundle_id = "{telegram_bundle_id}".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = ["iphone", "ipad"],
    minimum_os_version = minimum_os_version,
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": ":Telegram_xcode_profile" if telegram_use_xcode_managed_codesigning else "@build_configuration//provisioning:Telegram.mobileprovision",
    }),
    entitlements = ":TelegramEntitlements.entitlements",
    infoplists = [
        ":TelegramInfoPlist",
        ":BuildNumberInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":UrlTypesInfoPlist",
        ":ApsEnvironmentInfoPlist",
    ],
    app_icons = [ ":{}_icon".format(name) for name in composer_icon_folders ],
    alternate_icons = [
        ":{}".format(name) for name in alternate_icon_folders
    ],
    resources = [
        ":LaunchScreen",
        # App Store privacy manifest: the required-reason APIs the app uses (UserDefaults incl. the App Group,
        # file timestamps, boot time, disk space); no tracking. Collected data types follow App Store Connect.
        "Telegram-iOS/PrivacyInfo.xcprivacy",
        #":DefaultAppIcon",
    ],
    frameworks = [
        ":TelegramUIFramework",
    ],
    strings = [
        ":AppStringResources",
    ],
    # Telenok fork: the Share extension (Telenok in the iOS share sheet) and the NotificationService extension
    # (decrypts pushes). Telegram's other extensions (NotificationContent, Intents, Widget, BroadcastUpload)
    # need App IDs and profiles of their own and are not part of Telenok yet.
    extensions = select({
        ":disableExtensionsSetting": [],
        "//conditions:default": [
            ":ShareExtension",
            ":NotificationServiceExtension" + notificationServiceExtensionVersion,
        ],
    }),
    deps = [
        ":Lib",
    ],
    visibility = ["//visibility:public"],
)

xcodeproj(
    name = "Telegram_xcodeproj",
    bazel_path = telegram_bazel_path,
    project_name = "Telegram",
    tags = ["manual"],
    top_level_targets = [
        top_level_target(":Telegram", target_environments = ["device", "simulator"]),
        ":iOSAppUITestSuite",
    ],
    xcode_configurations = {
        "Debug": {
            "//command_line_option:compilation_mode": "dbg",
        },
        "Release": {
            "//command_line_option:compilation_mode": "opt",
        },
    },
    default_xcode_configuration = "Debug"
)

filegroup(
    name = "TestSources",
    srcs = glob(["Tests/Sources/**/*.swift"]),
)

ios_test_runner(
    name = "iPhone-17__26.2",
    device_type = "iPhone 17",
    os_version = "26.2",
)


swift_library(
    name = "iOSAppUITestSuite.library",
    testonly = True,
    srcs = [":TestSources"],
    module_name = "iOSAppUITestSuite",
    tags = ["manual"],
)

ios_ui_test_suite(
    name = "iOSAppUITestSuite",
    bundle_id = "org.telegram.Telegram-iOS-uitests",
    minimum_os_version = minimum_os_version,
    runners = [
        ":iPhone-17__26.2",
    ],
    tags = ["manual"],
    test_host = "//Telegram",
    visibility = ["@rules_xcodeproj//xcodeproj:generated"],
    deps = [":iOSAppUITestSuite.library"],
)

# Temporary targets used to simplify build tests

ios_application(
    name = "libvpx_build_test",
    bundle_id = "{telegram_bundle_id}".format(
        telegram_bundle_id = telegram_bundle_id,
    ),
    families = ["iphone", "ipad"],
    minimum_os_version = minimum_os_version,
    provisioning_profile = select({
        ":disableProvisioningProfilesSetting": None,
        "//conditions:default": "@build_configuration//provisioning:Telegram.mobileprovision",
    }),
    entitlements = ":TelegramEntitlements.entitlements",
    infoplists = [
        ":TelegramInfoPlist",
        ":BuildNumberInfoPlist",
        ":VersionInfoPlist",
        ":RequiredDeviceCapabilitiesPlist",
        ":UrlTypesInfoPlist",
    ],
    deps = [
        "//third-party/libvpx:vpx",
    ],
)

# Actual generated localization resources for unhosted preview integration tests.
filegroup(
    name = "InstantPagePreviewTestStrings",
    testonly = True,
    srcs = [
        ":GeneratedPresentationStrings/Resources/PresentationStrings.data",
        "Telegram-iOS/en.lproj/Localizable.strings",
    ],
    visibility = ["//submodules/ChatListUI:__pkg__"],
)

# For //submodules/TelenokStrip:TelenokStripTests (the framework bundle names, Telenok's English strings).
exports_files(["BUILD", "Telegram-iOS/en.lproj/Localizable.strings"])
