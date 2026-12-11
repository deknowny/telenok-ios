import XCTest
import Foundation

/// The resource bundles and the Share extension sit in the app under names of Telenok's own (`Tlk…`), not under the
/// upstream ones. The Bazel targets keep their labels; `bundle_name` sets the name in the app, and each loader looks
/// the bundle up by that same name. The Share extension's bundle id, entitlements and profile stay as they were.
final class TelenokBundleNamesTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let environment = ProcessInfo.processInfo.environment
        let root = try XCTUnwrap(environment["TEST_SRCDIR"], "run under bazel test")
        let workspace = environment["TEST_WORKSPACE"] ?? "_main"
        let url = URL(fileURLWithPath: root).appendingPathComponent(workspace).appendingPathComponent(path)
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// One rule block of a BUILD file, from `kind(\n    name = "target",` to the closing `\n)\n`.
    private func block(_ kind: String, _ target: String, in build: String, file: String) throws -> Substring {
        let start = try XCTUnwrap(build.range(of: "\(kind)(\n    name = \"\(target)\",\n"), "\(file): \(kind) \(target)")
        let end = try XCTUnwrap(build.range(of: "\n)\n", range: start.upperBound ..< build.endIndex), "\(file): \(target)")
        return build[start.lowerBound ..< end.lowerBound]
    }

    private struct Resource {
        let package: String
        let target: String
        let upstreamName: String
        let name: String
        let loaders: [String]
    }

    private let resources: [Resource] = [
        Resource(package: "submodules/AuthorizationUI", target: "AuthorizationUIBundle", upstreamName: "AuthorizationUIBundle", name: "TlkAvatarTools", loaders: ["submodules/AuthorizationUI/Sources/TlkSignUpAvatarToolsRenderer.swift"]),
        Resource(package: "submodules/AnimationCompression", target: "AnimationCompressionBundle", upstreamName: "AnimationCompressionBundle", name: "TlkAnimPack", loaders: ["submodules/AnimationCompression/Sources/AnimationCompressor.swift"]),
        Resource(package: "submodules/Camera/CameraNeo", target: "CameraNeoBundle", upstreamName: "CameraNeoBundle", name: "TlkCamRound", loaders: ["submodules/Camera/CameraNeo/Sources/RoundVideoFrameProcessor.swift"]),
        Resource(package: "submodules/DrawingUI", target: "DrawingUIBundle", upstreamName: "DrawingUIBundle", name: "TlkDrawShaders", loaders: ["submodules/DrawingUI/Sources/DrawingMetalView.swift"]),
        Resource(package: "submodules/MetalEngine", target: "MetalEngineMetalSourcesBundle", upstreamName: "MetalEngineMetalSourcesBundle", name: "TlkMetalCore", loaders: ["submodules/MetalEngine/Sources/MetalEngine.swift"]),
        Resource(package: "submodules/TelegramUI/Components/Calls/CallScreen", target: "CallScreenMetalSourcesBundle", upstreamName: "CallScreenMetalSourcesBundle", name: "TlkCallShaders", loaders: ["submodules/TelegramUI/Components/Calls/CallScreen/Sources/CallScreen.swift"]),
        Resource(package: "submodules/TelegramUI/Components/Calls/VoiceChatActionButton", target: "VoiceChatActionButtonMetalSourcesBundle", upstreamName: "VoiceChatActionButtonMetalSourcesBundle", name: "TlkVoiceShaders", loaders: []),
        Resource(package: "submodules/TelegramUI/Components/CameraScreen", target: "CameraScreenBundle", upstreamName: "CameraScreenBundle", name: "TlkCamShaders", loaders: ["submodules/TelegramUI/Components/CameraScreen/Sources/CameraMetalLibrary.swift"]),
        Resource(package: "submodules/TelegramUI/Components/DustEffect", target: "DustEffectMetalSourcesBundle", upstreamName: "DustEffectMetalSourcesBundle", name: "TlkDustShaders", loaders: ["submodules/TelegramUI/Components/DustEffect/Sources/DustEffectLayer.swift"]),
        Resource(package: "submodules/TelegramUI/Components/LiquidGlassShapes", target: "LiquidGlassShapesMetalSourcesBundle", upstreamName: "LiquidGlassShapesMetalSourcesBundle", name: "TlkGlassShaders", loaders: ["submodules/TelegramUI/Components/LiquidGlassShapes/Sources/LiquidGlassShapesPipelines.swift"]),
        Resource(package: "submodules/TelegramUI/Components/MediaEditor", target: "MediaEditorBundle", upstreamName: "MediaEditorBundle", name: "TlkEditShaders", loaders: [
            "submodules/TelegramUI/Components/MediaEditor/Sources/MediaEditorFrameCompositor.swift",
            "submodules/TelegramUI/Components/MediaEditor/Sources/MediaEditorRenderer.swift",
            "submodules/TelegramUI/Components/MediaEditor/Tests/MediaEditorVignetteSuite.swift",
        ]),
        Resource(package: "submodules/TelegramUI/Components/Premium/PremiumDiamondComponent", target: "PremiumDiamondComponentBundle", upstreamName: "PremiumDiamondComponentBundle", name: "TlkGemShaders", loaders: ["submodules/TelegramUI/Components/Premium/PremiumDiamondComponent/Sources/InteractiveDiamond/DiamondRenderer.swift"]),
        Resource(package: "submodules/TelegramUI/Components/QrStudioScreen", target: "QrStudioMetalSourcesBundle", upstreamName: "QrStudioMetalSourcesBundle", name: "TlkQrShaders", loaders: ["submodules/TelegramUI/Components/QrStudioScreen/Sources/QrStudioMetal.swift"]),
        Resource(package: "submodules/TelegramUI/Components/RichTextEditor", target: "RichTextEditorUIKitResources", upstreamName: "RichTextEditorUIKitResources", name: "TlkRichText", loaders: []),
        Resource(package: "submodules/TelegramUI/Components/Stories/StoryPeerListComponent", target: "StoryPeerListBundle", upstreamName: "StoryPeerListBundle", name: "TlkStoryShaders", loaders: ["submodules/TelegramUI/Components/Stories/StoryPeerListComponent/Sources/StoryComposeLayer.swift"]),
        Resource(package: "submodules/WallpaperBackgroundNode", target: "WallpaperBackgroundNodeBundle", upstreamName: "WallpaperBackgroundNodeBundle", name: "TlkWallShaders", loaders: []),
        Resource(package: "submodules/TlkSyntax", target: "TlkSyntaxBundle", upstreamName: "LibprismaBundle", name: "TlkSyntax", loaders: ["submodules/TlkSyntax/Sources/Syntaxer.swift"]),
    ]

    func testResourceBundlesHaveTelenokNames() throws {
        var names = Set<String>()
        for resource in self.resources {
            let path = resource.package + "/BUILD"
            let build = try self.source(path)
            let rule = try self.block("apple_resource_bundle", resource.target, in: build, file: path)
            XCTAssertTrue(rule.contains("bundle_name = \"\(resource.name)\","), "\(path): \(resource.target) is \(resource.name).bundle in the app")
            XCTAssertTrue(resource.name.hasPrefix("Tlk"), resource.name)
            XCTAssertNotEqual(resource.name, resource.upstreamName)
            XCTAssertTrue(names.insert(resource.name).inserted, "\(resource.name) is used twice")
            for loader in resource.loaders {
                let text = try self.source(loader)
                XCTAssertFalse(text.contains(resource.upstreamName), "\(loader) still names \(resource.upstreamName)")
                XCTAssertTrue(
                    text.contains("\"\(resource.name)\"") || text.contains("@\"\(resource.name).bundle\""),
                    "\(loader) looks the bundle up as \(resource.name)"
                )
            }
        }
    }

    func testShareExtensionHasTelenokNameAndKeepsItsSigning() throws {
        let build = try self.source("Telegram/BUILD")
        let rule = try self.block("ios_extension", "ShareExtension", in: build, file: "Telegram/BUILD")
        XCTAssertTrue(rule.contains("bundle_name = \"TlkShare\","), "PlugIns/TlkShare.appex in the app")
        // Signing, the App Group and the keychain group go by the bundle id: an update must keep them.
        XCTAssertTrue(rule.contains("bundle_id = \"{telegram_bundle_id}.Share\""))
        XCTAssertTrue(rule.contains("entitlements = \":ShareExtensionEntitlements.entitlements\""))
        XCTAssertTrue(rule.contains("@build_configuration//provisioning:Share.mobileprovision"))
        XCTAssertTrue(build.contains("<string>{telegram_bundle_id}.Share</string>"))
        // The principal class is the ObjC name of Telegram/Share/ShareRootController.swift,
        // `@objc(Sebosav)` since uniq C (OD-349); the stock name must not come back.
        XCTAssertTrue(build.contains("<string>Sebosav</string>"))
        XCTAssertFalse(build.contains("<string>ShareRootController</string>"))
    }
}
