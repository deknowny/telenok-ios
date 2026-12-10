
load("@bazel_skylib//rules:common_settings.bzl", "bool_flag")
load("@bazel_skylib//lib:selects.bzl", "selects")

# Telenok (OD-340): message widgets (messageMediaWidget) render live only with
# --//build-system:telenokMessageWidgets=true. Off by default: the C++ WidgetRuntime, quickjs-ng, twidget, gumbo,
# boost_regex and widget-sandbox are not linked, and a widget message shows a neutral "not supported" line
# (ChatMessageWidgetBubbleContentNode/Stub).
bool_flag(
    name = "telenokMessageWidgets",
    build_setting_default = False,
    visibility = ["//visibility:public"],
)

config_setting(
    name = "messageWidgetsEnabled",
    flag_values = {
        ":telenokMessageWidgets": "True",
    },
    visibility = ["//visibility:public"],
)

# Debug Settings' widget insertion and stress kit bundles: a DEBUG build with widgets.
selects.config_setting_group(
    name = "messageWidgetsDebug",
    match_all = [
        ":messageWidgetsEnabled",
        "//third-party/widget-sandbox:debug_build",
    ],
    visibility = ["//visibility:public"],
)

config_setting(
	name = "ios_sim_arm64",
	values = {"cpu": "ios_sim_arm64"},
)

config_setting(
    name = "linux_arm64",
    constraint_values = [
        "@platforms//os:linux",
        "@platforms//cpu:aarch64",
    ],
)

config_setting(
    name = "linux_x86_64",
    constraint_values = [
        "@platforms//os:linux",
        "@platforms//cpu:x86_64",
    ],
)

exports_files([
    "BUILD",
    "GenerateStrings/GenerateStrings.py",
    "GenerateStrings/EncodeBundledKeys.py",
])
