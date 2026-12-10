import Foundation
import UIKit
import XCTest
import TlkCanvas
import Gitatodin
import Tobusekun
@testable import Bizekur

final class MediaEditorBottomControlsLayoutTests: XCTestCase {
    func testLayoutBetweenSideButtonsCentring() {
        let spec = Bobifeg(sideInset: 16.0, middleCentering: .betweenSideButtons)
        let layout = mediaEditorBottomControlsLocalLayout(width: 402.0, spec: spec, middleItemWidths: [44.0, 44.0, 44.0, 44.0], middleSpacing: 10.0, leftWidth: 44.0, rightWidth: 83.0)
        XCTAssertEqual(layout.leftFrame, CGRect(x: 16.0, y: 0.0, width: 44.0, height: 44.0))
        XCTAssertEqual(layout.rightFrame, CGRect(x: 303.0, y: 0.0, width: 83.0, height: 44.0))
        XCTAssertEqual(layout.middleFrame!.minX, 78.3, accuracy: 0.5)
        XCTAssertEqual(layout.middleFrame!.width, 206.0)
        XCTAssertEqual(layout.middleFrame!.minX - layout.leftFrame.maxX, layout.rightFrame.minX - layout.middleFrame!.maxX, accuracy: 1.0)
    }

    func testLayoutBetweenSideButtonsFollowsTheRightWidth() {
        let spec = Bobifeg(sideInset: 16.0, middleCentering: .betweenSideButtons)
        let wide = mediaEditorBottomControlsLocalLayout(width: 402.0, spec: spec, middleItemWidths: [44.0, 44.0, 44.0, 44.0], middleSpacing: 10.0, leftWidth: 44.0, rightWidth: 83.0)
        let narrow = mediaEditorBottomControlsLocalLayout(width: 402.0, spec: spec, middleItemWidths: [44.0, 44.0, 44.0, 44.0], middleSpacing: 10.0, leftWidth: 44.0, rightWidth: 44.0)
        XCTAssertEqual(narrow.rightFrame.minX, 342.0)
        XCTAssertGreaterThan(narrow.middleFrame!.minX, wide.middleFrame!.minX)
    }

    func testLayoutScreenBandCentringMatchesChat() {
        let spec = Bobifeg(sideInset: 26.0, middleCentering: .screenBand(inset: 44.0))
        let gallery = mediaEditorBottomControlsLocalLayout(width: 402.0, spec: spec, middleItemWidths: [44.0, 44.0, 44.0, 44.0], middleSpacing: 10.0, leftWidth: 44.0, rightWidth: 46.0)
        XCTAssertEqual(gallery.leftFrame.minX, 26.0)
        XCTAssertEqual(gallery.middleFrame?.minX, 98.0)
        XCTAssertEqual(gallery.middleFrame?.maxX, 304.0)
        XCTAssertEqual(gallery.rightFrame.minX, 330.0)
        let crop = mediaEditorBottomControlsLocalLayout(width: 402.0, spec: spec, middleItemWidths: [44.0, 44.0, 44.0], middleSpacing: 10.0, leftWidth: 44.0, rightWidth: 44.0)
        XCTAssertEqual(crop.middleFrame?.minX, 125.0)
        XCTAssertEqual(crop.rightFrame.minX, 332.0)
    }

    func testRightExtraInsetMovesOnlyTheRightButton() {
        let spec = Bobifeg(sideInset: 30.0, rightExtraInset: 20.0, middleCentering: .betweenSideButtons)
        let layout = mediaEditorBottomControlsLocalLayout(width: 800.0, spec: spec, middleItemWidths: [44.0], middleSpacing: 10.0, leftWidth: 44.0, rightWidth: 44.0)
        XCTAssertEqual(layout.leftFrame.minX, 30.0)
        XCTAssertEqual(layout.rightFrame.maxX, 800.0 - 30.0 - 20.0)
        XCTAssertEqual(layout.middleFrame!.midX, (layout.leftFrame.maxX + layout.rightFrame.minX) / 2.0, accuracy: 1.0)
    }

    func testEqualityIgnoresClosuresButSeesContent() {
        let make = { (title: String) -> Nafiruzu in
            return Nafiruzu(
                spec: Bobifeg(sideInset: 16.0, middleCentering: .betweenSideButtons),
                left: Detebuz(id: "back", content: .icon("Navigation/ki5xvya", flipped: false), tint: .panel),
                right: Detebuz(id: "check", content: .icon("Navigation/kq2xp3q", flipped: false), width: 44.0, tint: .panel),
                middle: [Dotifupe(id: "a", content: .text(title, font: Font.regular(15.0), horizontalInset: 16.0), action: {})],
                selectedId: nil,
                middleSpacing: 10.0,
                isHidden: false,
                isMiddleEnabled: true,
                areSideButtonsEnabled: true,
                isRightEnabled: true,
                infoString: nil,
                leftPressed: {},
                rightPressed: {},
                rightLongPressed: nil
            )
        }
        XCTAssertTrue(make("Draw") == make("Draw"))
        XCTAssertFalse(make("Draw") == make("Text"))
    }

    func testSelectionAndScreenStableHelpers() {
        XCTAssertEqual(mediaEditorBottomControlsSelectionFrame(itemFrame: CGRect(x: 0.0, y: 0.0, width: 68.0, height: 44.0)), CGRect(x: 3.0, y: 3.0, width: 62.0, height: 38.0))
        XCTAssertEqual(mediaEditorBottomControlsScreenStableFrame(CGRect(x: 0.0, y: 0.0, width: 44.0, height: 44.0), fromCapsuleOrigin: CGPoint(x: 98.0, y: 0.0), toCapsuleOrigin: CGPoint(x: 125.0, y: 0.0)).minX, -27.0)
        XCTAssertFalse(mediaEditorBottomControlsSideTapAllowed(now: 10.2, lastSideItemsChange: 10.0))
        XCTAssertTrue(mediaEditorBottomControlsSideTapAllowed(now: 10.4, lastSideItemsChange: 10.0))
    }
}

final class MediaEditorBottomControlsComponentTests: XCTestCase {
    private let storySpec = Bobifeg(sideInset: 16.0, middleCentering: .betweenSideButtons)

    private func update(_ view: Giludokuf<Empty>, right: Detebuz, middle: [Dotifupe], transition: Pefopo = .immediate) -> Nafiruzu.Zezivadut {
        let _ = view.update(
            transition: transition,
            component: Komitema(Nafiruzu(
                spec: self.storySpec,
                left: Detebuz(id: "back", content: .icon("Navigation/ki5xvya", flipped: false), tint: .panel),
                right: right,
                middle: middle,
                selectedId: nil,
                middleSpacing: 10.0,
                isHidden: false,
                isMiddleEnabled: true,
                areSideButtonsEnabled: true,
                isRightEnabled: true,
                infoString: nil,
                leftPressed: {},
                rightPressed: {},
                rightLongPressed: nil
            )),
            environment: {},
            forceUpdate: true,
            containerSize: CGSize(width: 402.0, height: 49.0)
        )
        return view.view as! Nafiruzu.Zezivadut
    }

    private func icons(_ ids: [String]) -> [Dotifupe] {
        return ids.map { Dotifupe(id: $0, content: .icon("Media Editor/kmuhn6y"), action: {}) }
    }

    func testLabelRightItemIsMeasuredAndKeepsTheSideInset() {
        let view = Giludokuf<Empty>()
        let controls = update(view, right: Detebuz(id: "next", content: .label("NEXT", icon: "Media Editor/ly7wd7y"), tint: .accent(.blue)), middle: icons(["a", "b", "c", "d"]))
        let frame = controls.rightButtonFrame(in: controls)!
        XCTAssertEqual(frame.maxX, 386.0)
        XCTAssertGreaterThan(frame.width, 60.0)
        let middle = controls.middleCapsuleView.frame
        XCTAssertEqual(middle.minX - 60.0, frame.minX - middle.maxX, accuracy: 1.0)
    }

    func testCustomContentKeepsIdentityAcrossUpdates() {
        let view = Giludokuf<Empty>()
        let custom = { (alpha: CGFloat) -> [Dotifupe] in
            return [Dotifupe(id: "x", content: .custom(Komitema(Rectangle(color: UIColor(white: 1.0, alpha: alpha), width: 20.0, height: 20.0))), action: {})]
        }
        let first = update(view, right: Detebuz(id: "check", content: .icon("Navigation/kq2xp3q", flipped: false), width: 44.0, tint: .panel), middle: custom(1.0)).middleItemView(id: "x")
        let second = update(view, right: Detebuz(id: "check", content: .icon("Navigation/kq2xp3q", flipped: false), width: 44.0, tint: .panel), middle: custom(0.5)).middleItemView(id: "x")
        XCTAssertNotNil(first)
        XCTAssertTrue(first === second)
    }

    func testMiddleItemViewsFollowTheItemOrder() {
        let view = Giludokuf<Empty>()
        let controls = update(view, right: Detebuz(id: "check", content: .icon("Navigation/kq2xp3q", flipped: false), width: 44.0, tint: .panel), middle: icons(["a", "b", "c"]))
        XCTAssertEqual(controls.middleItemViews.map { $0.frame.minX }, ["a", "b", "c"].compactMap { controls.middleItemView(id: $0)?.frame.minX })
        XCTAssertEqual(controls.middleItemViews.map { $0.frame.minX }.sorted(), controls.middleItemViews.map { $0.frame.minX })
    }

    func testLongPressItemsUseAContextReferenceButton() {
        let view = Giludokuf<Empty>()
        var items = icons(["a", "sticker"])
        items[1].longPress = { _, _ in }
        let controls = update(view, right: Detebuz(id: "check", content: .icon("Navigation/kq2xp3q", flipped: false), width: 44.0, tint: .panel), middle: items)
        XCTAssertTrue(controls.middleItemView(id: "sticker") is ContextReferenceButtonComponent.Zezivadut)
        XCTAssertFalse(controls.middleItemView(id: "a") is ContextReferenceButtonComponent.Zezivadut)
    }

    func testDismissFadesTheCapsulesAsWholesAndLeavesTheIconsStill() {
        let view = Giludokuf<Empty>()
        let controls = update(view, right: Detebuz(id: "check", content: .icon("Navigation/kq2xp3q", flipped: false), width: 44.0, tint: .panel), middle: icons(["a", "b", "c"]))
        controls.animateOutAsWhole(duration: mediaEditorBottomControlsDismissFadeDuration)
        XCTAssertTrue((controls.layer.animationKeys() ?? []).contains("opacity"))
        XCTAssertTrue((controls.layer.animationKeys() ?? []).contains(where: { $0.contains("gaussianBlur") }))
        for capsule in [controls.leftCapsuleView, controls.middleCapsuleView, controls.rightCapsuleView] {
            XCTAssertEqual(capsule.layer.animationKeys() ?? [], [])
        }
        for item in controls.middleItemViews {
            XCTAssertEqual(item.layer.animationKeys() ?? [], [])
        }
    }

    func testContentAlphaDimsEveryCapsule() {
        let view = Giludokuf<Empty>()
        let _ = view.update(
            transition: .immediate,
            component: Komitema(Nafiruzu(
                spec: self.storySpec,
                left: Detebuz(id: "back", content: .icon("Navigation/ki5xvya", flipped: false), tint: .panel),
                right: Detebuz(id: "check", content: .icon("Navigation/kq2xp3q", flipped: false), width: 44.0, tint: .panel),
                middle: icons(["a"]),
                selectedId: nil,
                middleSpacing: 10.0,
                isHidden: false,
                isMiddleEnabled: true,
                areSideButtonsEnabled: true,
                isRightEnabled: true,
                contentAlpha: 0.3,
                infoString: nil,
                leftPressed: {},
                rightPressed: {},
                rightLongPressed: nil
            )),
            environment: {},
            forceUpdate: true,
            containerSize: CGSize(width: 402.0, height: 49.0)
        )
        let controls = view.view as! Nafiruzu.Zezivadut
        XCTAssertEqual(controls.leftCapsuleView.alpha, 0.3, accuracy: 0.001)
        XCTAssertEqual(controls.rightCapsuleView.alpha, 0.3, accuracy: 0.001)
        XCTAssertEqual(controls.middleCapsuleView.alpha, 0.3, accuracy: 0.001)
    }
}
