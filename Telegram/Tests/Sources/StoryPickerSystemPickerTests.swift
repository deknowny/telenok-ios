import XCTest
import Foundation
import UIKit

/// The story camera's gallery is the system PHPicker (owner hub 16754, garvis OD-347): no limited-access banner, no
/// "Select" mode, and a tap on a photo or a video opens the story editor, as a tap on our grid did.
///
/// Setup as AttachmentSystemPickerTests: a signed-in simulator, a photo library whose newest items are two videos among
/// photos (`xcrun simctl addmedia`). Run with tools/ui-test-on-sim.sh <udid> StoryPickerSystemPickerTests.
/// Nothing is published: every editor is left with its cancel button (and "Discard" if asked), the camera with its cross.
///
/// The picker's cells are drawn in another process: they are told apart by the picker's own accessibility elements
/// when it exposes them, otherwise by the screenshot (a busy grid under our header).
class StoryPickerSystemPickerTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        let bundleId = ProcessInfo.processInfo.environment["TELENOK_APP_BUNDLE_ID"] ?? "me.telenok.app"
        app = XCUIApplication(bundleIdentifier: bundleId)
        app.launch()
        XCTAssert(app.wait(for: .runningForeground, timeout: 15.0))
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: Elements

    private func element(_ type: XCUIElement.ElementType, _ labels: [String]) -> XCUIElement {
        return app.descendants(matching: type).matching(NSPredicate(format: "label IN %@", labels)).firstMatch
    }

    private func containing(_ fragments: [String]) -> XCUIElement {
        let predicates = fragments.map { NSPredicate(format: "label CONTAINS[c] %@", $0) }
        return app.descendants(matching: .any).matching(NSCompoundPredicate(orPredicateWithSubpredicates: predicates)).firstMatch
    }

    private var newStoryButton: XCUIElement { element(.button, ["Новая история", "New Story"]) }
    private var shutterButton: XCUIElement { element(.button, ["Сделать снимок", "Take Photo", "Capture"]) }
    private var closeButtons: XCUIElementQuery { app.buttons.matching(NSPredicate(format: "label IN %@", ["Закрыть", "Close"])) }
    private var selectButton: XCUIElement { element(.button, ["Выбрать", "Select"]) }
    // The stock grid's banner with limited access and its placeholder without access.
    private var limitedBanner: XCUIElement { containing(["MANAGE", "Управлять", "limited Telenok", "ограничили"]) }
    private var noAccessPlaceholder: XCUIElement { element(.any, ["Доступ к фотографиям и видео", "Access Your Photos and Videos"]) }
    private var noAccessSettingsButton: XCUIElement { containing(["В настройки", "Open Settings", "Go to Settings"]) }
    // The story editor: its back button leaves it, "Discard" in the alert that follows drops the media.
    private var editorBack: XCUIElement { element(.button, ["Назад", "Back"]) }
    private var editorNext: XCUIElement { element(.button, ["ДАЛЕЕ", "Далее", "NEXT", "Next"]) }
    private var editorDiscard: XCUIElement { element(.button, ["Сбросить", "Discard"]) }

    private var width: CGFloat { app.frame.width }
    private var height: CGFloat { app.frame.height }

    private func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        return app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y))
    }

    private func attach(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    // The gallery sheet's cross (the camera's own is at the top of the screen).
    private var sheetCloseButton: XCUIElement? {
        return closeButtons.allElementsBoundByIndex.first(where: { $0.exists && $0.frame.minY > 200.0 })
    }

    // Our header's title next to the sheet's cross.
    private func headerTitle(_ labels: [String]) -> XCUIElement? {
        guard let close = sheetCloseButton?.frame else { return nil }
        let items = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", labels)).allElementsBoundByIndex
        return items.first(where: { $0.exists && abs($0.frame.midY - close.midY) < 24.0 })
    }

    // MARK: Pixels

    private struct Shot {
        let width: Int
        let height: Int
        let scale: CGFloat
        let pixels: [UInt8]

        init(_ screenshot: XCUIScreenshot, pointWidth: CGFloat) {
            let cgImage = screenshot.image.cgImage!
            width = cgImage.width
            height = cgImage.height
            scale = CGFloat(width) / pointWidth
            var buffer = [UInt8](repeating: 0, count: width * height * 4)
            let context = CGContext(data: &buffer, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            pixels = buffer
        }

        func rgb(_ x: CGFloat, _ y: CGFloat) -> (Int, Int, Int) {
            let px = min(width - 1, max(0, Int(x * scale)))
            let py = min(height - 1, max(0, Int(y * scale)))
            let i = (py * width + px) * 4
            return (Int(pixels[i]), Int(pixels[i + 1]), Int(pixels[i + 2]))
        }

        // Brightness spread (standard deviation of luma) of a rectangle in points: photos are busy, an empty sheet is not.
        func spread(_ rect: CGRect) -> Double {
            var values: [Double] = []
            var y = rect.minY
            while y < rect.maxY {
                var x = rect.minX
                while x < rect.maxX {
                    let c = rgb(x, y)
                    values.append(Double(c.0 + c.1 + c.2) / 3.0)
                    x += 3.0
                }
                y += 3.0
            }
            let mean = values.reduce(0.0, +) / Double(max(1, values.count))
            let variance = values.reduce(0.0) { $0 + ($1 - mean) * ($1 - mean) } / Double(max(1, values.count))
            return variance.squareRoot()
        }

        // White pixels (the picker's duration label of a video, "0:06") in a rectangle in points.
        func whiteCount(_ rect: CGRect) -> Int {
            var count = 0
            var y = rect.minY
            while y < rect.maxY {
                var x = rect.minX
                while x < rect.maxX {
                    let c = rgb(x, y)
                    if c.0 > 235 && c.1 > 235 && c.2 > 235 { count += 1 }
                    x += 1.0
                }
                y += 1.0
            }
            return count
        }
    }

    private func shot() -> Shot {
        return Shot(app.screenshot(), pointWidth: width)
    }

    // MARK: Steps

    private func openStoryCamera() {
        if !newStoryButton.waitForExistence(timeout: 10.0) {
            let chats = element(.button, ["Чаты", "Chats"])
            if chats.exists { chats.tap() }
        }
        XCTAssert(newStoryButton.waitForExistence(timeout: 10.0), "no New Story button in the chat list")
        newStoryButton.tap()
        XCTAssert(shutterButton.waitForExistence(timeout: 10.0), "the story camera did not open")
    }

    // The gallery button: "Галерея" / "Gallery" in the camera's bottom bar when the camera has its mode bar (live, video,
    // photo), otherwise the round thumbnail left of the shutter, which has no accessibility label.
    private var galleryButton: XCUIElement { element(.button, ["Галерея", "Gallery"]) }

    private func openGallery(_ name: String) {
        if galleryButton.exists {
            galleryButton.tap()
        } else {
            let shutter = shutterButton.frame
            point(40.0, shutter.midY).tap()
        }
        let deadline = Date().addingTimeInterval(6.0)
        while sheetCloseButton == nil && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.2)
        }
        XCTAssertNotNil(sheetCloseButton, "\(name): the gallery did not open")
        Thread.sleep(forTimeInterval: 0.8)
        assertSystemPicker(name)
    }

    // None of the stock grid's parts (its Select button, the limited-access banner, the no-access placeholder with its
    // settings button: the simulator's app has no library access) and the picker's photos under our header. Our header's
    // title is not an accessibility element, so it is only checked when it is one.
    private func assertSystemPicker(_ name: String) {
        Thread.sleep(forTimeInterval: 0.5)
        XCTAssertFalse(selectButton.exists, "\(name): the stock grid's Select button")
        XCTAssertFalse(limitedBanner.exists, "\(name): the limited-access banner")
        XCTAssertFalse(noAccessPlaceholder.exists, "\(name): the stock grid's no-access placeholder")
        XCTAssertFalse(noAccessSettingsButton.exists, "\(name): the stock grid's no-access settings button")
        XCTAssertNil(headerTitle(["Недавние", "Recents"]), "\(name): the stock grid's \"Recents\" header")
        waitForGrid(name)
        attach("\(name): gallery")
    }

    // The picker's grid: three cells a row from just under our header.
    private var gridTop: CGFloat { (sheetCloseButton?.frame.maxY ?? 350.0) + 7.0 }
    private var pitch: CGFloat { (width - 10.0) / 3.0 }

    private func cellRect(row: Int, column: Int) -> CGRect {
        return CGRect(x: 5.0 + pitch * CGFloat(column) + 2.0, y: gridTop + pitch * CGFloat(row) + 2.0, width: pitch - 4.0, height: pitch - 4.0)
    }

    private func waitForGrid(_ name: String) {
        let start = Date()
        while Date().timeIntervalSince(start) < 15.0 {
            if shot().spread(CGRect(x: 8.0, y: gridTop, width: width - 16.0, height: pitch * 2.0)) > 20.0 {
                return
            }
            Thread.sleep(forTimeInterval: 0.3)
        }
        attach("\(name): no grid")
        XCTFail("\(name): the picker's photos never showed in 15 s")
    }

    // A cell of the first two rows holding a video (the picker's white duration label in its bottom-right corner) or a
    // photo (none). The fixture's newest items are two videos among photos.
    private func cell(video: Bool, _ name: String) -> CGRect {
        let s = shot()
        for row in 0 ..< 2 {
            for column in 0 ..< 3 {
                let rect = cellRect(row: row, column: column)
                let badge = CGRect(x: rect.maxX - 48.0, y: rect.maxY - 24.0, width: 44.0, height: 20.0)
                if (s.whiteCount(badge) >= 12) == video {
                    return rect
                }
            }
        }
        attach("\(name): no \(video ? "video" : "photo") cell")
        XCTFail("\(name): no \(video ? "video" : "photo") in the first two rows")
        return cellRect(row: 0, column: 0)
    }

    // The story editor: its back and Next buttons. A video's editor has its play and sound buttons at the top, a photo's
    // only the save button.
    private func assertEditorOpened(video: Bool, _ name: String) {
        XCTAssert(editorNext.waitForExistence(timeout: 15.0), "\(name): the story editor did not open")
        XCTAssert(editorBack.exists, "\(name): no back button in the editor")
        Thread.sleep(forTimeInterval: 1.0)
        let topButtons = app.buttons.allElementsBoundByIndex.filter { $0.exists && $0.frame.maxY < 140.0 && $0.frame.minX > width / 2.0 }
        if video {
            XCTAssertGreaterThanOrEqual(topButtons.count, 3, "\(name): not a video's editor (no play and sound buttons)")
        } else {
            XCTAssertLessThanOrEqual(topButtons.count, 1, "\(name): not a photo's editor")
        }
        attach("\(name): editor")
    }

    // Leaves the editor without publishing: back, then "Discard" when it asks. Unchanged, it must not ask (as for a
    // library asset); changed, it must.
    private func leaveEditor(_ name: String, changed: Bool) {
        editorBack.tap()
        let asked = editorDiscard.waitForExistence(timeout: 2.0)
        if changed {
            XCTAssertTrue(asked, "\(name): leaving a changed editor did not ask to discard")
        } else {
            XCTAssertFalse(asked, "\(name): leaving an unchanged editor asked to discard")
        }
        if asked {
            attach("\(name): discard question")
            editorDiscard.tap()
        }
        XCTAssert(editorNext.waitForNonExistence(timeout: 5.0), "\(name): the editor did not close")
        Thread.sleep(forTimeInterval: 1.0)
    }

    // A change: a caption typed into the editor's caption field, the keyboard closed by a tap on the media.
    private func addCaption(_ name: String) {
        let field = app.textViews.firstMatch.exists ? app.textViews.firstMatch : element(.textView, ["Добавить подпись...", "Add a caption..."])
        XCTAssert(field.waitForExistence(timeout: 5.0), "\(name): no caption field")
        field.tap()
        XCTAssert(app.keyboards.firstMatch.waitForExistence(timeout: 5.0), "\(name): no keyboard")
        field.typeText("ui-test")
        point(width / 2.0, 200.0).tap()
        XCTAssert(app.keyboards.firstMatch.waitForNonExistence(timeout: 5.0), "\(name): the keyboard stayed")
        Thread.sleep(forTimeInterval: 0.5)
    }

    private func closeCamera() {
        if let close = sheetCloseButton {
            close.tap()
            Thread.sleep(forTimeInterval: 1.0)
        }
        let cameraClose = closeButtons.allElementsBoundByIndex.first(where: { $0.exists && $0.frame.minY < 200.0 })
        cameraClose?.tap()
        XCTAssert(newStoryButton.waitForExistence(timeout: 5.0), "the camera did not close")
    }

    // MARK: Scenarios

    // Camera → gallery: the system picker. A photo opens the story editor; left unchanged, it goes without a question
    // and the gallery is back as it was; a video opens the editor, left the same way; the same photo with a caption asks
    // to discard on leaving; the gallery and the camera closed. Nothing is published. The simulator's app has no photo
    // library access, so every item comes without its PHAsset (the picked image, the video file).
    func testGalleryIsSystemPickerAndOpensEditor() throws {
        openStoryCamera()
        openGallery("photo")
        let photo = cell(video: false, "photo")
        point(photo.midX, photo.midY).tap()
        assertEditorOpened(video: false, "photo")
        leaveEditor("photo", changed: false)

        if sheetCloseButton == nil {
            XCTAssert(shutterButton.waitForExistence(timeout: 5.0), "neither the gallery nor the camera after the photo")
            openGallery("video")
        } else {
            assertSystemPicker("back from the photo")
        }
        let video = cell(video: true, "video")
        point(video.midX, video.midY).tap()
        assertEditorOpened(video: true, "video")
        leaveEditor("video", changed: false)

        if sheetCloseButton == nil {
            openGallery("changed photo")
        } else {
            assertSystemPicker("back from the video")
        }
        let again = cell(video: false, "changed photo")
        point(again.midX, again.midY).tap()
        assertEditorOpened(video: false, "changed photo")
        addCaption("changed photo")
        leaveEditor("changed photo", changed: true)
        closeCamera()
    }
}
