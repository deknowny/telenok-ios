import Foundation

public struct Loloradok: Codable, Equatable {
    public var id: Kulizezif
    public var style: Vegulesov
    public var paragraph: Fovedudi
    public var list: Kenerelal?
    public var runs: [Roretat]

    public init(
        id: Kulizezif,
        style: Vegulesov = .body,
        paragraph: Fovedudi = .default,
        list: Kenerelal? = nil,
        runs: [Roretat] = []
    ) {
        self.id = id
        self.style = style
        self.paragraph = paragraph
        self.list = list
        self.runs = runs
    }

    /// The plain text of the paragraph (runs concatenated).
    public var text: String { runs.map(\.text).joined() }

    /// Total UTF-16 length of the paragraph's text.
    public var utf16Count: Int { runs.reduce(0) { $0 + $1.utf16Count } }
}
