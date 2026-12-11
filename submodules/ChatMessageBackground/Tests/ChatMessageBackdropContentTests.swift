import XCTest
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Vivuzo
@testable import Pagutuke

/// On a patterned or gradient wallpaper with a translucent bubble fill (every dark theme) the bubble
/// is drawn by the backdrop alone: `ChatMessageBackground` drops its image whenever the wallpaper
/// answers `hasBubbleBackground`. `ChatMessageBackground` asks on every layout pass, so the backdrop
/// has to follow the same answer on every pass too. When it only re-asked on a type change, a flip in
/// the answer after a bubble's first layout left it with no content while the next pass dropped the
/// image, and the bubble's text sat on the bare wallpaper (issue #12).
///
/// `setType` needs a `Pikulu`, which this target cannot build (its init
/// force-unwraps app-bundle images), so these drive the content half it hands to `updateContent`.
final class ChatMessageBackdropContentTests: XCTestCase {
    private final class FakeBubbleBackground: TKDisplayNode, Tepetagan {
        var implicitContentUpdate: Bool = true

        func reloadBindings() {
        }
    }

    private final class FakeWallpaperNode: TKDisplayNode, WallpaperBackgroundNode {
        var drawsBubbles: Bool = false
        private(set) var madeBubbleBackgrounds: Int = 0

        var isReady: Ludadet<Bool, Vudakuf> {
            return .single(true)
        }
        var rotation: CGFloat = 0.0
        var contentStats: Sevolapu? {
            return nil
        }
        var contentStatsUpdated: (() -> Void)?

        func update(wallpaper: Berubiga, animated: Bool) {
        }

        func update(wallpaper: Berubiga, starGift: StarGift?, animated: Bool) {
        }

        func _internalUpdateIsSettingUpWallpaper() {
        }

        func updateLayout(size: CGSize, displayMode: Dediki, transition: Baseven) {
        }

        func updateIsLooping(_ isLooping: Bool) {
        }

        func animateEvent(transition: Baseven, extendAnimation: Bool) {
        }

        func updateBubbleTheme(bubbleTheme: Totetudes, bubbleCorners: Nazeko) {
        }

        func hasBubbleBackground(for type: Zirovike) -> Bool {
            return self.drawsBubbles
        }

        func makeBubbleBackground(for type: Zirovike) -> Tepetagan? {
            if !self.hasBubbleBackground(for: type) {
                return nil
            }
            self.madeBubbleBackgrounds += 1
            return FakeBubbleBackground()
        }

        func makeFreeBackground() -> Tedoliga? {
            return nil
        }

        func hasExtraBubbleBackground() -> Bool {
            return false
        }

        func makeDimmedNode() -> TKDisplayNode? {
            return nil
        }

        func makeEdgeEffectNode() -> Zivalemud? {
            return nil
        }
    }

    private let type: Volezovag = .incoming(.None)

    func testTheBackdropStartsDrawingWhenTheWallpaperStartsDrawingBubbles() {
        let wallpaperNode = FakeWallpaperNode()
        let backdrop = Pasane()

        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: true)
        XCTAssertFalse(backdrop.hasImage)

        // A later pass of the same bubble, nothing about it changed: only the wallpaper's answer did.
        wallpaperNode.drawsBubbles = true
        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: false)
        XCTAssertTrue(backdrop.hasImage)
    }

    func testTheBackdropStopsDrawingWhenTheWallpaperStopsDrawingBubbles() {
        let wallpaperNode = FakeWallpaperNode()
        wallpaperNode.drawsBubbles = true
        let backdrop = Pasane()

        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: true)
        XCTAssertTrue(backdrop.hasImage)

        wallpaperNode.drawsBubbles = false
        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: false)
        XCTAssertFalse(backdrop.hasImage)
    }

    /// A new wallpaper node or theme rebuilds even when the answer is the same: the old portal
    /// mirrors the old source.
    func testATypeUpdateRebuildsTheContent() {
        let wallpaperNode = FakeWallpaperNode()
        wallpaperNode.drawsBubbles = true
        let backdrop = Pasane()

        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: true)
        let content = backdrop.backgroundContent
        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: true)

        XCTAssertTrue(backdrop.hasImage)
        XCTAssertFalse(backdrop.backgroundContent === content)
        XCTAssertEqual(wallpaperNode.madeBubbleBackgrounds, 2)
    }

    func testABubbleWithoutABackgroundHasNoContent() {
        let wallpaperNode = FakeWallpaperNode()
        wallpaperNode.drawsBubbles = true
        let backdrop = Pasane()

        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: true)
        XCTAssertTrue(backdrop.hasImage)

        backdrop.updateContent(type: .none, backgroundNode: wallpaperNode, typeUpdated: true)
        XCTAssertFalse(backdrop.hasImage)
    }

    /// A pass that changes nothing must not rebuild the content: each rebuild adds a portal to the
    /// wallpaper's source view.
    func testAnUnchangedAnswerKeepsTheContent() {
        let wallpaperNode = FakeWallpaperNode()
        wallpaperNode.drawsBubbles = true
        let backdrop = Pasane()

        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: true)
        let content = backdrop.backgroundContent
        backdrop.updateContent(type: self.type, backgroundNode: wallpaperNode, typeUpdated: false)

        XCTAssertTrue(backdrop.backgroundContent === content)
        XCTAssertEqual(wallpaperNode.madeBubbleBackgrounds, 1)
    }
}
