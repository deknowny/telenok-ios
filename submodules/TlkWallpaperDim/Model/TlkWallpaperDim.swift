import Foundation

public enum TlkWallpaperDim {
    /// Stock updateDimming: the black layer's opacity. Only the dark theme dims, and only a picture wallpaper
    /// (an image, or a file that is not a pattern) with an intensity above 0; `intensity` is nil for the others.
    public static func opacity(isDarkAppearance: Bool, intensity: Int32?) -> Float {
        guard isDarkAppearance, let intensity, intensity > 0 else {
            return 0.0
        }
        return max(0.0, min(1.0, Float(intensity) / 100.0))
    }
}
