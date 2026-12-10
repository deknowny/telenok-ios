# Telenok: the marketing version (CFBundleShortVersionString) an App Store build may set instead of versions.json's
# "app" (Make.py --appVersion -> --define=appVersion=...). Exposed to the VersionInfoPlist genrule as the make
# variable $(TELENOK_APP_VERSION); empty means versions.json.
def _app_version_variable_impl(ctx):
    return [platform_common.TemplateVariableInfo({
        "TELENOK_APP_VERSION": ctx.var.get("appVersion", ""),
    })]

app_version_variable = rule(
    implementation = _app_version_variable_impl,
)
