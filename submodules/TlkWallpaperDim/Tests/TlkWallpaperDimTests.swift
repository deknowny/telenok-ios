import XCTest
import TlkWallpaperDim

final class TlkWallpaperDimTests: XCTestCase {
    // Stock: submodules/WallpaperBackgroundNode/Sources/WallpaperBackgroundNode.swift updateDimming @ 4586e98de3.
    func testDarkThemeDimsByIntensity() {
        XCTAssertEqual(TlkWallpaperDim.opacity(isDarkAppearance: true, intensity: 50), 0.5, accuracy: 1e-6)
        XCTAssertEqual(TlkWallpaperDim.opacity(isDarkAppearance: true, intensity: 100), 1.0, accuracy: 1e-6)
        XCTAssertEqual(TlkWallpaperDim.opacity(isDarkAppearance: true, intensity: 250), 1.0, accuracy: 1e-6)
    }

    func testLightThemeNeverDims() {
        XCTAssertEqual(TlkWallpaperDim.opacity(isDarkAppearance: false, intensity: 80), 0.0)
    }

    func testNoIntensityOrZeroOrNegativeDoesNotDim() {
        XCTAssertEqual(TlkWallpaperDim.opacity(isDarkAppearance: true, intensity: nil), 0.0)
        XCTAssertEqual(TlkWallpaperDim.opacity(isDarkAppearance: true, intensity: 0), 0.0)
        XCTAssertEqual(TlkWallpaperDim.opacity(isDarkAppearance: true, intensity: -10), 0.0)
    }
}
