load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load("@rules_shell//shell:sh_test.bzl", "sh_test")

# Host test: the profile picture as in 1.0.100041 (56 at rest, 4 pt from the rim, 48 selected; owner hub 16181).
sh_test(
    name = "TabBarAvatarGeometryTest",
    srcs = ["Tests/avatar_geometry_test.sh"],
    args = ["$(rootpath Sources/TelenokStyle.swift)"],
    data = ["Sources/TelenokStyle.swift"],
)

swift_library(
    name = "TabBarUI",
    module_name = "Limesuna",
    srcs = glob([
		"Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/AsyncDisplayKit",
        "//submodules/Display",
    	"//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/AnimatedStickerNode",
        "//submodules/TelegramAnimatedStickerNode",
        "//submodules/TelegramPresentationData",
        "//submodules/ComponentFlow",
        "//submodules/Components/ComponentDisplayAdapters",
        "//submodules/TelegramUI/Components/TabBarComponent",
        "//submodules/TelegramUI/Components/TabBarLayout",
        "//submodules/TelegramUI/Components/GlassControls",
        "//submodules/TelegramUI/Components/GlassBackgroundComponent",
    ],
    visibility = [
        "//visibility:public",
    ],
)
