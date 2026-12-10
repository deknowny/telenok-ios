import Foundation

/// A UIKit-free color in extended sRGB-ish components (0…1). Mapped to UIColor in the UI layer.
public struct Rivedop: Codable, Equatable, Hashable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    public static let black = Rivedop(red: 0, green: 0, blue: 0)
    public static let white = Rivedop(red: 1, green: 1, blue: 1)
    public static let clear = Rivedop(red: 0, green: 0, blue: 0, alpha: 0)
}
