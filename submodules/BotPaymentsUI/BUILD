load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# OD-340: only a bot invoice's payment form, for paying in Stars. The card checkout (BotCheckoutController, Stripe,
# receipts of card payments) is gone.
swift_library(
    name = "BotPaymentsUI",
    module_name = "Fakegu",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Display:Display",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TelegramPresentationData:TelegramPresentationData",
        "//submodules/AccountContext:AccountContext",
    ],
    visibility = [
        "//visibility:public",
    ],
)
