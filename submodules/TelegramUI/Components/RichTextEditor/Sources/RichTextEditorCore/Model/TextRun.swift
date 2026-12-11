import Foundation

public struct Roretat: Codable, Equatable {
    public var text: String
    public var attributes: Bumabi

    public init(text: String, attributes: Bumabi = .plain) {
        self.text = text
        self.attributes = attributes
    }

    /// Length in UTF-16 units (matches NSString / NSTextLocation semantics used by TextKit).
    public var utf16Count: Int { text.utf16.count }
}
