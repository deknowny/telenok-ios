import XCTest
import CoreGraphics
import TlkLens

/// The avatar editor's «crop last» against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorController.m:168-183, :351-357, PGPhotoEditor.m:171-176, :396-460,
/// PGPhotoToolComposer.m:182-200, GPUImageCropFilter.m:62-80, TGPhotoAvatarCropView.m:82-89, :486-490).
final class TlkAvatarCropLastRulesTests: XCTestCase {
    typealias R = TlkAvatarCropLastRules

    func testFullPreview() {
        XCTAssertTrue(R.avatarCropsLast)
        XCTAssertEqual(R.fullPreviewMaxSide, 1024.0)
        // TGScaleToSize: width first, floored height; height-bound when taller.
        XCTAssertEqual(R.fullPreviewSize(originalSize: CGSize(width: 4032.0, height: 3024.0)), CGSize(width: 1024.0, height: 768.0))
        XCTAssertEqual(R.fullPreviewSize(originalSize: CGSize(width: 3024.0, height: 4032.0)), CGSize(width: 768.0, height: 1024.0))
        XCTAssertEqual(R.fullPreviewSize(originalSize: CGSize(width: 1000.0, height: 333.0)), CGSize(width: 1024.0, height: 340.0))
        // Smaller photos are scaled up, as TGScaleToSize does.
        XCTAssertEqual(R.fullPreviewSize(originalSize: CGSize(width: 512.0, height: 512.0)), CGSize(width: 1024.0, height: 1024.0))

        let scale = R.fullPreviewScale(imageViewWidth: 4032.0, originalSize: CGSize(width: 4032.0, height: 3024.0), mirrored: false)
        XCTAssertEqual(scale.x, 3.9375)
        XCTAssertEqual(scale.y, 3.9375)
        let mirrored = R.fullPreviewScale(imageViewWidth: 4032.0, originalSize: CGSize(width: 4032.0, height: 3024.0), mirrored: true)
        XCTAssertEqual(mirrored.x, -3.9375)
        XCTAssertEqual(mirrored.y, 3.9375)
    }

    func testEditorOriginalSize() {
        XCTAssertEqual(R.editorOriginalSize(assetSize: CGSize(width: 4032.0, height: 3024.0), maximumTextureSize: 8192.0), CGSize(width: 4032.0, height: 3024.0))
        XCTAssertEqual(R.editorOriginalSize(assetSize: CGSize(width: 8192.0, height: 100.0), maximumTextureSize: 8192.0), CGSize(width: 8192.0, height: 100.0))
        XCTAssertEqual(R.editorOriginalSize(assetSize: CGSize(width: 16384.0, height: 4096.0), maximumTextureSize: 8192.0), CGSize(width: 8192.0, height: 2048.0))
    }

    func testNormalizedCropRect() {
        let original = CGSize(width: 4000.0, height: 3000.0)
        XCTAssertEqual(R.normalizedCropRect(CGRect(x: 500.0, y: 0.0, width: 3000.0, height: 3000.0), originalSize: original), CGRect(x: 0.125, y: 0.0, width: 0.75, height: 1.0))
        // Clamped to 0…1 per component.
        XCTAssertEqual(R.normalizedCropRect(CGRect(x: -100.0, y: 3100.0, width: 5000.0, height: 3000.0), originalSize: original), CGRect(x: 0.0, y: 1.0, width: 1.0, height: 1.0))
    }

    func testCropPixelRect() {
        let normalized = CGRect(x: 0.125, y: 0.0, width: 0.75, height: 1.0)
        XCTAssertEqual(R.cropPixelRect(normalizedCropRect: normalized, textureSize: CGSize(width: 2560.0, height: 1920.0)), CGRect(x: 320.0, y: 0.0, width: 1920.0, height: 1920.0))
        // Size truncated as the (int) framebuffer, origin kept in the texture.
        let odd = CGRect(x: 0.3333, y: 0.1, width: 0.6667, height: 0.8999)
        XCTAssertEqual(R.cropPixelRect(normalizedCropRect: odd, textureSize: CGSize(width: 1000.0, height: 1000.0)), CGRect(x: 333.0, y: 100.0, width: 666.0, height: 899.0))
        let edge = CGRect(x: 0.999, y: 0.0, width: 0.5, height: 1.0)
        XCTAssertEqual(R.cropPixelRect(normalizedCropRect: edge, textureSize: CGSize(width: 1000.0, height: 10.0)), CGRect(x: 500.0, y: 0.0, width: 500.0, height: 10.0))
        XCTAssertEqual(R.cropPixelRect(normalizedCropRect: CGRect(), textureSize: CGSize(width: 10.0, height: 10.0)), CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0))
    }

    func testComposerSizes() {
        XCTAssertEqual(R.composerImageSize(cropRect: CGRect(x: 500.0, y: 0.0, width: 3000.0, height: 3000.0)), CGSize(width: 3000.0, height: 3000.0))
        XCTAssertEqual(R.textureAspectRatio(textureSize: CGSize(width: 2560.0, height: 1920.0)), 0.75)
        XCTAssertTrue(R.histogramCountsWholePhoto)
    }
}
