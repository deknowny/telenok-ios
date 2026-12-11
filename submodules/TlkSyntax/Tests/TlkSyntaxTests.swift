import Foundation
import XCTest
@testable import TlkSyntax

/// The Swift engine against the old libprisma C++ engine: Tests/golden.txt is the old engine's token trees for
/// Tests/corpus.txt (every language × 8 generic snippets, plus real snippets for the common languages), written
/// by it before it was removed (third-party/libprisma@telenok-main, a host build of SyntaxHighlighter.cpp).
final class TlkSyntaxTests: XCTestCase {
    private static func file(_ path: String) throws -> Data {
        let environment = ProcessInfo.processInfo.environment
        if let root = environment["TEST_SRCDIR"] {
            let workspace = environment["TEST_WORKSPACE"] ?? "_main"
            let url = URL(fileURLWithPath: root).appendingPathComponent(workspace).appendingPathComponent("submodules/TlkSyntax").appendingPathComponent(path)
            if let data = try? Data(contentsOf: url) {
                return data
            }
        }
        let here = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try Data(contentsOf: here.appendingPathComponent(path))
    }

    private static let languages: TlkSyntaxLanguages? = {
        guard let data = try? file("Resources/grammars.dat") else {
            return nil
        }
        return TlkSyntaxLanguages(data: data)
    }()

    private func highlighter() throws -> TlkSyntaxHighlighter {
        return TlkSyntaxHighlighter(languages: try XCTUnwrap(TlkSyntaxTests.languages, "grammars.dat loads"))
    }

    private static func escape(_ s: String) -> String {
        var out = ""
        for ch in s.unicodeScalars {
            switch ch {
            case "\\":
                out += "\\\\"
            case "\"":
                out += "\\\""
            case "\n":
                out += "\\n"
            case "\r":
                out += "\\r"
            case "\t":
                out += "\\t"
            case "\u{0C}":
                out += "\\f"
            default:
                out.unicodeScalars.append(ch)
            }
        }
        return out
    }

    /// The generator's format: `{type|alias:children}` and `"text"`, empty text left out.
    private static func serialize(_ nodes: [TlkSyntaxNode], _ text: NSString) -> String {
        var out = ""
        for node in nodes {
            switch node {
            case let .text(range):
                if range.length > 0 {
                    out += "\"" + escape(text.substring(with: range)) + "\""
                }
            case let .token(type, alias, children):
                out += "{" + type + "|" + alias + ":" + serialize(children, text) + "}"
            }
        }
        return out
    }

    private static func flatten(_ nodes: [TlkSyntaxNode], _ text: NSString) -> String {
        var out = ""
        for node in nodes {
            switch node {
            case let .text(range):
                out += text.substring(with: range)
            case let .token(_, _, children):
                out += flatten(children, text)
            }
        }
        return out
    }

    func testGrammarTableLoads() throws {
        let languages = try XCTUnwrap(TlkSyntaxTests.languages)
        XCTAssertEqual(languages.patterns.count, 3666)
        XCTAssertEqual(languages.grammars.count, 922)
        XCTAssertEqual(languages.languages.count, 382)
        XCTAssertEqual(languages.displayNames["swift"], "Swift")
        XCTAssertNil(TlkSyntaxLanguages(data: Data()))
    }

    /// Every Prism pattern, rewritten for ICU, compiles (the old engine compiled them all with boost).
    func testEveryPatternCompiles() throws {
        let languages = try XCTUnwrap(TlkSyntaxTests.languages)
        var failed: [String] = []
        for pattern in languages.patterns where pattern.regex == nil {
            failed.append(pattern.source + " → " + TlkSyntaxRegexTranslator.icuPattern(pattern.source, multiline: pattern.multiline))
        }
        XCTAssertEqual(failed.count, 0, failed.prefix(10).joined(separator: "\n"))
    }

    func testMatchesTheOldEngineOnTheCorpus() throws {
        let highlighter = try self.highlighter()
        let corpus = try TlkSyntaxTests.file("Tests/corpus.txt")
        let golden = String(decoding: try TlkSyntaxTests.file("Tests/golden.txt"), as: UTF8.self).split(separator: "\n", omittingEmptySubsequences: false)
        let bytes = [UInt8](corpus)
        var offset = 0
        var index = 0
        var mismatches: [String] = []
        var knownDifferences = 0
        var total = 0
        func line() -> String {
            let start = offset
            while offset < bytes.count, bytes[offset] != 0x0A {
                offset += 1
            }
            let value = String(decoding: bytes[start ..< offset], as: UTF8.self)
            offset += 1
            return value
        }
        while offset < bytes.count {
            let language = line()
            let length = Int(line()) ?? 0
            let code = String(decoding: bytes[offset ..< offset + length], as: UTF8.self)
            offset += length + 1
            let expected = String(golden[index])
            index += 1
            let nodes = highlighter.tokenize(code, language: language)
            let actual = language + "\t" + TlkSyntaxTests.serialize(nodes, code as NSString)
            total += 1
            if TlkSyntaxTests.oldEngineMisreadUnicodeEscapes.contains(language) {
                // Lossless, and not compared: see `oldEngineMisreadUnicodeEscapes`.
                XCTAssertEqual(TlkSyntaxTests.flatten(nodes, code as NSString), code, language)
                if actual != expected {
                    knownDifferences += 1
                }
                continue
            }
            if actual != expected {
                mismatches.append("expected: \(expected.prefix(300))\nactual:   \(actual.prefix(300))")
            }
        }
        XCTAssertEqual(total, 3085)
        XCTAssertEqual(mismatches.count, 0, "\(mismatches.count) of \(total) differ; first:\n" + mismatches.prefix(5).joined(separator: "\n"))
        // The known differences are still there (and only there): the corpus does exercise them.
        XCTAssertEqual(knownDifferences, 13)
    }

    /// The old engine ran boost::regex on UTF-8 bytes, where `\uXXXX` is not a code point but boost's
    /// "upper-case letter" class followed by four literal characters. So in these grammars it coloured wrong
    /// things (dhall's operator matched the `a` of `var`) and missed right ones (YAML keys with capitals or
    /// the letters d, f, e, 0, 8). The new engine reads `\uXXXX` as JavaScript and Prism mean it; these
    /// languages are checked for losslessness instead of against the old trees.
    private static let oldEngineMisreadUnicodeEscapes: Set<String> = ["yaml", "yml", "dhall"]

    /// The brightscript token cycle that once exhausted the stack ends at the recursion cap, losslessly.
    func testRecursionCapKeepsTextIntact() throws {
        let highlighter = try self.highlighter()
        XCTAssertEqual(TlkSyntaxHighlighter.maxTokenizeDepth, 128)
        for code in ["#iFclude <a>", "#iFclude <a>2}", "#iFclude <a>2}ss", "#iFncLude x <a>\u{0C}racde <a>\u{0C}rac{{1}{2}", "print 1"] {
            let nodes = highlighter.tokenize(code, language: "brightscript")
            XCTAssertEqual(TlkSyntaxTests.flatten(nodes, code as NSString), code)
        }
    }

    func testUnknownLanguageIsOnePlainPiece() throws {
        let highlighter = try self.highlighter()
        XCTAssertEqual(highlighter.tokenize("let x = 1", language: "Swift"), [.text(NSRange(location: 0, length: 9))])
    }

    /// Non-ASCII code is highlighted by character (the old engine split UTF-8 and then gave up on the block).
    func testNonAsciiTextIsHighlightedAndLossless() throws {
        let highlighter = try self.highlighter()
        let code = "let имя = \"Привет 👋\" // коммент\nlet y = 1"
        let nodes = highlighter.tokenize(code, language: "swift")
        XCTAssertEqual(TlkSyntaxTests.flatten(nodes, code as NSString), code)
        let runs = TlkSyntaxPalette.runs(nodes, dark: false)
        let string = (code as NSString)
        let colored = runs.filter { $0.brush.color != nil }.map { string.substring(with: $0.range) }
        XCTAssertTrue(colored.contains("\"Привет 👋\""), "\(colored)")
        XCTAssertTrue(colored.contains("// коммент"), "\(colored)")
        XCTAssertTrue(colored.contains("let"), "\(colored)")
    }

    /// The colour tables and brush rules are the old engine's (Syntaxer.mm@telenok-main).
    func testPaletteMatchesTheOldTables() {
        XCTAssertEqual(TlkSyntaxPalette.light.count, 27)
        XCTAssertEqual(TlkSyntaxPalette.dark.count, 27)
        XCTAssertEqual(TlkSyntaxPalette.light["comment"], 0x708090)
        XCTAssertEqual(TlkSyntaxPalette.light["keyword"], 0x0077AA)
        XCTAssertEqual(TlkSyntaxPalette.light["class-name"], 0xDD4A68)
        XCTAssertEqual(TlkSyntaxPalette.light["operator"], 0x9AAE6C)
        XCTAssertEqual(TlkSyntaxPalette.dark["string"], 0x7ec699)
        XCTAssertEqual(TlkSyntaxPalette.dark["tag"], 0xe2777a)
        XCTAssertEqual(TlkSyntaxPalette.dark["inserted"], 0x669900)
        XCTAssertEqual(Set(TlkSyntaxPalette.light.keys), Set(TlkSyntaxPalette.dark.keys))

        let keyword = TlkSyntaxPalette.brush(alias: "", type: "keyword", dark: false, previous: nil)
        XCTAssertEqual(keyword, .init(color: 0x0077AA, face: .regular))
        // The alias wins over the type.
        XCTAssertEqual(TlkSyntaxPalette.brush(alias: "string", type: "keyword", dark: true, previous: nil).color, 0x7ec699)
        // An unknown nested token keeps the enclosing colour and face.
        let bold = TlkSyntaxPalette.brush(alias: "", type: "bold", dark: false, previous: nil)
        XCTAssertEqual(bold, .init(color: nil, face: .medium))
        XCTAssertEqual(TlkSyntaxPalette.brush(alias: "", type: "italic", dark: false, previous: keyword), .init(color: 0x0077AA, face: .regular))
        XCTAssertEqual(TlkSyntaxPalette.brush(alias: "", type: "italic", dark: false, previous: nil).face, .italic)
    }

    func testTranslatorKeepsJavaScriptMeaning() throws {
        func matches(_ js: String, _ text: String, multiline: Bool = false) -> Bool {
            let regex = try? NSRegularExpression(pattern: TlkSyntaxRegexTranslator.icuPattern(js, multiline: multiline), options: multiline ? [.anchorsMatchLines] : [])
            return regex?.firstMatch(in: text, range: NSRange(location: 0, length: (text as NSString).length)) != nil
        }
        XCTAssertTrue(matches("[[\\]]", "["))
        XCTAssertTrue(matches("[^[\\]]", "a"))
        XCTAssertFalse(matches("[]", "a"))
        XCTAssertTrue(matches("[^]", "\n"))
        XCTAssertTrue(matches("a{", "a{"))
        XCTAssertTrue(matches("a{2}", "aa"))
        XCTAssertFalse(matches("^a$", "a\n"))
        XCTAssertTrue(matches("^a$", "a\nb", multiline: true))
        XCTAssertFalse(matches("^\\w$", "я"))
        XCTAssertFalse(matches("^\\d$", "٣"))
        XCTAssertTrue(matches("^\\s$", "\u{0B}"))
        XCTAssertTrue(matches("^[\\s]$", "\u{0B}"))
        XCTAssertTrue(matches("^\\v$", "\u{0B}"))
        XCTAssertFalse(matches("^.$", "\u{0C}"))
        XCTAssertTrue(matches("^.$", "\u{0B}"))
        XCTAssertTrue(matches("^[&&]$", "&"))
        XCTAssertTrue(matches("^[a-]$", "-"))
        XCTAssertTrue(matches("^[:a]$", ":"))
        XCTAssertTrue(matches("^\\x41\\u0042$", "AB"))
        XCTAssertTrue(matches("^[\\x41-\\x43]$", "B"))
        XCTAssertTrue(matches("^(a)\\1$", "aa"))
        XCTAssertTrue(matches("^\\/\\p$", "/p"))
        XCTAssertTrue(matches("^[\\b]$", "\u{08}"))
    }
}
