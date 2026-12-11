load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")
load("@rules_shell//shell:sh_test.bzl", "sh_test")

swift_library(
    name = "MTProtoRustEngineMapping",
    module_name = "Godaduta",
    srcs = glob(["Sources/MTProtoRustEngineMapping/**/*.swift"]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = ["//visibility:public"],
)

# The app's only network engine (OD-342): the Swift wrapper over mthell (`third-party/mthell-engine`,
# MTHellEngineFFI). The app passes its RustNetworkEngineFactory to every network; there is no other
# engine, no switch and no fallback. The app extensions pass it too (plan 1.1 step 1).
swift_library(
    name = "MTHellEngine",
    module_name = "MTHellEngine",
    srcs = glob(["Sources/MTProtoRustEngine/**/*.swift"]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":MTProtoRustEngineMapping",
        "//submodules/TlkNetContext:TlkNetContext",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TlkNetworkUsage:TlkNetworkUsage",
        "//submodules/TlkWireCrypto:TlkWireCrypto",
        "//submodules/WebProxyTransport:WebProxyTransport",
        "//third-party/mthell-engine:MTHellEngineFFI",
        "//submodules/TlkNearby:TlkNearby",
    ],
    visibility = ["//visibility:public"],
)

# Not an engine: the old name only, so that TelegramUI/BUILD's deps line still resolves while the queue
# holds branches editing that list. Remove together with that line at the next TelegramUI/BUILD change.
alias(
    name = "MTProtoRustEngine",
    actual = ":MTHellEngine",
    visibility = ["//visibility:public"],
)

# Host (macOS) test: the mapping module is pure Foundation.
swift_test(
    name = "MTProtoRustEngineMappingTests",
    srcs = glob(["Tests/MTProtoRustEngineMappingTests/**/*.swift"]),
    copts = [
        "-warnings-as-errors",
    ],
    # testEveryBridgeQueueIsRecognized reads the bridge's sources from the runfiles.
    data = glob(["Sources/MTProtoRustEngine/**/*.swift"]),
    deps = [":MTProtoRustEngineMapping"],
)

# Host test (OD-342): the transport choice is always mthell, with no switch and no fallback; every
# process passes the factory (plan 1.1 step 1), MtProtoKit's transport carries no network.
sh_test(
    name = "SingleEngineTests",
    srcs = ["Tests/SingleEngine/single_engine_test.sh"],
    args = [
        "$(rootpath //submodules/TelegramCore:Sources/Network/Network.swift)",
        "$(rootpath //submodules/TelegramCore:Sources/Network/NetworkEngine.swift)",
        "$(rootpath Sources/MTProtoRustEngine/RustNetworkEngine.swift)",
        # AppDelegate.swift is among them.
        "$(rootpaths //submodules/TelegramUI:link_routing_sources)",
    ],
    data = [
        "Sources/MTProtoRustEngine/RustNetworkEngine.swift",
        "//submodules/TelegramCore:Sources/Network/Network.swift",
        "//submodules/TelegramCore:Sources/Network/NetworkEngine.swift",
        "//submodules/TelegramUI:link_routing_sources",
    ],
)
