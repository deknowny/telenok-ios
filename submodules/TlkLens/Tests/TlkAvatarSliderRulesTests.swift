import XCTest
import CoreGraphics
import TlkLens

/// The avatar editor's Tools tab controls against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorSliderView.m, TGPhotoEditorGenericToolView.m,
/// TGPhotoEditorHUDView.m, TGPhotoEditorInterfaceAssets.m). Expected numbers are worked by hand from the stock's
/// formulas for a 375-pt row (slider 331 × 32, total length 317).
final class TlkAvatarSliderRulesTests: XCTestCase {
    typealias R = TlkAvatarSliderRules

    private func slider(min: CGFloat, max: CGFloat, value: CGFloat) -> R.Slider {
        var s = R.Slider()
        s.minimumValue = min
        s.maximumValue = max
        s.setStartValue(0)
        s.setValue(value)
        return s
    }

    func testConstants() {
        XCTAssertEqual(R.defaultLineSize, 3.0)
        XCTAssertEqual(R.margin, 15.0)
        XCTAssertEqual(R.internalMargin, 7.0)
        XCTAssertEqual(R.defaultDotSize, 10.5)
        XCTAssertEqual(R.knobImageSize, 21.0)
        XCTAssertEqual(R.knobEllipse, CGRect(x: 2, y: 2, width: 17, height: 17))
        XCTAssertEqual(R.knobShadowOffset, CGSize(width: 0, height: 0.5))
        XCTAssertEqual(R.knobShadowBlur, 1.5)
        XCTAssertEqual(R.knobShadowAlpha, 0.5)
        XCTAssertEqual(R.backColorRGB, 0x808080)
        XCTAssertEqual(R.backColorAlpha, 0.6)
        XCTAssertEqual(R.trackColorRGB, 0xcccccc)
        XCTAssertEqual(R.borderAlpha, 0.6)
        XCTAssertEqual(R.markSize, CGSize(width: 4, height: 12))
        XCTAssertEqual(R.edgeTapWidth, 16.0)
        XCTAssertEqual(R.edgeTapKnobOutset, 8.0)
        XCTAssertEqual(R.tapSnapDistance, 0.3)
        XCTAssertEqual(R.rowSliderLineSize, 2.0)
        XCTAssertEqual(R.rowSliderTrackCornerRadius, 1.0)
        XCTAssertEqual(R.rowTitleFontSize, 13.0)
        XCTAssertEqual(R.rowTitleColorRGB, 0x808080)
        XCTAssertEqual(R.rowActiveTitleColorRGB, 0xffffff)
        XCTAssertEqual(R.accentColorRGB, 0xffd300)
        XCTAssertEqual(R.hudCornerRadius, 6.0)
        XCTAssertEqual(R.hudCapInset, 5.0)
        XCTAssertEqual(R.hudBackgroundAlpha, 0.9)
        XCTAssertEqual(R.hudFontSize, 14.0)
    }

    func testAnimationConstants() {
        // TGPhotoEditorGenericToolView.m:221 (labels back, 0.15), TGPhotoEditorHUDView.m:121 (0.1, ease-out).
        XCTAssertEqual(R.rowLabelsShowDuration, 0.15)
        XCTAssertEqual(R.hudFadeDuration, 0.1)
    }

    func testStartHiddenAndClamp() {
        var s = R.Slider()
        XCTAssertFalse(s.startHidden)
        s.minimumValue = 0
        s.maximumValue = 100
        s.setStartValue(0)
        XCTAssertTrue(s.startHidden)
        var t = R.Slider()
        t.minimumValue = -100
        t.maximumValue = 100
        t.setStartValue(0)
        XCTAssertFalse(t.startHidden)
        t.setValue(150)
        XCTAssertEqual(t.value, 100)
        t.setValue(-150)
        XCTAssertEqual(t.value, -100)
        var b = R.Slider()
        b.maximumValue = 5
        b.lowerBoundValue = 2
        b.setValue(1)
        XCTAssertEqual(b.value, 2)
    }

    func testCenterPosition() {
        let total: CGFloat = 317
        let s = slider(min: -100, max: 100, value: 50)
        XCTAssertEqual(s.centerPosition(for: 50, totalLength: total, vertical: false), 243)
        XCTAssertEqual(s.centerPosition(for: 0, totalLength: total, vertical: false), 158.5)
        let n = slider(min: -100, max: 100, value: -50)
        XCTAssertEqual(n.centerPosition(for: -50, totalLength: total, vertical: false), 74)
        // The negative branch reads the current value, not the argument (stock).
        XCTAssertEqual(s.centerPosition(for: -50, totalLength: total, vertical: false), 148 * 1.5)
        let p = slider(min: 0, max: 100, value: 25)
        XCTAssertEqual(p.centerPosition(for: 25, totalLength: total, vertical: false), 79.25)
        XCTAssertEqual(p.centerPosition(for: 25, totalLength: total, vertical: true), 317 - 79.25)
    }

    func testValueForPosition() {
        let total: CGFloat = 317
        let s = slider(min: -100, max: 100, value: 0)
        XCTAssertEqual(s.value(forCenterPosition: 243, totalLength: total, vertical: false), 50)
        XCTAssertEqual(s.value(forCenterPosition: 74, totalLength: total, vertical: false), -50)
        XCTAssertEqual(s.value(forCenterPosition: 160, totalLength: total, vertical: false), 0)
        XCTAssertEqual(s.value(forCenterPosition: 400, totalLength: total, vertical: false), 100)
        let p = slider(min: 0, max: 100, value: 0)
        XCTAssertEqual(p.value(forCenterPosition: 158.5, totalLength: total, vertical: false), 50)
        XCTAssertEqual(p.value(forCenterPosition: 79.25, totalLength: total, vertical: true), 75)
    }

    func testDrawFrames() {
        let size = CGSize(width: 331, height: 32)
        let p = slider(min: 0, max: 100, value: 25)
        let f = p.drawFrames(size: size, lineSize: 2, tracking: false, dragCenter: 0)
        XCTAssertEqual(f.back, CGRect(x: 2, y: 15, width: 327, height: 2))
        XCTAssertEqual(f.track, CGRect(x: 2, y: 15, width: 84.25, height: 2))
        XCTAssertEqual(f.start, CGRect(x: 0, y: 10, width: 4, height: 12))
        XCTAssertEqual(f.end, CGRect(x: 327, y: 10, width: 4, height: 12))
        XCTAssertEqual(f.knob, CGRect(x: 75.75, y: 5.5, width: 21, height: 21))
        XCTAssertEqual(f.lowerBoundPosition, 7)
        let e = slider(min: -100, max: 100, value: 50)
        let g = e.drawFrames(size: size, lineSize: 2, tracking: false, dragCenter: 0)
        XCTAssertEqual(g.start, CGRect(x: 163.5, y: 10, width: 4, height: 12))
        XCTAssertEqual(g.track, CGRect(x: 165.5, y: 15, width: 84.5, height: 2))
        let n = slider(min: -100, max: 100, value: -50)
        let h = n.drawFrames(size: size, lineSize: 2, tracking: false, dragCenter: 0)
        XCTAssertEqual(h.track, CGRect(x: 81, y: 15, width: 84.5, height: 2))
    }

    func testKnobLayout() {
        let size = CGSize(width: 331, height: 32)
        let e = slider(min: -100, max: 100, value: 50)
        XCTAssertEqual(e.knobFrame(size: size, tracking: false, dragCenter: 0), CGRect(x: 239.5, y: 5.5, width: 21, height: 21))
        XCTAssertEqual(e.knobFrame(size: size, tracking: true, dragCenter: 1000), CGRect(x: 313.5, y: 5.5, width: 21, height: 21))
        XCTAssertEqual(e.knobFrame(size: size, tracking: true, dragCenter: -40), CGRect(x: -3.5, y: 5.5, width: 21, height: 21))
    }

    func testTaps() {
        var s = R.Slider()
        s.maximumValue = 2
        s.positionsCount = 3
        XCTAssertTrue(s.tapEnabled)
        XCTAssertFalse(s.doubleTapEnabled)
        XCTAssertEqual(s.tapSnapPosition(location: 140, totalLength: 300), 1)
        XCTAssertNil(s.tapSnapPosition(location: 75, totalLength: 300))
        XCTAssertEqual(s.tapSnapPosition(location: 10, totalLength: 300), 0)
        let row = R.Slider()
        XCTAssertFalse(row.tapEnabled)
        XCTAssertTrue(row.doubleTapEnabled)
        let p = slider(min: 0, max: 100, value: 50)
        let knob = CGRect(x: 155, y: 5.5, width: 21, height: 21)
        XCTAssertEqual(p.edgeTapValue(location: CGPoint(x: 5, y: 16), boundsWidth: 331, knobFrame: knob), 0)
        XCTAssertEqual(p.edgeTapValue(location: CGPoint(x: 320, y: 16), boundsWidth: 331, knobFrame: knob), 100)
        XCTAssertNil(p.edgeTapValue(location: CGPoint(x: 100, y: 16), boundsWidth: 331, knobFrame: knob))
        XCTAssertNil(p.edgeTapValue(location: CGPoint(x: 320, y: 16), boundsWidth: 331, knobFrame: CGRect(x: 310, y: 5.5, width: 21, height: 21)))
    }

    func testDrag() {
        let size = CGSize(width: 331, height: 32)
        let p = slider(min: 0, max: 100, value: 0)
        let d = p.trackedDrag(dragCenter: 158.5, size: size)
        XCTAssertEqual(d.dragCenter, 158.5)
        XCTAssertEqual(d.value, 50)
        var s = R.Slider()
        s.maximumValue = 2
        s.positionsCount = 3
        let q = s.trackedDrag(dragCenter: 100, size: size)
        XCTAssertEqual(q.dragCenter, 158.5)
        XCTAssertEqual(q.value, 1)
        XCTAssertTrue(R.panShouldBegin(velocity: CGPoint(x: 10, y: 3)))
        XCTAssertFalse(R.panShouldBegin(velocity: CGPoint(x: 3, y: 10)))
    }

    func testDragFeedback() {
        XCTAssertTrue(slider(min: -100, max: 100, value: 100).dragFeedback(previousValue: 99))
        XCTAssertFalse(slider(min: -100, max: 100, value: 50).dragFeedback(previousValue: 49))
        XCTAssertTrue(slider(min: -100, max: 100, value: 0).dragFeedback(previousValue: 1))
        XCTAssertTrue(slider(min: 0, max: 100, value: 0).dragFeedback(previousValue: 1))
        XCTAssertFalse(slider(min: 0, max: 100, value: 0).dragFeedback(previousValue: 0))
    }

    func testRow() {
        let l = R.rowLayout(size: CGSize(width: 375, height: 60))
        XCTAssertEqual(l.title, CGRect(x: 21, y: 4, width: 160, height: 20))
        XCTAssertEqual(l.slider, CGRect(x: 22, y: 19, width: 331, height: 32))
        XCTAssertEqual(l.value, CGRect(x: 254, y: 4, width: 100, height: 20))
        XCTAssertEqual(l.sliderHitOutsets.top, -22)
        XCTAssertEqual(l.sliderHitOutsets.left, -19)
        XCTAssertEqual(l.sliderHitOutsets.bottom, -9)
        XCTAssertEqual(l.sliderHitOutsets.right, -22)
        XCTAssertEqual(R.rowReportedValue(-0.5), -1)
        XCTAssertEqual(R.rowReportedValue(42.9), 42)
        XCTAssertTrue(R.rowTitleIsActive(hasStringValue: true))
        XCTAssertFalse(R.rowTitleIsActive(hasStringValue: false))
    }

    func testHUD() {
        let v = R.hudFrames(width: 375, labelSize: CGSize(width: 60.3, height: 16.7), valueHeight: 16.7, valueHidden: false)
        XCTAssertEqual(v.label, CGRect(x: 8, y: 6, width: 61, height: 17))
        XCTAssertEqual(v.value, CGRect(x: 72, y: 6, width: 50, height: 17))
        XCTAssertEqual(v.background, CGRect(x: 122.5, y: 15, width: 130, height: 30))
        let h = R.hudFrames(width: 375, labelSize: CGSize(width: 60.3, height: 16.7), valueHeight: 16.7, valueHidden: true)
        XCTAssertEqual(h.background, CGRect(x: 149, y: 15, width: 77, height: 30))
        XCTAssertTrue(R.hudValueHidden(wasHidden: false, setText: "Original"))
        XCTAssertFalse(R.hudValueHidden(wasHidden: false, setText: nil))
        XCTAssertFalse(R.hudValueHidden(wasHidden: false, setText: ""))
        XCTAssertTrue(R.hudValueHidden(wasHidden: true, setText: nil))
    }
}
