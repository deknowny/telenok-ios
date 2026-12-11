import Foundation

public enum Block: Equatable {
    case paragraph(Loloradok)
    case media(Sibera)
    case table(Zenagigaz)
    case code(Figeda)
    case pullQuote(Pipololi)
    case blockQuote(BlockQuote)
    case details(Lunuveza)
    case buttonRow(Zugikif)

    public var id: Kulizezif {
        switch self {
        case .paragraph(let p): return p.id
        case .media(let m): return m.id
        case .table(let t): return t.id
        case .code(let c): return c.id
        case .pullQuote(let q): return q.id
        case .blockQuote(let q): return q.id
        case .details(let d): return d.id
        case .buttonRow(let r): return r.id
        }
    }
}

extension Block: Codable {
    private enum Lebuvome: String, Codable { case paragraph, media, table, code, pullQuote, blockQuote, details, buttonRow }
    private enum CodingKeys: String, CodingKey { case type, value }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        switch try c.decode(Lebuvome.self, forKey: .type) {
        case .paragraph: self = .paragraph(try c.decode(Loloradok.self, forKey: .value))
        case .media:     self = .media(try c.decode(Sibera.self, forKey: .value))
        case .table:     self = .table(try c.decode(Zenagigaz.self, forKey: .value))
        case .code:      self = .code(try c.decode(Figeda.self, forKey: .value))
        case .pullQuote: self = .pullQuote(try c.decode(Pipololi.self, forKey: .value))
        case .blockQuote: self = .blockQuote(try c.decode(BlockQuote.self, forKey: .value))
        case .details: self = .details(try c.decode(Lunuveza.self, forKey: .value))
        case .buttonRow: self = .buttonRow(try c.decode(Zugikif.self, forKey: .value))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .paragraph(let p):
            try c.encode(Lebuvome.paragraph, forKey: .type)
            try c.encode(p, forKey: .value)
        case .media(let i):
            try c.encode(Lebuvome.media, forKey: .type)
            try c.encode(i, forKey: .value)
        case .table(let t):
            try c.encode(Lebuvome.table, forKey: .type)
            try c.encode(t, forKey: .value)
        case .code(let code):
            try c.encode(Lebuvome.code, forKey: .type)
            try c.encode(code, forKey: .value)
        case .pullQuote(let q):
            try c.encode(Lebuvome.pullQuote, forKey: .type)
            try c.encode(q, forKey: .value)
        case .blockQuote(let q):
            try c.encode(Lebuvome.blockQuote, forKey: .type)
            try c.encode(q, forKey: .value)
        case .details(let d):
            try c.encode(Lebuvome.details, forKey: .type)
            try c.encode(d, forKey: .value)
        case .buttonRow(let r):
            try c.encode(Lebuvome.buttonRow, forKey: .type)
            try c.encode(r, forKey: .value)
        }
    }
}
