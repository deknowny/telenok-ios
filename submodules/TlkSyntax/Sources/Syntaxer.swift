#if canImport(UIKit)
import Foundation
import UIKit

// The app-facing highlighter: the same calls as the stock ObjC Syntaxer/SyntaxterTheme
// (third-party/libprisma/include/libprisma/Syntaxer.h@telenok-main), now over TlkSyntaxHighlighter.

public final class SyntaxterTheme: @unchecked Sendable {
    public let dark: Bool
    public let textColor: UIColor
    public let textFont: UIFont
    public let italicFont: UIFont
    public let mediumFont: UIFont

    public init(dark: Bool, textColor: UIColor, textFont: UIFont, italicFont: UIFont, mediumFont: UIFont) {
        self.dark = dark
        self.textColor = textColor
        self.textFont = textFont
        self.italicFont = italicFont
        self.mediumFont = mediumFont
    }
}

public final class Syntaxer: @unchecked Sendable {
    private let highlighter: TlkSyntaxHighlighter

    /// `nil` when the grammars are missing from the app (TlkSyntax.bundle/grammars.dat).
    public init?() {
        let bundleName = "TlkSyntax"
        let path = ((Bundle(for: Syntaxer.self).bundlePath as NSString).appendingPathComponent(bundleName + ".bundle") as NSString).appendingPathComponent("grammars.dat")
        guard let data = FileManager.default.contents(atPath: path), let languages = TlkSyntaxLanguages(data: data) else {
            return nil
        }
        self.highlighter = TlkSyntaxHighlighter(languages: languages)
    }

    /// `code` painted with the theme: every character keeps its place, so the result is as long as `code`.
    public func syntax(_ code: String, language: String, theme: SyntaxterTheme) -> NSAttributedString? {
        let source = code as NSString
        let nodes = self.highlighter.tokenize(code, language: language)
        let result = NSMutableAttributedString(string: code)
        for run in TlkSyntaxPalette.runs(nodes, dark: theme.dark) where run.range.length > 0 {
            let color = run.brush.color.flatMap { rgb in
                UIColor(red: CGFloat((rgb >> 16) & 0xff) / 255.0, green: CGFloat((rgb >> 8) & 0xff) / 255.0, blue: CGFloat(rgb & 0xff) / 255.0, alpha: 1.0)
            } ?? theme.textColor
            let font: UIFont
            switch run.brush.face {
            case .regular:
                font = theme.textFont
            case .medium:
                font = theme.mediumFont
            case .italic:
                font = theme.italicFont
            }
            result.addAttributes([.foregroundColor: color, .font: font], range: run.range)
        }
        if result.length != source.length {
            return nil
        }
        return result
    }

    /// Language key → display name.
    public var languages: [String: String] {
        return self.highlighter.languages.displayNames
    }
}
#endif
