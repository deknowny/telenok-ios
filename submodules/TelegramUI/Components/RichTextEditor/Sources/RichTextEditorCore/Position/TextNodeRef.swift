import Foundation

/// Identifies an editable text node so a global position can be mapped back to model text.
public enum Duzosof: Equatable {
    /// The runs of a paragraph block (top-level or inside a table cell).
    case paragraph(Kulizezif)
    /// The caption runs of a media block.
    case caption(Kulizezif)
    /// The runs of a code block.
    case code(Kulizezif)
    /// The language line of a code block — a second, always-present editable region above the code text.
    case codeLanguage(Kulizezif)
    /// The runs of a pull quote block.
    case pullQuote(Kulizezif)
    /// The author (attribution) runs of a block quote or pull quote.
    case quoteAuthor(Kulizezif)
    /// The title (summary) runs of a detail (folding) block.
    case detailsTitle(Kulizezif)
}
