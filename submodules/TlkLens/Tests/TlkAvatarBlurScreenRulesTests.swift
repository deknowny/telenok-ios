import XCTest
import CoreGraphics
import TlkLens

/// The avatar editor's Blur sub-tab against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorBlurToolView.m, TGPhotoEditorBlurTypeButton.m,
/// TGPhotoEditorBlurAreaView.m, TGPhotoEditorRadialBlurView.m, TGPhotoEditorLinearBlurView.m,
/// TGPhotoEditorPreviewView.m:131-148, TGPhotoEditorInterfaceAssets.m:31-38, :365-378, TGPhotoEditorUtils.m:115-123).
final class TlkAvatarBlurScreenRulesTests: XCTestCase {
    typealias R = TlkAvatarBlurScreenRules

    func testPanel() {
        XCTAssertEqual(R.titleKey, "PhotoEditor.TiltShift")
        XCTAssertEqual(R.titleSize, CGSize(width: 160.0, height: 20.0))
        XCTAssertEqual(R.buttonTypes, [.none, .radial, .linear])
        XCTAssertEqual(R.iconName(.none), "Media Editor/th6moc2ip2ia")
        XCTAssertEqual(R.iconName(.radial), "Media Editor/ycfyyc2k46vf5euq")
        XCTAssertEqual(R.iconName(.linear), "Media Editor/ycfyyc2u56qffeuo")
        XCTAssertEqual(R.titleFontSize, 13.0)
        XCTAssertEqual(R.titleColorRGB, 0x808080)
        XCTAssertEqual(R.accentColorRGB, 0xffd300)
        XCTAssertFalse(R.intensitySliderEverShown)

        // layoutSubviews, wide branch: 375 × 115.
        let layout = R.panelLayout(size: CGSize(width: 375.0, height: 115.0))
        XCTAssertEqual(layout?.title, CGRect(x: 107.5, y: 10.0, width: 160.0, height: 20.0))
        XCTAssertEqual(layout?.buttons, [
            CGRect(x: 43.0, y: 15.5, width: 100.0, height: 100.0),
            CGRect(x: 137.5, y: 15.5, width: 100.0, height: 100.0),
            CGRect(x: 232.0, y: 15.5, width: 100.0, height: 100.0)
        ])
        XCTAssertNil(R.panelLayout(size: CGSize(width: 0.0, height: 115.0)))

        // setSelectedBlurType: the same type → nothing.
        XCTAssertNil(R.select(current: .radial, pressed: .radial))
        XCTAssertEqual(R.select(current: .none, pressed: .linear), .linear)
    }

    func testTypeButton() {
        let size = CGSize(width: 100.0, height: 100.0)
        XCTAssertEqual(R.buttonImageFrame(size: size), CGRect(x: 25.0, y: 16.0, width: 50.0, height: 50.0))
        XCTAssertEqual(R.buttonTitleFrame(size: size), CGRect(x: 0.0, y: 65.0, width: 100.0, height: 16.0))
        XCTAssertEqual(R.buttonAlpha(highlighted: true, enabled: true), CGFloat(Float(0.4)))
        XCTAssertEqual(R.buttonAlpha(highlighted: false, enabled: true), 1.0)
        XCTAssertEqual(R.buttonAlpha(highlighted: true, enabled: false), CGFloat(Float(0.4) * Float(0.5)))
        XCTAssertFalse(R.buttonAlphaChanges(from: 1.0, to: 1.0))
        XCTAssertTrue(R.buttonAlphaChanges(from: 1.0, to: CGFloat(Float(0.4))))
        XCTAssertEqual(R.buttonHighlightDuration, 0.2)
    }

    func testAnimations() {
        // Each animation's stock literal: the area's type fade 0.2f, the focus view's selection 0.16f to 0.6f
        // (UIViewAnimationOptionBeginFromCurrentState), the press 0.1f, the photo's type-change fade 0.15f.
        XCTAssertEqual(R.areaTypeFadeDuration, Double(Float(0.2)))
        XCTAssertEqual(R.selectionDuration, Double(Float(0.16)))
        XCTAssertEqual(R.selectedAlpha, CGFloat(Float(0.6)))
        XCTAssertEqual(R.pressMinimumDuration, Double(Float(0.1)))
        XCTAssertEqual(R.typeChangeFadeDuration, Double(Float(0.15)))
        XCTAssertTrue(R.areaAlphas(type: .radial) == (1.0, 0.0))
        XCTAssertTrue(R.areaAlphas(type: .linear) == (0.0, 1.0))
    }

    func testGeometry() {
        XCTAssertEqual(R.insetProximity, 20.0)
        XCTAssertEqual(R.minimumFalloff, CGFloat(Float(0.1)))
        XCTAssertEqual(R.minimumDifference, CGFloat(Float(0.02)))
        XCTAssertEqual(R.centerInset, 30.0)
        XCTAssertEqual(R.radiusInset, 30.0)

        // A 300×200 photo in a 375×500 view: the point is in the width on both axes from the square around the centre.
        let view = CGSize(width: 375.0, height: 500.0)
        let area = CGSize(width: 300.0, height: 200.0)
        let center = R.actualCenterPoint(viewSize: view, areaSize: area, centerPoint: CGPoint(x: 0.5, y: 0.5))
        XCTAssertEqual(center, CGPoint(x: 187.5, y: 250.0))
        XCTAssertEqual(R.shorterSide(area), 200.0)
        XCTAssertTrue(R.radii(areaSize: area, falloff: 0.12, size: 0.24) == (24.0, 48.0))

        // The centre dragged beyond the photo is clamped to its edge.
        let moved = R.movedCenter(start: center, translation: CGPoint(x: 500.0, y: -10.0), viewSize: view, areaSize: area)
        XCTAssertEqual(moved.x, 1.0, accuracy: 1e-12)
        XCTAssertEqual(moved.y, (240.0 - 150.0 + 50.0) / 300.0, accuracy: 1e-12)
    }

    func testControls() {
        // Inner 24, outer 48 — closer than 20? no (24): insets 30 towards each other.
        XCTAssertEqual(R.panControl(shape: .radial, radialDistance: 10.0, distance: 10.0, inner: 24.0, outer: 48.0), .center)
        XCTAssertEqual(R.panControl(shape: .radial, radialDistance: 40.0, distance: 40.0, inner: 24.0, outer: 48.0), .innerRadius)
        XCTAssertEqual(R.panControl(shape: .radial, radialDistance: 60.0, distance: 60.0, inner: 24.0, outer: 48.0), .outerRadius)
        XCTAssertEqual(R.panControl(shape: .radial, radialDistance: 100.0, distance: 100.0, inner: 24.0, outer: 48.0), .none)
        XCTAssertEqual(R.panControl(shape: .linear, radialDistance: 100.0, distance: 100.0, inner: 24.0, outer: 48.0), .rotation)
        // Close radii (Δ < 20): the inner keeps nothing outside it, the outer nothing inside.
        XCTAssertEqual(R.panControl(shape: .radial, radialDistance: 112.0, distance: 112.0, inner: 100.0, outer: 110.0), .outerRadius)
        XCTAssertEqual(R.panControl(shape: .radial, radialDistance: 105.0, distance: 105.0, inner: 100.0, outer: 110.0), .none)
        XCTAssertEqual(R.panControl(shape: .radial, radialDistance: 95.0, distance: 95.0, inner: 100.0, outer: 110.0), .innerRadius)

        // shouldBegin: the centre only for the pan; the linear one anywhere outside.
        XCTAssertTrue(R.shouldBegin(shape: .radial, isPan: true, radialDistance: 10.0, distance: 10.0, inner: 100.0, outer: 200.0))
        XCTAssertFalse(R.shouldBegin(shape: .radial, isPan: false, radialDistance: 10.0, distance: 10.0, inner: 100.0, outer: 200.0))
        XCTAssertFalse(R.shouldBegin(shape: .radial, isPan: true, radialDistance: 300.0, distance: 300.0, inner: 100.0, outer: 200.0))
        XCTAssertTrue(R.shouldBegin(shape: .linear, isPan: false, radialDistance: 300.0, distance: 300.0, inner: 100.0, outer: 200.0))

        // The linear distance is across the turned line.
        let d = R.distances(shape: .linear, location: CGPoint(x: 10.0, y: 30.0), center: CGPoint(x: 10.0, y: 10.0), angle: 0.0)
        XCTAssertEqual(d.radial, 20.0, accuracy: 1e-12)
        XCTAssertEqual(d.radius, 20.0, accuracy: 1e-12)
        let turned = R.distances(shape: .linear, location: CGPoint(x: 10.0, y: 30.0), center: CGPoint(x: 10.0, y: 10.0), angle: CGFloat.pi / 2.0)
        XCTAssertEqual(turned.radius, 0.0, accuracy: 1e-9)
    }

    func testDrags() {
        XCTAssertEqual(R.draggedFalloff(startRadius: 24.0, delta: -100.0, shorterSide: 200.0, size: 0.24), CGFloat(Float(0.1)))
        XCTAssertEqual(R.draggedFalloff(startRadius: 24.0, delta: 100.0, shorterSide: 200.0, size: 0.24), 0.24 - CGFloat(Float(0.02)))
        XCTAssertEqual(R.draggedSize(startRadius: 48.0, delta: -100.0, shorterSide: 200.0, falloff: 0.12), 0.12 + CGFloat(Float(0.02)))
        XCTAssertEqual(R.draggedSize(startRadius: 48.0, delta: 12.0, shorterSide: 200.0, falloff: 0.12), 0.3)

        let pinched = R.pinched(falloff: 0.12, size: 0.24, scale: 0.5)
        XCTAssertEqual(pinched.falloff, CGFloat(Float(0.1)))
        XCTAssertEqual(pinched.size, CGFloat(Float(0.1)) + CGFloat(Float(0.02)))

        // Rotation: top-left of the centre, a step up (vertical, y < 0) turns clockwise by 10/π/1.15f degrees.
        let angle = R.rotated(angle: 0.0, location: CGPoint(x: 0.0, y: 0.0), center: CGPoint(x: 50.0, y: 50.0), translation: CGPoint(x: 0.0, y: -10.0))
        XCTAssertEqual(angle, (10.0 / CGFloat.pi / CGFloat(Float(1.15))) * CGFloat.pi / 180.0, accuracy: 1e-15)
        // Bottom-right, a step right (horizontal, x > 0) → counter-clockwise.
        let back = R.rotated(angle: 0.0, location: CGPoint(x: 90.0, y: 90.0), center: CGPoint(x: 50.0, y: 50.0), translation: CGPoint(x: 10.0, y: 0.0))
        XCTAssertEqual(back, -angle, accuracy: 1e-15)
        XCTAssertEqual(R.degreesToRadians(180.0), CGFloat.pi, accuracy: 1e-15)
        XCTAssertEqual(R.radiansToDegrees(CGFloat.pi), 180.0, accuracy: 1e-12)
    }

    func testDrawing() {
        XCTAssertEqual(R.shadowBlur, CGFloat(Float(2.5)))
        XCTAssertEqual(R.shadowAlpha, 0.3)
        XCTAssertEqual(R.centerDotSize, 16.0)
        XCTAssertEqual(R.dashThickness, CGFloat(Float(1.5)))
        XCTAssertEqual(R.arcMiterLimit, 10.0)
        XCTAssertEqual(R.innerArcs.count, 22)
        XCTAssertEqual(R.innerArcs.space, CGFloat(Float(6.15)) * CGFloat.pi / 180.0)
        XCTAssertEqual(R.innerArcs.length, CGFloat(Float(10.2)) * CGFloat.pi / 180.0)
        XCTAssertEqual(R.outerArcs.count, 64)
        XCTAssertEqual(R.outerArcs.space, CGFloat(Float(2.02)) * CGFloat.pi / 180.0)
        XCTAssertEqual(R.outerArcs.length, CGFloat(Float(3.6)) * CGFloat.pi / 180.0)
        let arc = R.arc(R.innerArcs, index: 2)
        XCTAssertEqual(arc.start, 2.0 * (R.innerArcs.space + R.innerArcs.length))
        XCTAssertEqual(arc.end, arc.start + R.innerArcs.length)

        XCTAssertEqual(R.innerLines.count, 30)
        XCTAssertEqual(R.innerLines.length, 12.0)
        XCTAssertEqual(R.outerLines.count, 64)
        XCTAssertEqual(R.outerLines.length, 6.0)
        XCTAssertEqual(R.lineRects(R.innerLines, index: 1, radius: 24.0), [
            CGRect(x: 18.0, y: -24.0, width: 12.0, height: CGFloat(Float(1.5))),
            CGRect(x: -36.0, y: -24.0, width: 12.0, height: CGFloat(Float(1.5))),
            CGRect(x: 18.0, y: 24.0, width: 12.0, height: CGFloat(Float(1.5))),
            CGRect(x: -36.0, y: 24.0, width: 12.0, height: CGFloat(Float(1.5)))
        ])
    }
}
