import XCTest
import CoreGraphics
import TlkLens

/// The avatar editor's «Tools» tab against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// PGPhotoEditor.m, PGPhotoToolComposer.m, PGPhotoTool.m and the PG*Tool.m files): every value is the stock's
/// literal (owner hub 15568).
final class TlkAvatarToolsRulesTests: XCTestCase {
    typealias R = TlkAvatarToolsRules

    func testToolListOrder() {
        // +[PGPhotoEditor availableTools] (PGPhotoEditor.m:608-631).
        XCTAssertEqual(R.Tool.allCases.map { R.identifier($0) }, ["skin", "enhance", "exposure", "contrast", "saturation", "warmth", "fade", "tint", "highlights", "shadows", "vignette", "grain", "blur", "sharpen", "curves"])
        // TGPhotoToolsController loadView (:146-163): no faces → no skin tool.
        XCTAssertEqual(R.listedTools(hasFaces: false).first, .enhance)
        XCTAssertEqual(R.listedTools(hasFaces: true).first, .skin)
        XCTAssertEqual(R.listedTools(hasFaces: true).count, 15)
        XCTAssertEqual(R.simpleTools(hasFaces: false), [.enhance, .exposure, .contrast, .saturation, .warmth, .fade, .highlights, .shadows, .vignette, .grain, .sharpen])
        // The stock's avatar editor never detects faces: no skin row (TGPhotoEditorController.m:2586, never called).
        XCTAssertFalse(R.avatarEditorHasFaces)
        XCTAssertFalse(R.simpleTools(hasFaces: R.avatarEditorHasFaces).contains(.skin))
        XCTAssertEqual(R.listedTools(hasFaces: true, forVideo: true), [.enhance, .exposure, .contrast, .saturation, .warmth, .fade, .tint, .highlights, .shadows, .vignette, .curves])
    }

    func testTitles() {
        XCTAssertEqual(R.titleKey(.skin), "PhotoEditor.SkinTool")
        XCTAssertEqual(R.titleKey(.enhance), "PhotoEditor.EnhanceTool")
        XCTAssertEqual(R.titleKey(.exposure), "PhotoEditor.ExposureTool")
        XCTAssertEqual(R.titleKey(.contrast), "PhotoEditor.ContrastTool")
        XCTAssertEqual(R.titleKey(.saturation), "PhotoEditor.SaturationTool")
        XCTAssertEqual(R.titleKey(.warmth), "PhotoEditor.WarmthTool")
        XCTAssertEqual(R.titleKey(.fade), "PhotoEditor.FadeTool")
        XCTAssertEqual(R.titleKey(.tint), "PhotoEditor.TintTool")
        XCTAssertEqual(R.titleKey(.highlights), "PhotoEditor.HighlightsTool")
        XCTAssertEqual(R.titleKey(.shadows), "PhotoEditor.ShadowsTool")
        XCTAssertEqual(R.titleKey(.vignette), "PhotoEditor.VignetteTool")
        XCTAssertEqual(R.titleKey(.grain), "PhotoEditor.GrainTool")
        XCTAssertEqual(R.titleKey(.blur), "PhotoEditor.BlurTool")
        XCTAssertEqual(R.titleKey(.sharpen), "PhotoEditor.SharpenTool")
        XCTAssertEqual(R.titleKey(.curves), "PhotoEditor.CurvesTool")
    }

    func testRangesAndFlags() {
        let twoSided: [R.Tool] = [.exposure, .contrast, .saturation, .warmth, .highlights, .shadows]
        for tool in R.Tool.allCases {
            XCTAssertEqual(R.minimumValue(tool), twoSided.contains(tool) ? -100.0 : 0.0, "\(tool)")
            XCTAssertEqual(R.maximumValue(tool), 100.0, "\(tool)")
            XCTAssertEqual(R.defaultValue(tool), tool == .blur ? 50.0 : 0.0, "\(tool)")
        }
        XCTAssertEqual(R.Tool.allCases.filter { !R.isSimple($0) }, [.tint, .blur, .curves])
        XCTAssertEqual(R.Tool.allCases.filter { R.isRegional($0) }, [.vignette])
        XCTAssertEqual(R.Tool.allCases.filter { R.requiresFaces($0) }, [.skin])
        XCTAssertEqual(R.Tool.allCases.filter { !R.isAvailableForVideo($0) }, [.skin, .grain, .blur, .sharpen])
    }

    func testComposerOrder() {
        // _order and _type of each tool; PGPhotoToolComposer compose (:252-262), PGPhotoEditor.m:394-401.
        XCTAssertEqual(R.passChain(), [.skin, .enhance, .sharpen, .blur])
        XCTAssertEqual(R.shaderChain(), [.curves, .shadows, .highlights, .contrast, .fade, .saturation, .tint, .exposure, .warmth, .grain, .vignette])
        XCTAssertEqual(R.order(.vignette), 13)
        XCTAssertEqual(R.order(.grain), 12)
        XCTAssertEqual(R.order(.warmth), 11)
        XCTAssertEqual(R.order(.exposure), 10)
        XCTAssertEqual(R.order(.tint), 9)
        XCTAssertEqual(R.order(.saturation), 8)
        XCTAssertEqual(R.order(.fade), 7)
        XCTAssertEqual(R.order(.contrast), 6)
        XCTAssertEqual(R.order(.highlights), 5)
        XCTAssertEqual(R.order(.shadows), 4)
        XCTAssertEqual(R.order(.blur), 3)
        XCTAssertEqual(R.order(.sharpen), 2)
        XCTAssertEqual(R.order(.curves), 1)
        XCTAssertEqual(R.order(.enhance), 0)
        XCTAssertEqual(R.order(.skin), 0)
    }

    func testShaderConstants() {
        XCTAssertEqual(R.toolEpsilon, 0.005)
        XCTAssertEqual(R.saturationLuminanceWeighting, SIMD3<Float>(0.2126, 0.7152, 0.0722))
        XCTAssertEqual(R.highlightsLuminanceWeighting, SIMD3<Float>(0.3, 0.3, 0.3))
        XCTAssertEqual(R.grainPermTexUnit, 1.0 / 256.0)
        XCTAssertEqual(R.grainPermTexUnitHalf, 0.5 / 256.0)
        XCTAssertEqual(R.grainSize, 2.3)
    }

    func testParameters() {
        XCTAssertEqual(R.parameter(.exposure, value: 50), 0.5, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.warmth, value: -30), -0.3, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.fade, value: 100), 1.0, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.vignette, value: 20), 0.2, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.contrast, value: 100), 1.3, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.contrast, value: -100), 0.7, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.saturation, value: 100), 2.05, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.saturation, value: -100), 0.0, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.highlights, value: 100), 1.75, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.highlights, value: 0), 1.0, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.shadows, value: -100), 0.45, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.grain, value: 100), 0.04, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.enhance, value: 70), 0.7, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.skin, value: 40), 0.4, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.sharpen, value: 0), 0.125, accuracy: 1e-6)
        XCTAssertEqual(R.parameter(.sharpen, value: 100), 0.725, accuracy: 1e-6)
    }

    func testSkip() {
        XCTAssertTrue(R.shouldBeSkipped(.exposure, value: 0))
        XCTAssertFalse(R.shouldBeSkipped(.exposure, value: 1))
        XCTAssertTrue(R.shouldBeSkipped(.blur, value: 50))
        // PGTintTool (:160-164, :194-205).
        XCTAssertEqual(R.tintDefaultIntensity, 50.0)
        XCTAssertEqual(R.tintIntensity(isClear: true, intensity: 50), 0.0)
        XCTAssertEqual(R.tintIntensity(isClear: false, intensity: 50), 0.5, accuracy: 1e-6)
        XCTAssertTrue(R.tintSkipped(shadowsClear: true, shadowsIntensity: 50, highlightsClear: true, highlightsIntensity: 50))
        XCTAssertFalse(R.tintSkipped(shadowsClear: false, shadowsIntensity: 50, highlightsClear: true, highlightsIntensity: 50))
        XCTAssertTrue(R.tintSkipped(shadowsClear: false, shadowsIntensity: 0, highlightsClear: false, highlightsIntensity: 0))
        XCTAssertEqual(R.appliedMark, "◆")
    }

    func testStringValue() {
        // PGPhotoTool -stringValue: (:209-224).
        XCTAssertNil(R.stringValue(0, maximumValue: 100, includeZero: false))
        XCTAssertNil(R.stringValue(0.6, maximumValue: 100, includeZero: false))
        XCTAssertEqual(R.stringValue(0, maximumValue: 100, includeZero: true), "0.00")
        XCTAssertEqual(R.stringValue(35, maximumValue: 100, includeZero: false), "+0.35")
        XCTAssertEqual(R.stringValue(-100, maximumValue: 100, includeZero: false), "-1.00")
    }

    func testCurves() {
        // PGCurvesTool.m:8-9, :31-41, :65-117.
        XCTAssertEqual(R.curveGranularity, 100)
        XCTAssertEqual(R.curveDataStep, 2)
        XCTAssertEqual(R.curveDataCount, 200)
        XCTAssertTrue(R.CurveLevels.default.isDefault)
        XCTAssertEqual(R.CurveLevels.default, R.CurveLevels(blacks: 0, shadows: 25, midtones: 50, highlights: 75, whites: 100))
        let identity = R.interpolateCurve(.default)
        XCTAssertEqual(identity.dataPoints.count, 200)
        // The default curve: Catmull-Rom at t = 0.01, 0.03, … of each segment; the end anchors at ∓0.001 bend the
        // first and last segments (0.5 · (0.25t + 0.5t² − 0.25t³) at t = 0.01 = 0.001274875), the middle ones are
        // the line (segment 2 at t = 0.01: 0.2525).
        XCTAssertEqual(Double(identity.dataPoints[0]), 0.001274875, accuracy: 1e-6)
        XCTAssertEqual(Double(identity.dataPoints[1]), 0.003971625, accuracy: 1e-6)
        XCTAssertEqual(Double(identity.dataPoints[50]), 0.2525, accuracy: 1e-6)
        XCTAssertEqual(Double(identity.dataPoints[199]), 0.998725125, accuracy: 1e-6)
        XCTAssertEqual(identity.points.first, CGPoint(x: -0.001, y: 0))
        XCTAssertEqual(identity.points.last, CGPoint(x: 1.001, y: 1))
        var dark = R.CurveLevels.default
        dark.whites = 50
        XCTAssertFalse(dark.isDefault)
        XCTAssertEqual(Double(R.interpolateCurve(dark).dataPoints[199]), 0.5013, accuracy: 1e-3)
    }
}
