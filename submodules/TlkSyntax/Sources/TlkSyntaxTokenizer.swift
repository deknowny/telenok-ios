import Foundation

/// A highlighted piece of code: plain text, or a Prism token (type, alias) with its own pieces inside.
/// Ranges are UTF-16 offsets into the highlighted string.
public enum TlkSyntaxNode: Equatable, Sendable {
    case text(NSRange)
    case token(type: String, alias: String, children: [TlkSyntaxNode])
}

/// Prism's tokenizer (`matchGrammar`), as the old engine ran it: third-party/libprisma/Sources/
/// SyntaxHighlighter.cpp@telenok-main. Same order of grammar tokens and patterns, same greedy rematching,
/// same recursion cap.
public final class TlkSyntaxHighlighter: @unchecked Sendable {
    /// Upper bound on grammar recursion. Some Prism grammars have token cycles (brightscript's
    /// directive-statement ↔ expression) that otherwise recurse until the stack runs out; at the cap the
    /// deepest match stays plain text. The old engine's kMaxTokenizeDepth.
    public static let maxTokenizeDepth = 128

    public let languages: TlkSyntaxLanguages

    public init(languages: TlkSyntaxLanguages) {
        self.languages = languages
    }

    /// The token tree of `text` in `language` (an exact, lowercase key); one plain piece for an unknown language.
    public func tokenize(_ text: String, language: String) -> [TlkSyntaxNode] {
        let string = text as NSString
        guard let grammar = self.languages.grammar(language: language) else {
            return [.text(NSRange(location: 0, length: string.length))]
        }
        let pool = Pool()
        let list = self.tokenize(string, base: 0, length: string.length, grammar: grammar, depth: 0, pool: pool)
        return pool.nodes(of: list)
    }

    private func tokenize(_ text: NSString, base: Int, length: Int, grammar: Int, depth: Int, pool: Pool) -> Int {
        let list = pool.newList(start: base, length: length)
        if depth <= TlkSyntaxHighlighter.maxTokenizeDepth {
            self.matchGrammar(text, base: base, length: length, list: list, grammar: grammar, startNode: list, startPos: 0, rematch: nil, depth: depth, pool: pool)
        }
        return list
    }

    private final class Rematch {
        let token: String
        var reach: Int
        let j: Int

        init(token: String, reach: Int, j: Int) {
            self.token = token
            self.reach = reach
            self.j = j
        }
    }

    // Positions are relative to the text being tokenized (`base` in the string), as in the old engine.
    private func matchGrammar(_ text: NSString, base: Int, length textLength: Int, list head: Int, grammar grammarIndex: Int, startNode: Int, startPos: Int, rematch: Rematch?, depth: Int, pool: Pool) {
        let grammar = self.languages.grammars[grammarIndex]
        for token in grammar.tokens {
            for (x, patternIndex) in token.patterns.enumerated() {
                if let rematch, rematch.j == x, rematch.token == token.name {
                    return
                }
                let pattern = self.languages.patterns[patternIndex]
                let greedy = pattern.greedy

                var pos = startPos
                var currentNode = pool.next[startNode]
                while currentNode != head {
                    defer {
                        pos += pool.length[currentNode]
                        currentNode = pool.next[currentNode]
                    }
                    if let rematch, pos >= rematch.reach {
                        break
                    }
                    if pool.count[head] > textLength {
                        // Something went terribly wrong.
                        return
                    }
                    if pool.isSyntax[currentNode] {
                        continue
                    }

                    var strStart = pool.start[currentNode] - base
                    var strLength = pool.length[currentNode]
                    var removeCount = 1
                    var matchIndex: Int
                    var matchLength: Int

                    if greedy {
                        guard let found = pattern.match(in: text, range: NSRange(location: base + pos, length: textLength - pos)) else {
                            break
                        }
                        matchIndex = found.location - base
                        matchLength = found.length
                        if matchIndex >= textLength {
                            break
                        }
                        let from = matchIndex
                        let to = matchIndex + matchLength
                        var p = pos

                        // The node that contains the match.
                        p += pool.length[currentNode]
                        while from >= p {
                            currentNode = pool.next[currentNode]
                            p += pool.length[currentNode]
                        }
                        p -= pool.length[currentNode]
                        pos = p

                        // The match starts inside another token: invalid.
                        if pool.isSyntax[currentNode] {
                            continue
                        }

                        // The last node the match touches.
                        var k = currentNode
                        while k != head && (p < to || !pool.isSyntax[k]) {
                            removeCount += 1
                            p += pool.length[k]
                            k = pool.next[k]
                        }
                        removeCount -= 1

                        strStart = pos
                        strLength = p - pos
                        matchIndex -= pos
                    } else {
                        guard let found = pattern.match(in: text, range: NSRange(location: base + strStart, length: strLength)) else {
                            continue
                        }
                        matchIndex = found.location - base - strStart
                        matchLength = found.length
                    }

                    let from = matchIndex
                    let beforeLength = from
                    let afterStart = strStart + from + matchLength
                    let afterLength = strLength - from - matchLength

                    let reach = pos + strLength
                    if let rematch, reach > rematch.reach {
                        rematch.reach = reach
                    }

                    var removeFrom = pool.prev[currentNode]
                    if beforeLength > 0 {
                        removeFrom = pool.addText(after: removeFrom, list: head, start: base + strStart, length: beforeLength)
                        pos += beforeLength
                    }

                    pool.removeRange(after: removeFrom, count: removeCount, list: head)

                    let matchStart = base + strStart + from
                    let children: Int
                    if let inside = pattern.inside {
                        children = self.tokenize(text, base: matchStart, length: matchLength, grammar: inside, depth: depth + 1, pool: pool)
                    } else {
                        children = pool.newList(start: matchStart, length: matchLength)
                    }

                    currentNode = pool.addSyntax(after: removeFrom, list: head, type: token.name, alias: pattern.alias, children: children, length: matchLength)

                    if afterLength > 0 {
                        _ = pool.addText(after: currentNode, list: head, start: base + afterStart, length: afterLength)
                    }

                    if removeCount > 1 {
                        // At least one token was removed (only a greedy pattern does that): rematch.
                        let nested = Rematch(token: token.name, reach: reach, j: x)
                        self.matchGrammar(text, base: base, length: textLength, list: head, grammar: grammarIndex, startNode: pool.prev[currentNode], startPos: pos, rematch: nested, depth: depth, pool: pool)
                        if let rematch, nested.reach > rematch.reach {
                            rematch.reach = nested.reach
                        }
                    }
                }
            }
        }
    }

    /// The old engine's linked TokenList, as index arrays: a list is a circular chain through a head node
    /// (a head counts as a token, of length 0, as the C++ base node did).
    private final class Pool {
        var prev: [Int] = []
        var next: [Int] = []
        var isSyntax: [Bool] = []
        var start: [Int] = []
        var length: [Int] = []
        var type: [String] = []
        var alias: [String] = []
        var children: [Int] = []
        /// For a head: the number of nodes in its list (the C++ TokenList::length, head included).
        var count: [Int] = []

        private func append(isSyntax: Bool, start: Int, length: Int, type: String = "", alias: String = "", children: Int = -1) -> Int {
            let index = self.prev.count
            self.prev.append(index)
            self.next.append(index)
            self.isSyntax.append(isSyntax)
            self.start.append(start)
            self.length.append(length)
            self.type.append(type)
            self.alias.append(alias)
            self.children.append(children)
            self.count.append(0)
            return index
        }

        func newList(start: Int, length: Int) -> Int {
            let head = self.append(isSyntax: true, start: start, length: 0)
            let text = self.append(isSyntax: false, start: start, length: length)
            self.link(text, after: head)
            self.count[head] = 1
            return head
        }

        private func link(_ node: Int, after previous: Int) {
            let following = self.next[previous]
            self.prev[node] = previous
            self.next[node] = following
            self.next[previous] = node
            self.prev[following] = node
        }

        func addText(after node: Int, list: Int, start: Int, length: Int) -> Int {
            let index = self.append(isSyntax: false, start: start, length: length)
            self.link(index, after: node)
            self.count[list] += 1
            return index
        }

        func addSyntax(after node: Int, list: Int, type: String, alias: String, children: Int, length: Int) -> Int {
            let index = self.append(isSyntax: true, start: 0, length: length, type: type, alias: alias, children: children)
            self.link(index, after: node)
            self.count[list] += 1
            return index
        }

        func removeRange(after node: Int, count: Int, list: Int) {
            var item = self.next[node]
            var removed = 0
            while removed < count && item != list {
                self.next[node] = self.next[item]
                self.prev[self.next[node]] = node
                item = self.next[node]
                self.count[list] -= 1
                removed += 1
            }
        }

        func nodes(of list: Int) -> [TlkSyntaxNode] {
            var result: [TlkSyntaxNode] = []
            var node = self.next[list]
            while node != list {
                if self.isSyntax[node] {
                    result.append(.token(type: self.type[node], alias: self.alias[node], children: self.nodes(of: self.children[node])))
                } else {
                    result.append(.text(NSRange(location: self.start[node], length: self.length[node])))
                }
                node = self.next[node]
            }
            return result
        }
    }
}
