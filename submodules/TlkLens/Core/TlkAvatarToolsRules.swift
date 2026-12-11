import Foundation
import CoreGraphics

/// The avatar editor's «Tools» tab as the stock defined it: PGPhotoEditor's tool list and PGPhotoToolComposer's
/// order, each PGPhotoTool's range, default, title and the value → shader parameter mapping, the slider's value
/// string and the curves' interpolation (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/PG*.m).
/// Audit item 3 (parity-objc-ui-20261202): `defaultTabsForAvatarIntent:false` = Crop | Tools
/// (TGPhotoEditorController.m:2638-2645); LegacyComponents is gone, the tools come back in our code with these
/// literal constants, the shader in TlkAvatarTools.metal (owner hub 15568: a host test per value).
public enum TlkAvatarToolsRules {
    /// `PGPhotoToolType` (PGPhotoTool.h:6-10): a pass of its own before the composer, or a fragment of the composed
    /// shader.
    public enum Lebuvome: Equatable, Sendable {
        case pass
        case shader
    }

    /// `+[PGPhotoEditor availableTools]` (PGPhotoEditor.m:608-631), in that order — the list's order too
    /// (TGPhotoToolsController.m:146-163 walks `photoEditor.tools` built from it, :135-147).
    public enum Tool: String, CaseIterable, Sendable {
        case skin
        case enhance
        case exposure
        case contrast
        case saturation
        case warmth
        case fade
        case tint
        case highlights
        case shadows
        case vignette
        case grain
        case blur
        case sharpen
        case curves
    }

    /// `-[PGPhotoTool identifier]`: the `_identifier` each init sets (the adjustments' dictionary key).
    public static func identifier(_ tool: Tool) -> String {
        return tool.rawValue
    }

    /// `-title`: `TGLocalized(@"PhotoEditor.…Tool")` (same keys in our strings).
    public static func titleKey(_ tool: Tool) -> String {
        switch tool {
        case .skin: return tlkLit("b7j3a7oys7batw4v2seo4zd2q3vwqokv")
        case .enhance: return tlkLit("fziv2naqou2w2nkjjrs2dy7gnp4mj2n7ql6wy")
        case .exposure: return tlkLit("exjpdx7l3wj5jxyro7fgzjnhwet2acgpbmq7yuq")
        case .contrast: return tlkLit("exjpdx7l3wj5jxyro7fgvmvzvitlico6bmq7yuq")
        case .saturation: return tlkLit("3ykgcrtivtcfftyt7taeesmmvmfyvfxnlxomlcf23e")
        case .warmth: return tlkLit("lnohoct6gwnyysq7vbe7ejnycjd6psrbwyzq")
        case .fade: return tlkLit("b7j3a7oys7batw4v2sepw3txrxvwqokv")
        case .tint: return tlkLit("b7j3a7oys7batw4v2seoszt5ttvwqokv")
        case .highlights: return tlkLit("3ykgcrtivtcfftyt7tafsqm7wykyfbpmi3a4lcf23e")
        case .shadows: return tlkLit("fziv2naqou2w2nkjjrs3pzppn345b757ql6wy")
        case .vignette: return tlkLit("exjpdx7l3wj5jxyro7fh7nfqway2cdwpbmq7yuq")
        case .grain: return tlkLit("is3eka3pu6tpsskq2ev42f3rkazvnyi7ke")
        case .blur: return tlkLit("b7j3a7oys7batw4v2sep6y3gtlvwqokv")
        case .sharpen: return tlkLit("fziv2naqou2w2nkjjrs3pzpppdtmfyv7ql6wy")
        case .curves: return tlkLit("lnohoct6gwnyysq7vbe6mmnybflpzsrbwyzq")
        }
    }

    /// `_type` in each init: skin, enhance, sharpen and blur are passes; the rest are composed into one shader.
    public static func kind(_ tool: Tool) -> Lebuvome {
        switch tool {
        case .skin, .enhance, .sharpen, .blur:
            return .pass
        default:
            return .shader
        }
    }

    /// `_order` in each init (PGSkinTool 0, PGEnhanceTool 0, PGCurvesTool 1, PGSharpenTool 2, PGBlurTool 3,
    /// PGShadowsTool 4, PGHighlightsTool 5, PGContrastTool 6, PGFadeTool 7, PGSaturationTool 8, PGTintTool 9,
    /// PGExposureTool 10, PGWarmthTool 11, PGGrainTool 12, PGVignetteTool 13).
    public static func order(_ tool: Tool) -> Int {
        switch tool {
        case .skin: return 0
        case .enhance: return 0
        case .curves: return 1
        case .sharpen: return 2
        case .blur: return 3
        case .shadows: return 4
        case .highlights: return 5
        case .contrast: return 6
        case .fade: return 7
        case .saturation: return 8
        case .tint: return 9
        case .exposure: return 10
        case .warmth: return 11
        case .grain: return 12
        case .vignette: return 13
        }
    }

    /// `_minimumValue`: −100 for the two-sided sliders, 0 for the rest.
    public static func minimumValue(_ tool: Tool) -> CGFloat {
        switch tool {
        case .exposure, .contrast, .saturation, .warmth, .highlights, .shadows:
            return -100.0
        default:
            return 0.0
        }
    }

    /// `_maximumValue`: 100 for every tool.
    public static func maximumValue(_ tool: Tool) -> CGFloat {
        return 100.0
    }

    /// `_defaultValue`: 0, except PGBlurTool's 50 (its intensity; the blur itself starts as «none»).
    public static func defaultValue(_ tool: Tool) -> CGFloat {
        return tool == .blur ? 50.0 : 0.0
    }

    /// `-isSimple` (PGPhotoTool.m:36-39 true; PGTintTool, PGBlurTool, PGCurvesTool false): the simple ones are the
    /// slider rows, the others open their own control.
    public static func isSimple(_ tool: Tool) -> Bool {
        switch tool {
        case .tint, .blur, .curves:
            return false
        default:
            return true
        }
    }

    /// `-isRegional`: only PGVignetteTool (skipped for the wallpaper intent only, never for the avatar).
    public static func isRegional(_ tool: Tool) -> Bool {
        return tool == .vignette
    }

    /// `-requiresFaces`: only PGSkinTool; the list leaves it out when the editor found no faces
    /// (TGPhotoToolsController.m:150-152).
    public static func requiresFaces(_ tool: Tool) -> Bool {
        return tool == .skin
    }

    /// `-isAvialableForVideo`: skin, grain, sharpen and blur are photo only (the avatar at sign-up is a photo).
    public static func isAvailableForVideo(_ tool: Tool) -> Bool {
        switch tool {
        case .skin, .grain, .sharpen, .blur:
            return false
        default:
            return true
        }
    }

    /// TGPhotoToolsController `loadView` (:146-163): the editor's tools in list order, without the face tool when
    /// there are no faces (no tool is hidden; regional ones are kept outside the wallpaper intent); the photo editor
    /// keeps video-only filtering (PGPhotoEditor.m:135-147).
    public static func listedTools(hasFaces: Bool, forVideo: Bool = false) -> [Tool] {
        return Tool.allCases.filter { tool in
            if forVideo && !isAvailableForVideo(tool) {
                return false
            }
            if requiresFaces(tool) && !hasFaces {
                return false
            }
            return true
        }
    }

    /// TGPhotoEditorController's `faces` for the avatar editor: never set — `detectFaces` (:2586-2636) is never called
    /// and nothing assigns the `faces` property (telenok-main 4586e98de3, git grep), so TGPhotoToolsController
    /// (:140-152) never lists the skin row there. The editor passes this as `hasFaces`.
    public static let avatarEditorHasFaces = false

    /// The slider rows: the listed tools that are simple (`_simpleTools`).
    public static func simpleTools(hasFaces: Bool) -> [Tool] {
        return listedTools(hasFaces: hasFaces).filter { isSimple($0) }
    }

    /// PGPhotoToolComposer `compose` (:252-262) sorts by `order`; NSMutableArray's sort keeps equal orders in
    /// insertion order (skin before enhance). Passes go first (`advancedTools`, PGPhotoEditor.m:394-401), then the
    /// composed shader.
    public static func sortedByOrder(_ tools: [Tool]) -> [Tool] {
        return tools.enumerated().sorted { lhs, rhs in
            let l = order(lhs.element)
            let r = order(rhs.element)
            return l != r ? l < r : lhs.offset < rhs.offset
        }.map { $0.element }
    }

    /// The pass chain before the composer, in order.
    public static func passChain(forVideo: Bool = false) -> [Tool] {
        return sortedByOrder(Tool.allCases.filter { kind($0) == .pass && (!forVideo || isAvailableForVideo($0)) })
    }

    /// The composed shader's fragments, in order (PGShadowsTool has no fragment of its own: its `shadows` parameter
    /// is read by PGHighlightsTool's).
    public static func shaderChain(forVideo: Bool = false) -> [Tool] {
        return sortedByOrder(Tool.allCases.filter { kind($0) == .shader && (!forVideo || isAvailableForVideo($0)) })
    }

    // MARK: - The composed shader (PGPhotoToolComposer.m)

    /// `const lowp float toolEpsilon = 0.005;` (:319).
    public static let toolEpsilon: Float = 0.005

    /// `-shouldBeSkipped` for the numeric tools: `ABS(value - default) < FLT_EPSILON` on floats.
    public static func shouldBeSkipped(_ tool: Tool, value: CGFloat) -> Bool {
        return abs(Float(value) - Float(defaultValue(tool))) < Float.ulpOfOne
    }

    /// Each tool's `-updateParameters` / `-updatePassParameters`: the slider value → the shader/pass parameter.
    /// Tint, blur and curves have structured values (below).
    public static func parameter(_ tool: Tool, value: CGFloat) -> Float {
        let v = Float(value)
        switch tool {
        case .exposure, .warmth, .fade, .vignette:
            // PGExposureTool.m:56, PGWarmthTool.m:56, PGFadeTool.m:56, PGVignetteTool.m:61: value / 100
            return v / 100.0
        case .contrast:
            // PGContrastTool.m:56: (value / 100) * 0.3 + 1
            return (v / 100.0) * 0.3 + 1.0
        case .saturation:
            // PGSaturationTool.m:57-61: value / 100, ×1.05 when positive, + 1
            var p = v / 100.0
            if p > 0 {
                p *= 1.05
            }
            return p + 1.0
        case .highlights:
            // PGHighlightsTool.m:57: (value * 0.75 + 100) / 100
            return (v * 0.75 + 100.0) / 100.0
        case .shadows:
            // PGShadowsTool.m:56: (value * 0.55 + 100) / 100
            return (v * 0.55 + 100.0) / 100.0
        case .grain:
            // PGGrainTool.m:59: value / 100 * 0.04
            return v / 100.0 * 0.04
        case .enhance, .skin:
            // PGEnhanceTool.m:49, PGSkinTool.m:49: the pass's intensity, value / 100
            return v / 100.0
        case .sharpen:
            // PGSharpenTool.m:49: the pass's sharpness, 0.125 + value / 100 * 0.6
            return 0.125 + v / 100.0 * 0.6
        case .tint, .blur, .curves:
            return 0.0
        }
    }

    /// PGSaturationTool's `satLuminanceWeighting` const (:46).
    public static let saturationLuminanceWeighting: SIMD3<Float> = SIMD3(0.2126, 0.7152, 0.0722)
    /// PGHighlightsTool's `hsLuminanceWeighting` const (:46).
    public static let highlightsLuminanceWeighting: SIMD3<Float> = SIMD3(0.3, 0.3, 0.3)
    /// PGGrainTool's consts (:47-49): `permTexUnit` 1/256, `permTexUnitHalf` 0.5/256, `grainsize` 2.3.
    public static let grainPermTexUnit: Float = 1.0 / 256.0
    public static let grainPermTexUnitHalf: Float = 0.5 / 256.0
    public static let grainSize: Float = 2.3

    // MARK: - Tint (PGTintTool.m)

    /// `+[PGTintToolValue defaultValue]` (:56-63): both colours clear, both intensities 50.
    public static let tintDefaultIntensity: CGFloat = 50.0

    /// `-updateParameters` (:194-205): a clear colour turns its intensity off; otherwise intensity / 100. The shader
    /// doubles it (`… * 2.0`, :260-266).
    public static func tintIntensity(isClear: Bool, intensity: CGFloat) -> Float {
        return isClear ? 0.0 : Float(intensity) / 100.0
    }

    /// `-shouldBeSkipped` (:160-164): both intensities below FLT_EPSILON, or both colours clear.
    public static func tintSkipped(shadowsClear: Bool, shadowsIntensity: CGFloat, highlightsClear: Bool, highlightsIntensity: CGFloat) -> Bool {
        return (Float(highlightsIntensity) < Float.ulpOfOne && Float(shadowsIntensity) < Float.ulpOfOne) || (highlightsClear && shadowsClear)
    }

    /// `-stringValue` of tint and curves (PGTintTool.m:209-215, PGCurvesTool.m:407-415): a diamond when applied.
    public static let appliedMark: String = "\u{25C6}"

    // MARK: - The slider's value string (PGPhotoTool.m:209-224)

    /// `-stringValue:`: nil (or «0.00» with `includeZero`) when `floorf(|value|) == 0`, else the value over |max| as
    /// «+%0.2f» / «%0.2f».
    public static func stringValue(_ value: CGFloat, maximumValue: CGFloat, includeZero: Bool) -> String? {
        let v = Float(value)
        let fract = v / abs(Float(maximumValue))
        if floorf(abs(v)) == 0 {
            return includeZero ? "0.00" : nil
        } else if fract > 0 {
            return String(format: "+%0.2f", fract)
        } else if fract < 0 {
            return String(format: "%0.2f", fract)
        }
        return nil
    }

    // MARK: - Curves (PGCurvesTool.m)

    /// `PGCurveGranularity` (:8) and `PGCurveDataStep` (:9): 200 data points in the shader's arrays.
    public static let curveGranularity: Int = 100
    public static let curveDataStep: Int = 2
    public static var curveDataCount: Int {
        return curveGranularity * curveDataStep
    }

    /// `+[PGCurvesValue defaultValue]` (:31-41): blacks 0, shadows 25, midtones 50, highlights 75, whites 100.
    public struct CurveLevels: Equatable, Sendable {
        public var blacks: CGFloat
        public var shadows: CGFloat
        public var midtones: CGFloat
        public var highlights: CGFloat
        public var whites: CGFloat

        public init(blacks: CGFloat, shadows: CGFloat, midtones: CGFloat, highlights: CGFloat, whites: CGFloat) {
            self.blacks = blacks
            self.shadows = shadows
            self.midtones = midtones
            self.highlights = highlights
            self.whites = whites
        }

        public static let `default` = CurveLevels(blacks: 0.0, shadows: 25.0, midtones: 50.0, highlights: 75.0, whites: 100.0)

        /// `-isDefault` (:51-63): every level within FLT_EPSILON (on doubles) of the default.
        public var isDefault: Bool {
            let eps = CGFloat(Float.ulpOfOne)
            return abs(self.blacks - 0.0) < eps && abs(self.shadows - 25.0) < eps && abs(self.midtones - 50.0) < eps && abs(self.highlights - 75.0) < eps && abs(self.whites - 100.0) < eps
        }
    }

    /// `-interpolateCurve` (:65-117): Catmull-Rom through (−0.001, b), (0, b), (0.25, s), (0.5, m), (0.75, h),
    /// (1, w), (1.001, w) with levels / 100; y clamped to [0, 1]. Returns the shader's data points (every second
    /// step, 50 per segment) and the drawn curve's points.
    public static func interpolateCurve(_ levels: CurveLevels) -> (dataPoints: [Float], points: [CGPoint]) {
        let anchors: [CGPoint] = [
            CGPoint(x: -0.001, y: levels.blacks / 100.0),
            CGPoint(x: 0.0, y: levels.blacks / 100.0),
            CGPoint(x: 0.25, y: levels.shadows / 100.0),
            CGPoint(x: 0.5, y: levels.midtones / 100.0),
            CGPoint(x: 0.75, y: levels.highlights / 100.0),
            CGPoint(x: 1.0, y: levels.whites / 100.0),
            CGPoint(x: 1.001, y: levels.whites / 100.0)
        ]
        var dataPoints: [Float] = []
        var points: [CGPoint] = [anchors[0]]
        var index = 1
        while index < anchors.count - 2 {
            let p0 = anchors[index - 1]
            let p1 = anchors[index]
            let p2 = anchors[index + 1]
            let p3 = anchors[index + 2]
            for i in 1 ..< curveGranularity {
                let t = CGFloat(i) * (1.0 / CGFloat(curveGranularity))
                let tt = t * t
                let ttt = tt * t
                let x = 0.5 * (2 * p1.x + (p2.x - p0.x) * t + (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * tt + (3 * p1.x - p0.x - 3 * p2.x + p3.x) * ttt)
                var y = 0.5 * (2 * p1.y + (p2.y - p0.y) * t + (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * tt + (3 * p1.y - p0.y - 3 * p2.y + p3.y) * ttt)
                y = max(0, min(1, y))
                if x > p0.x {
                    points.append(CGPoint(x: x, y: y))
                }
                if (i - 1) % curveDataStep == 0 {
                    dataPoints.append(Float(y))
                }
            }
            points.append(p2)
            index += 1
        }
        points.append(anchors[anchors.count - 1])
        return (dataPoints, points)
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
