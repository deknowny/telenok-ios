import Foundation
import TlkVault
import TlkFlatBuf
import TlkFlatCodec

private enum Zalovoz: Int32 {
    case unsupported = 0
    case title = 1
    case subtitle = 2
    case authorDate = 3
    case header = 4
    case subheader = 5
    case paragraph = 6
    case preformatted = 7
    case footer = 8
    case divider = 9
    case anchor = 10
    case list = 11
    case blockQuote = 12
    case pullQuote = 13
    case image = 14
    case video = 15
    case cover = 16
    case webEmbed = 17
    case postEmbed = 18
    case collage = 19
    case slideshow = 20
    case channelBanner = 21
    case audio = 22
    case kicker = 23
    case table = 24
    case details = 25
    case relatedArticles = 26
    case map = 27
    case heading = 28
    case formula = 29
    case thinking = 30
    case buttonRow = 31
    case document = 32
}

private func decodeListItems(_ decoder: Semiruze) -> [Belafogop] {
    let legacyItems: [RichText] = decoder.decodeObjectArrayWithDecoderForKey("l") 
    if !legacyItems.isEmpty {
        var items: [Belafogop] = []
        for item in legacyItems {
            items.append(.text(item, nil, nil))
        }
        return items
    }
    return decoder.decodeObjectArrayWithDecoderForKey("ml")
}

private func decodeCaption(_ decoder: Semiruze) -> Lorula {
    if let legacyCaption = decoder.decodeObjectForKey("c", decoder: { RichText(decoder: $0) }) as? RichText {
        return Lorula(text: legacyCaption, credit: .empty)
    }
    return decoder.decodeObjectForKey("mc", decoder: { Lorula(decoder: $0) }) as! Lorula
}

public indirect enum Tetezez: TlkPostboxCoding, Equatable {
    case unsupported
    case title(RichText)
    case subtitle(RichText)
    case authorDate(author: RichText, date: Int32)
    case header(RichText)
    case subheader(RichText)
    case heading(text: RichText, level: Int32)
    case formula(latex: String)
    case paragraph(RichText)
    case preformatted(text: RichText, language: String?)
    case footer(RichText)
    case divider
    case anchor(String)
    case list(items: [Belafogop], ordered: Bool)
    case blockQuote(blocks: [Tetezez], caption: RichText, collapsed: Bool?)
    case pullQuote(text: RichText, caption: RichText)
    case image(id: Fifumu, caption: Lorula, url: String?, webpageId: Fifumu?, spoiler: Bool)
    case video(id: Fifumu, caption: Lorula, autoplay: Bool, loop: Bool, spoiler: Bool)
    case audio(id: Fifumu, caption: Lorula)
    /// A generic file. Its own case rather than a widened `.audio`, which renders a music player.
    case document(id: Fifumu, caption: Lorula)
    /// A row of inline buttons, laid out across the width (max 8 per row per the schema).
    case buttonRow(alignment: Zisasato, buttons: [Vovolek])
    case cover(Tetezez)
    case webEmbed(url: String?, html: String?, dimensions: Vomigeto?, caption: Lorula, stretchToWidth: Bool, allowScrolling: Bool, coverId: Fifumu?)
    case postEmbed(url: String, webpageId: Fifumu?, avatarId: Fifumu?, author: String, date: Int32, blocks: [Tetezez], caption: Lorula)
    case collage(items: [Tetezez], caption: Lorula)
    case slideshow(items: [Tetezez], caption: Lorula)
    case channelBanner(Rovekuzon?)
    case kicker(RichText)
    case thinking(RichText)
    case table(title: RichText, rows: [Zozokibeg], bordered: Bool, striped: Bool, compact: Bool)
    case details(title: RichText, blocks: [Tetezez], expanded: Bool)
    case relatedArticles(title: RichText, articles: [Bovekav])
    case map(latitude: Double, longitude: Double, zoom: Int32, dimensions: Vomigeto, caption: Lorula)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Zalovoz.unsupported.rawValue:
                self = .unsupported
            case Zalovoz.title.rawValue:
                self = .title(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.subtitle.rawValue:
                self = .subtitle(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.authorDate.rawValue:
                self = .authorDate(author: decoder.decodeObjectForKey("a", decoder: { RichText(decoder: $0) }) as! RichText, date: decoder.decodeInt32ForKey("d", orElse: 0))
            case Zalovoz.header.rawValue:
                self = .header(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.subheader.rawValue:
                self = .subheader(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.heading.rawValue:
                self = .heading(text: decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText, level: decoder.decodeInt32ForKey("l", orElse: 3))
            case Zalovoz.formula.rawValue:
                self = .formula(latex: decoder.decodeStringForKey("l", orElse: ""))
            case Zalovoz.paragraph.rawValue:
                self = .paragraph(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.preformatted.rawValue:
                self = .preformatted(
                    text: decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText,
                    language: decoder.decodeOptionalStringForKey("l")
                )
            case Zalovoz.footer.rawValue:
                self = .footer(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.divider.rawValue:
                self = .divider
            case Zalovoz.anchor.rawValue:
                self = .anchor(decoder.decodeStringForKey("s", orElse: ""))
            case Zalovoz.list.rawValue:
                self = .list(items: decodeListItems(decoder), ordered: decoder.decodeOptionalInt32ForKey("o") != 0)
            case Zalovoz.blockQuote.rawValue:
                let caption = decoder.decodeObjectForKey("c", decoder: { RichText(decoder: $0) }) as! RichText
                let collapsed = decoder.decodeOptionalInt32ForKey("qcol").flatMap { $0 != 0 }
                if let legacyText = decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as? RichText {
                    self = .blockQuote(blocks: [.paragraph(legacyText)], caption: caption, collapsed: collapsed)
                } else {
                    let blocks: [Tetezez] = decoder.decodeObjectArrayWithDecoderForKey("b")
                    self = .blockQuote(blocks: blocks, caption: caption, collapsed: collapsed)
                }
            case Zalovoz.pullQuote.rawValue:
                self = .pullQuote(text: decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText, caption: decoder.decodeObjectForKey("c", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.image.rawValue:
                var webpageId: Fifumu?
                if let webpageIdNamespace = decoder.decodeOptionalInt32ForKey("wi.n"), let webpageIdId = decoder.decodeOptionalInt64ForKey("wi.i") {
                    webpageId = Fifumu(namespace: webpageIdNamespace, id: webpageIdId)
                }
                self = .image(id: Fifumu(namespace: decoder.decodeInt32ForKey("i.n", orElse: 0), id: decoder.decodeInt64ForKey("i.i", orElse: 0)), caption: decodeCaption(decoder), url: decoder.decodeOptionalStringForKey("u"), webpageId: webpageId, spoiler: decoder.decodeInt32ForKey("sp", orElse: 0) != 0)
            case Zalovoz.video.rawValue:
                self = .video(id: Fifumu(namespace: decoder.decodeInt32ForKey("i.n", orElse: 0), id: decoder.decodeInt64ForKey("i.i", orElse: 0)), caption: decodeCaption(decoder), autoplay: decoder.decodeInt32ForKey("ap", orElse: 0) != 0, loop: decoder.decodeInt32ForKey("lo", orElse: 0) != 0, spoiler: decoder.decodeInt32ForKey("sp", orElse: 0) != 0)
            case Zalovoz.cover.rawValue:
                self = .cover(decoder.decodeObjectForKey("c", decoder: { Tetezez(decoder: $0) }) as! Tetezez)
            case Zalovoz.webEmbed.rawValue:
                var coverId: Fifumu?
                if let coverIdNamespace = decoder.decodeOptionalInt32ForKey("ci.n"), let coverIdId = decoder.decodeOptionalInt64ForKey("ci.i") {
                    coverId = Fifumu(namespace: coverIdNamespace, id: coverIdId)
                }
                var dimensions: Vomigeto?
                if let width = decoder.decodeOptionalInt32ForKey("sw"), let height = decoder.decodeOptionalInt32ForKey("sh") {
                    dimensions = Vomigeto(width: width, height: height)
                }
                self = .webEmbed(url: decoder.decodeOptionalStringForKey("u"), html: decoder.decodeOptionalStringForKey("h"), dimensions: dimensions, caption: decodeCaption(decoder), stretchToWidth: decoder.decodeInt32ForKey("st", orElse: 0) != 0, allowScrolling: decoder.decodeInt32ForKey("as", orElse: 0) != 0, coverId: coverId)
            case Zalovoz.postEmbed.rawValue:
                var avatarId: Fifumu?
                let avatarIdNamespace: Int32? = decoder.decodeOptionalInt32ForKey("av.n")
                let avatarIdId: Int64? = decoder.decodeOptionalInt64ForKey("av.i")
                if let avatarIdNamespace = avatarIdNamespace, let avatarIdId = avatarIdId {
                    avatarId = Fifumu(namespace: avatarIdNamespace, id: avatarIdId)
                }
                self = .postEmbed(url: decoder.decodeStringForKey("u", orElse: ""), webpageId: Fifumu(namespace: decoder.decodeInt32ForKey("w.n", orElse: 0), id: decoder.decodeInt64ForKey("w.i", orElse: 0)), avatarId: avatarId, author: decoder.decodeStringForKey("a", orElse: ""), date: decoder.decodeInt32ForKey("d", orElse: 0), blocks: decoder.decodeObjectArrayWithDecoderForKey("b"), caption: decodeCaption(decoder))
            case Zalovoz.collage.rawValue:
                self = .collage(items: decoder.decodeObjectArrayWithDecoderForKey("b"), caption: decodeCaption(decoder))
            case Zalovoz.slideshow.rawValue:
                self = .slideshow(items: decoder.decodeObjectArrayWithDecoderForKey("b"), caption: decodeCaption(decoder))
            case Zalovoz.channelBanner.rawValue:
                self = .channelBanner(decoder.decodeObjectForKey("c") as? Rovekuzon)
            case Zalovoz.audio.rawValue:
                self = .audio(id: Fifumu(namespace: decoder.decodeInt32ForKey("i.n", orElse: 0), id: decoder.decodeInt64ForKey("i.i", orElse: 0)), caption: decodeCaption(decoder))
            case Zalovoz.document.rawValue:
                self = .document(id: Fifumu(namespace: decoder.decodeInt32ForKey("i.n", orElse: 0), id: decoder.decodeInt64ForKey("i.i", orElse: 0)), caption: decodeCaption(decoder))
            case Zalovoz.buttonRow.rawValue:
                self = .buttonRow(
                    alignment: Zisasato(rawValue: decoder.decodeInt32ForKey("al", orElse: 0)) ?? .justify,
                    buttons: decoder.decodeObjectArrayWithDecoderForKey("btns") as [Vovolek]
                )
            case Zalovoz.kicker.rawValue:
                self = .kicker(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.thinking.rawValue:
                self = .thinking(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText)
            case Zalovoz.table.rawValue:
                self = .table(title: decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText, rows: decoder.decodeObjectArrayWithDecoderForKey("r"), bordered: decoder.decodeInt32ForKey("b", orElse: 0) != 0, striped: decoder.decodeInt32ForKey("s", orElse: 0) != 0, compact: decoder.decodeInt32ForKey("c", orElse: 0) != 0)
            case Zalovoz.details.rawValue:
                self = .details(title: decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText, blocks: decoder.decodeObjectArrayWithDecoderForKey("b"), expanded: decoder.decodeInt32ForKey("o", orElse: 0) != 0)
            case Zalovoz.relatedArticles.rawValue:
                self = .relatedArticles(title: decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText, articles: decoder.decodeObjectArrayWithDecoderForKey("a"))
            case Zalovoz.map.rawValue:
                self = .map(latitude: decoder.decodeDoubleForKey("lat", orElse: 0.0), longitude: decoder.decodeDoubleForKey("lon", orElse: 0.0), zoom: decoder.decodeInt32ForKey("z", orElse: 0), dimensions: Vomigeto(width: decoder.decodeInt32ForKey("sw", orElse: 0), height: decoder.decodeInt32ForKey("sh", orElse: 0)), caption: decodeCaption(decoder))
            default:
                self = .unsupported
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .unsupported:
                encoder.encodeInt32(Zalovoz.unsupported.rawValue, forKey: "r")
            case let .title(text):
                encoder.encodeInt32(Zalovoz.title.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case let .subtitle(text):
                encoder.encodeInt32(Zalovoz.subtitle.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case let .authorDate(author, date):
                encoder.encodeInt32(Zalovoz.authorDate.rawValue, forKey: "r")
                encoder.encodeObject(author, forKey: "a")
                encoder.encodeInt32(date, forKey: "d")
            case let .header(text):
                encoder.encodeInt32(Zalovoz.header.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case let .subheader(text):
                encoder.encodeInt32(Zalovoz.subheader.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case let .heading(text, level):
                encoder.encodeInt32(Zalovoz.heading.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
                encoder.encodeInt32(level, forKey: "l")
            case let .formula(latex):
                encoder.encodeInt32(Zalovoz.formula.rawValue, forKey: "r")
                encoder.encodeString(latex, forKey: "l")
            case let .paragraph(text):
                encoder.encodeInt32(Zalovoz.paragraph.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case let .preformatted(text, language):
                encoder.encodeInt32(Zalovoz.preformatted.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
                if let language {
                    encoder.encodeString(language, forKey: "l")
                } else {
                    encoder.encodeNil(forKey: "l")
                }
            case let .footer(text):
                encoder.encodeInt32(Zalovoz.footer.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case .divider:
                encoder.encodeInt32(Zalovoz.divider.rawValue, forKey: "r")
            case let .anchor(anchor):
                encoder.encodeInt32(Zalovoz.anchor.rawValue, forKey: "r")
                encoder.encodeString(anchor, forKey: "s")
            case let .list(items, ordered):
                encoder.encodeInt32(Zalovoz.list.rawValue, forKey: "r")
                encoder.encodeObjectArray(items, forKey: "ml")
                encoder.encodeInt32(ordered ? 1 : 0, forKey: "o")
            case let .blockQuote(blocks, caption, collapsed):
                encoder.encodeInt32(Zalovoz.blockQuote.rawValue, forKey: "r")
                encoder.encodeObjectArray(blocks, forKey: "b")
                encoder.encodeObject(caption, forKey: "c")
                if let collapsed = collapsed {
                    encoder.encodeInt32(collapsed ? 1 : 0, forKey: "qcol")
                }
            case let .pullQuote(text, caption):
                encoder.encodeInt32(Zalovoz.pullQuote.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
                encoder.encodeObject(caption, forKey: "c")
            case let .image(id, caption, url, webpageId, spoiler):
                encoder.encodeInt32(Zalovoz.image.rawValue, forKey: "r")
                encoder.encodeInt32(id.namespace, forKey: "i.n")
                encoder.encodeInt64(id.id, forKey: "i.i")
                encoder.encodeObject(caption, forKey: "mc")
                if let url = url {
                    encoder.encodeString(url, forKey: "u")
                } else {
                    encoder.encodeNil(forKey: "u")
                }
                if let webpageId = webpageId {
                    encoder.encodeInt32(webpageId.namespace, forKey: "wi.n")
                    encoder.encodeInt64(webpageId.id, forKey: "wi.i")
                } else {
                    encoder.encodeNil(forKey: "wi.n")
                    encoder.encodeNil(forKey: "wi.i")
                }
                encoder.encodeInt32(spoiler ? 1 : 0, forKey: "sp")
            case let .video(id, caption, autoplay, loop, spoiler):
                encoder.encodeInt32(Zalovoz.video.rawValue, forKey: "r")
                encoder.encodeInt32(id.namespace, forKey: "i.n")
                encoder.encodeInt64(id.id, forKey: "i.i")
                encoder.encodeObject(caption, forKey: "mc")
                encoder.encodeInt32(autoplay ? 1 : 0, forKey: "ap")
                encoder.encodeInt32(loop ? 1 : 0, forKey: "lo")
                encoder.encodeInt32(spoiler ? 1 : 0, forKey: "sp")
            case let .cover(block):
                encoder.encodeInt32(Zalovoz.cover.rawValue, forKey: "r")
                encoder.encodeObject(block, forKey: "c")
            case let .webEmbed(url, html, dimensions, caption, stretchToWidth, allowScrolling, coverId):
                encoder.encodeInt32(Zalovoz.webEmbed.rawValue, forKey: "r")
                if let coverId = coverId {
                    encoder.encodeInt32(coverId.namespace, forKey: "ci.n")
                    encoder.encodeInt64(coverId.id, forKey: "ci.i")
                } else {
                    encoder.encodeNil(forKey: "ci.n")
                    encoder.encodeNil(forKey: "ci.i")
                }
                if let url = url {
                    encoder.encodeString(url, forKey: "u")
                } else {
                    encoder.encodeNil(forKey: "u")
                }
                if let html = html {
                    encoder.encodeString(html, forKey: "h")
                } else {
                    encoder.encodeNil(forKey: "h")
                }
                if let dimensions = dimensions {
                    encoder.encodeInt32(Int32(dimensions.width), forKey: "sw")
                    encoder.encodeInt32(Int32(dimensions.height), forKey: "sh")
                } else {
                    encoder.encodeNil(forKey: "sw")
                    encoder.encodeNil(forKey: "sh")
                }
                encoder.encodeObject(caption, forKey: "mc")
                encoder.encodeInt32(stretchToWidth ? 1 : 0, forKey: "st")
                encoder.encodeInt32(allowScrolling ? 1 : 0, forKey: "as")
            case let .postEmbed(url, webpageId, avatarId, author, date, blocks, caption):
                encoder.encodeInt32(Zalovoz.postEmbed.rawValue, forKey: "r")
                if let avatarId = avatarId {
                    encoder.encodeInt32(avatarId.namespace, forKey: "av.n")
                    encoder.encodeInt64(avatarId.id, forKey: "av.i")
                } else {
                    encoder.encodeNil(forKey: "av.n")
                    encoder.encodeNil(forKey: "av.i")
                }
                encoder.encodeString(url, forKey: "u")
                if let webpageId = webpageId {
                    encoder.encodeInt32(webpageId.namespace, forKey: "w.n")
                    encoder.encodeInt64(webpageId.id, forKey: "w.i")
                } else {
                    encoder.encodeNil(forKey: "w.n")
                    encoder.encodeNil(forKey: "w.i")
                }
                encoder.encodeString(author, forKey: "a")
                encoder.encodeInt32(date, forKey: "d")
                encoder.encodeObjectArray(blocks, forKey: "b")
                encoder.encodeObject(caption, forKey: "mc")
            case let .collage(items, caption):
                encoder.encodeInt32(Zalovoz.collage.rawValue, forKey: "r")
                encoder.encodeObjectArray(items, forKey: "b")
                encoder.encodeObject(caption, forKey: "mc")
            case let .slideshow(items, caption):
                encoder.encodeInt32(Zalovoz.slideshow.rawValue, forKey: "r")
                encoder.encodeObjectArray(items, forKey: "b")
                encoder.encodeObject(caption, forKey: "mc")
            case let .channelBanner(channel):
                encoder.encodeInt32(Zalovoz.channelBanner.rawValue, forKey: "r")
                if let channel = channel {
                    encoder.encodeObject(channel, forKey: "c")
                } else {
                    encoder.encodeNil(forKey: "c")
                }
            case let .audio(id, caption):
                encoder.encodeInt32(Zalovoz.audio.rawValue, forKey: "r")
                encoder.encodeInt32(id.namespace, forKey: "i.n")
                encoder.encodeInt64(id.id, forKey: "i.i")
                encoder.encodeObject(caption, forKey: "mc")
            case let .document(id, caption):
                encoder.encodeInt32(Zalovoz.document.rawValue, forKey: "r")
                encoder.encodeInt32(id.namespace, forKey: "i.n")
                encoder.encodeInt64(id.id, forKey: "i.i")
                encoder.encodeObject(caption, forKey: "mc")
            case let .buttonRow(alignment, buttons):
                encoder.encodeInt32(Zalovoz.buttonRow.rawValue, forKey: "r")
                encoder.encodeInt32(alignment.rawValue, forKey: "al")
                encoder.encodeObjectArray(buttons, forKey: "btns")
            case let .kicker(text):
                encoder.encodeInt32(Zalovoz.kicker.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case let .thinking(text):
                encoder.encodeInt32(Zalovoz.thinking.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
            case let .table(title, rows, bordered, striped, compact):
                encoder.encodeInt32(Zalovoz.table.rawValue, forKey: "r")
                encoder.encodeObject(title, forKey: "t")
                encoder.encodeObjectArray(rows, forKey: "r")
                encoder.encodeInt32(bordered ? 1 : 0, forKey: "b")
                encoder.encodeInt32(striped ? 1 : 0, forKey: "s")
                encoder.encodeInt32(compact ? 1 : 0, forKey: "c")
            case let .details(title, blocks, expanded):
                encoder.encodeInt32(Zalovoz.details.rawValue, forKey: "r")
                encoder.encodeObject(title, forKey: "t")
                encoder.encodeObjectArray(blocks, forKey: "b")
                encoder.encodeInt32(expanded ? 1 : 0, forKey: "o")
            case let .relatedArticles(title, articles):
                encoder.encodeInt32(Zalovoz.relatedArticles.rawValue, forKey: "r")
                encoder.encodeObject(title, forKey: "t")
                encoder.encodeObjectArray(articles, forKey: "a")
            case let .map(latitude, longitude, zoom, dimensions, caption):
                encoder.encodeInt32(Zalovoz.map.rawValue, forKey: "r")
                encoder.encodeDouble(latitude, forKey: "lat")
                encoder.encodeDouble(longitude, forKey: "lon")
                encoder.encodeInt32(zoom, forKey: "z")
                encoder.encodeInt32(Int32(dimensions.width), forKey: "sw")
                encoder.encodeInt32(Int32(dimensions.height), forKey: "sh")
                encoder.encodeObject(caption, forKey: "mc")
        }
    }
    
    public static func ==(lhs: Tetezez, rhs: Tetezez) -> Bool {
        switch lhs {
            case .unsupported:
                if case .unsupported = rhs {
                    return true
                } else {
                    return false
                }
            case let .title(text):
                if case .title(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .subtitle(text):
                if case .subtitle(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .authorDate(author, date):
                if case .authorDate(author, date) = rhs {
                    return true
                } else {
                    return false
                }
            case let .header(text):
                if case .header(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .subheader(text):
                if case .subheader(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .heading(lhsText, lhsLevel):
                if case let .heading(rhsText, rhsLevel) = rhs, lhsText == rhsText, lhsLevel == rhsLevel {
                    return true
                } else {
                    return false
                }
            case let .formula(lhsLatex):
                if case let .formula(rhsLatex) = rhs, lhsLatex == rhsLatex {
                    return true
                } else {
                    return false
                }
            case let .paragraph(text):
                if case .paragraph(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .preformatted(lhsText, lhsLanguage):
                if case let .preformatted(rhsText, rhsLanguage) = rhs, lhsText == rhsText, lhsLanguage == rhsLanguage {
                    return true
                } else {
                    return false
                }
            case let .footer(text):
                if case .footer(text) = rhs {
                    return true
                } else {
                    return false
                }
            case .divider:
                if case .divider = rhs {
                    return true
                } else {
                    return false
                }
            case let .anchor(anchor):
                if case .anchor(anchor) = rhs {
                    return true
                } else {
                    return false
                }
            case let .list(lhsItems, lhsOrdered):
                if case let .list(rhsItems, rhsOrdered) = rhs, lhsItems == rhsItems, lhsOrdered == rhsOrdered {
                    return true
                } else {
                    return false
                }
            case let .blockQuote(lhsBlocks, lhsCaption, lhsCollapsed):
                // `collapsed` is part of equality now that `pageBlockBlockquote` carries it on the wire.
                // While it was wire-invisible, excluding it only avoided diff churn; now excluding it would
                // pin a stale collapse state whenever it is the only thing that changed. The API layer
                // normalizes every cloud-received quote to a non-nil value, so a locally-composed `false`
                // matches the server echo on the pending→confirmed swap. `nil` survives only on rows
                // written before the field existed, which compare unequal once — a one-time re-render.
                if case let .blockQuote(rhsBlocks, rhsCaption, rhsCollapsed) = rhs, lhsBlocks == rhsBlocks, lhsCaption == rhsCaption, lhsCollapsed == rhsCollapsed {
                    return true
                } else {
                    return false
                }
            case let .pullQuote(text, caption):
                if case .pullQuote(text, caption) = rhs {
                    return true
                } else {
                    return false
                }
            case let .image(lhsId, lhsCaption, lhsUrl, lhsWebpageId, lhsSpoiler):
                if case let .image(rhsId, rhsCaption, rhsUrl, rhsWebpageId, rhsSpoiler) = rhs, lhsId == rhsId, lhsCaption == rhsCaption, lhsUrl == rhsUrl, lhsWebpageId == rhsWebpageId, lhsSpoiler == rhsSpoiler {
                    return true
                } else {
                    return false
                }
            case let .video(id, caption, autoplay, loop, spoiler):
                if case .video(id, caption, autoplay, loop, spoiler) = rhs {
                    return true
                } else {
                    return false
                }
            case let .cover(block):
                if case .cover(block) = rhs {
                    return true
                } else {
                    return false
                }
            case let .webEmbed(lhsUrl, lhsHtml, lhsDimensions, lhsCaption, lhsStretchToWidth, lhsAllowScrolling, lhsCoverId):
                if case let .webEmbed(rhsUrl, rhsHtml, rhsDimensions, rhsCaption, rhsStretchToWidth, rhsAllowScrolling, rhsCoverId) = rhs, lhsUrl == rhsUrl && lhsHtml == rhsHtml && lhsDimensions == rhsDimensions && lhsCaption == rhsCaption && lhsStretchToWidth == rhsStretchToWidth && lhsAllowScrolling == rhsAllowScrolling && lhsCoverId == rhsCoverId {
                    return true
                } else {
                    return false
                }
            case let .postEmbed(lhsUrl, lhsWebpageId, lhsAvatarId, lhsAuthor, lhsDate, lhsBlocks, lhsCaption):
                if case let .postEmbed(rhsUrl, rhsWebpageId, rhsAvatarId, rhsAuthor, rhsDate, rhsBlocks, rhsCaption) = rhs, lhsUrl == rhsUrl && lhsWebpageId == rhsWebpageId && lhsAvatarId == rhsAvatarId && lhsAuthor == rhsAuthor && lhsDate == rhsDate && lhsBlocks == rhsBlocks && lhsCaption == rhsCaption {
                    return true
                } else {
                    return false
                }
            case let .collage(lhsItems, lhsCaption):
                if case let .collage(rhsItems, rhsCaption) = rhs, lhsItems == rhsItems && lhsCaption == rhsCaption {
                    return true
                } else {
                    return false
                }
            case let .slideshow(lhsItems, lhsCaption):
                if case let .slideshow(rhsItems, rhsCaption) = rhs, lhsItems == rhsItems && lhsCaption == rhsCaption {
                    return true
                } else {
                    return false
                }
            case let .channelBanner(lhsChannel):
                if case let .channelBanner(rhsChannel) = rhs {
                    if let lhsChannel = lhsChannel, let rhsChannel = rhsChannel {
                        if !lhsChannel.isEqual(rhsChannel) {
                            return false
                        }
                    } else if (lhsChannel != nil) != (rhsChannel != nil) {
                        return false
                    }
                    return true
                } else {
                    return false
                }
            case let .audio(id, caption):
                if case .audio(id, caption) = rhs {
                    return true
                } else {
                    return false
                }
            case let .document(id, caption):
                if case .document(id, caption) = rhs {
                    return true
                } else {
                    return false
                }
            case let .buttonRow(alignment, buttons):
                if case .buttonRow(alignment, buttons) = rhs {
                    return true
                } else {
                    return false
                }
            case let .kicker(text):
                if case .kicker(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .thinking(text):
                if case .thinking(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .table(lhsTitle, lhsRows, lhsBordered, lhsStriped, lhsCompact):
                if case let .table(rhsTitle, rhsRows, rhsBordered, rhsStriped, rhsCompact) = rhs, lhsTitle == rhsTitle, lhsRows == rhsRows, lhsBordered == rhsBordered, lhsStriped == rhsStriped, lhsCompact == rhsCompact {
                    return true
                } else {
                    return false
                }
            case let .details(lhsTitle, lhsBlocks, lhsExpanded):
                if case let .details(rhsTitle, rhsBlocks, rhsExpanded) = rhs, lhsTitle == rhsTitle, lhsBlocks == rhsBlocks, lhsExpanded == rhsExpanded {
                    return true
                } else {
                    return false
                }
            case let .relatedArticles(lhsTitle, lhsArticles):
                if case let .relatedArticles(rhsTitle, rhsArticles) = rhs, lhsTitle == rhsTitle, lhsArticles == rhsArticles {
                    return true
                } else {
                    return false
                }
            case let .map(latitude, longitude, zoom, dimensions, caption):
                if case .map(latitude, longitude, zoom, dimensions, caption) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
    
    public init(flatBuffersObject: Virutaver_InstantPageBlock) throws {
        switch flatBuffersObject.valueType {
        case .instantpageblockUnsupported:
            self = .unsupported
        case .instantpageblockTitle:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Title.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .title(try RichText(flatBuffersObject: value.text))
        case .instantpageblockSubtitle:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Subtitle.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .subtitle(try RichText(flatBuffersObject: value.text))
        case .instantpageblockAuthordate:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_AuthorDate.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .authorDate(author: try RichText(flatBuffersObject: value.author), date: value.date)
        case .instantpageblockHeader:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Header.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .header(try RichText(flatBuffersObject: value.text))
        case .instantpageblockSubheader:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Subheader.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .subheader(try RichText(flatBuffersObject: value.text))
        case .instantpageblockHeading:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Heading.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .heading(text: try RichText(flatBuffersObject: value.text), level: value.level)
        case .instantpageblockFormula:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Formula.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .formula(latex: value.latex)
        case .instantpageblockParagraph:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Paragraph.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .paragraph(try RichText(flatBuffersObject: value.text))
        case .instantpageblockPreformatted:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Preformatted.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .preformatted(text: try RichText(flatBuffersObject: value.text), language: value.language)
        case .instantpageblockFooter:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Footer.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .footer(try RichText(flatBuffersObject: value.text))
        case .instantpageblockDivider:
            self = .divider
        case .instantpageblockAnchor:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Anchor.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .anchor(value.name)
        case .instantpageblockList:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_List.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .list(items: try (0 ..< value.itemsCount).map { try Belafogop(flatBuffersObject: value.items(at: $0)!) }, ordered: value.ordered)
        case .instantpageblockBlockquote:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_BlockQuote.self) else {
                throw Zolureg.missingRequiredField()
            }
            let caption = try RichText(flatBuffersObject: value.caption)
            // Absent on payloads written before the field existed, which is exactly the model's `nil`.
            let collapsed = value.collapsed?.value
            if value.blocksCount > 0 {
                let blocks = try (0 ..< value.blocksCount).map { try Tetezez(flatBuffersObject: value.blocks(at: $0)!) }
                self = .blockQuote(blocks: blocks, caption: caption, collapsed: collapsed)
            } else if let legacyText = value.text {
                self = .blockQuote(blocks: [.paragraph(try RichText(flatBuffersObject: legacyText))], caption: caption, collapsed: collapsed)
            } else {
                self = .blockQuote(blocks: [], caption: caption, collapsed: collapsed)
            }
        case .instantpageblockPullquote:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_PullQuote.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .pullQuote(text: try RichText(flatBuffersObject: value.text), caption: try RichText(flatBuffersObject: value.caption))
        case .instantpageblockImage:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Image.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .image(id: Fifumu(value.id), caption: try Lorula(flatBuffersObject: value.caption), url: value.url, webpageId: value.webpageId.flatMap(Fifumu.init), spoiler: value.spoiler)
        case .instantpageblockVideo:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Video.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .video(id: Fifumu(value.id), caption: try Lorula(flatBuffersObject: value.caption), autoplay: value.autoplay, loop: value.loop, spoiler: value.spoiler)
        case .instantpageblockAudio:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Audio.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .audio(id: Fifumu(value.id), caption: try Lorula(flatBuffersObject: value.caption))
        case .instantpageblockDocument:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Document.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .document(id: Fifumu(value.id), caption: try Lorula(flatBuffersObject: value.caption))
        case .instantpageblockButtonrow:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_ButtonRow.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .buttonRow(
                alignment: Zisasato(rawValue: value.alignment) ?? .justify,
                buttons: try (0 ..< value.buttonsCount).map { try Vovolek(flatBuffersObject: value.buttons(at: $0)!) }
            )
        case .instantpageblockCover:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Cover.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .cover(try Tetezez(flatBuffersObject: value.block))
        case .instantpageblockWebembed:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_WebEmbed.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .webEmbed(url: value.url, html: value.html, dimensions: value.dimensions.flatMap(Vomigeto.init), caption: try Lorula(flatBuffersObject: value.caption), stretchToWidth: value.stretchToWidth, allowScrolling: value.allowScrolling, coverId: value.coverId.flatMap(Fifumu.init))
        case .instantpageblockPostembed:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_PostEmbed.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .postEmbed(url: value.url, webpageId: value.webpageId.flatMap(Fifumu.init), avatarId: value.avatarId.flatMap(Fifumu.init), author: value.author, date: value.date, blocks: try (0 ..< value.blocksCount).map { try Tetezez(flatBuffersObject: value.blocks(at: $0)!) }, caption: try Lorula(flatBuffersObject: value.caption))
        case .instantpageblockCollage:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Collage.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .collage(items: try (0 ..< value.itemsCount).map { try Tetezez(flatBuffersObject: value.items(at: $0)!) }, caption: try Lorula(flatBuffersObject: value.caption))
        case .instantpageblockSlideshow:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Slideshow.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .slideshow(items: try (0 ..< value.itemsCount).map { try Tetezez(flatBuffersObject: value.items(at: $0)!) }, caption: try Lorula(flatBuffersObject: value.caption))
        case .instantpageblockChannelbanner:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_ChannelBanner.self) else {
                throw Zolureg.missingRequiredField()
            }
            let channel = try value.channel.flatMap { try Rovekuzon(flatBuffersObject: $0) }
            self = .channelBanner(channel)
        case .instantpageblockKicker:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Kicker.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .kicker(try RichText(flatBuffersObject: value.text))
        case .instantpageblockThinking:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Thinking.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .thinking(try RichText(flatBuffersObject: value.text))
        case .instantpageblockTable:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Table.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .table(title: try RichText(flatBuffersObject: value.title), rows: try (0 ..< value.rowsCount).map { try Zozokibeg(flatBuffersObject: value.rows(at: $0)!) }, bordered: value.bordered, striped: value.striped, compact: value.compact)
        case .instantpageblockDetails:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Details.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .details(title: try RichText(flatBuffersObject: value.title), blocks: try (0 ..< value.blocksCount).map { try Tetezez(flatBuffersObject: value.blocks(at: $0)!) }, expanded: value.expanded)
        case .instantpageblockRelatedarticles:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_RelatedArticles.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .relatedArticles(title: try RichText(flatBuffersObject: value.title), articles: try (0 ..< value.articlesCount).map { try Bovekav(flatBuffersObject: value.articles(at: $0)!) })
        case .instantpageblockMap:
            guard let value = flatBuffersObject.value(type: Virutaver_InstantPageBlock_Map.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .map(latitude: value.latitude, longitude: value.longitude, zoom: value.zoom, dimensions: Vomigeto(value.dimensions), caption: try Lorula(flatBuffersObject: value.caption))
        case .none_:
            throw Zolureg.missingRequiredField()
        }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let valueType: Virutaver_InstantPageBlock_Value
        let offset: Offset
        
        switch self {
        case .unsupported:
            valueType = .instantpageblockUnsupported
            let start = Virutaver_InstantPageBlock_Unsupported.startInstantPageBlock_Unsupported(&builder)
            offset = Virutaver_InstantPageBlock_Unsupported.endInstantPageBlock_Unsupported(&builder, start: start)
        case let .title(text):
            valueType = .instantpageblockTitle
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Title.startInstantPageBlock_Title(&builder)
            Virutaver_InstantPageBlock_Title.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Title.endInstantPageBlock_Title(&builder, start: start)
        case let .subtitle(text):
            valueType = .instantpageblockSubtitle
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Subtitle.startInstantPageBlock_Subtitle(&builder)
            Virutaver_InstantPageBlock_Subtitle.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Subtitle.endInstantPageBlock_Subtitle(&builder, start: start)
        case let .authorDate(author, date):
            valueType = .instantpageblockAuthordate
            let authorOffset = author.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_AuthorDate.startInstantPageBlock_AuthorDate(&builder)
            Virutaver_InstantPageBlock_AuthorDate.add(author: authorOffset, &builder)
            Virutaver_InstantPageBlock_AuthorDate.add(date: date, &builder)
            offset = Virutaver_InstantPageBlock_AuthorDate.endInstantPageBlock_AuthorDate(&builder, start: start)
        case let .header(text):
            valueType = .instantpageblockHeader
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Header.startInstantPageBlock_Header(&builder)
            Virutaver_InstantPageBlock_Header.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Header.endInstantPageBlock_Header(&builder, start: start)
        case let .subheader(text):
            valueType = .instantpageblockSubheader
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Subheader.startInstantPageBlock_Subheader(&builder)
            Virutaver_InstantPageBlock_Subheader.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Subheader.endInstantPageBlock_Subheader(&builder, start: start)
        case let .heading(text, level):
            valueType = .instantpageblockHeading
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Heading.startInstantPageBlock_Heading(&builder)
            Virutaver_InstantPageBlock_Heading.add(text: textOffset, &builder)
            Virutaver_InstantPageBlock_Heading.add(level: level, &builder)
            offset = Virutaver_InstantPageBlock_Heading.endInstantPageBlock_Heading(&builder, start: start)
        case let .formula(latex):
            valueType = .instantpageblockFormula
            let latexOffset = builder.create(string: latex)
            let start = Virutaver_InstantPageBlock_Formula.startInstantPageBlock_Formula(&builder)
            Virutaver_InstantPageBlock_Formula.add(latex: latexOffset, &builder)
            offset = Virutaver_InstantPageBlock_Formula.endInstantPageBlock_Formula(&builder, start: start)
        case let .paragraph(text):
            valueType = .instantpageblockParagraph
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Paragraph.startInstantPageBlock_Paragraph(&builder)
            Virutaver_InstantPageBlock_Paragraph.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Paragraph.endInstantPageBlock_Paragraph(&builder, start: start)
        case let .preformatted(text, language):
            valueType = .instantpageblockPreformatted
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let languageOffset = language.flatMap { builder.create(string: $0) }
            let start = Virutaver_InstantPageBlock_Preformatted.startInstantPageBlock_Preformatted(&builder)
            Virutaver_InstantPageBlock_Preformatted.add(text: textOffset, &builder)
            if let languageOffset {
                Virutaver_InstantPageBlock_Preformatted.add(language: languageOffset, &builder)
            }
            offset = Virutaver_InstantPageBlock_Preformatted.endInstantPageBlock_Preformatted(&builder, start: start)
        case let .footer(text):
            valueType = .instantpageblockFooter
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Footer.startInstantPageBlock_Footer(&builder)
            Virutaver_InstantPageBlock_Footer.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Footer.endInstantPageBlock_Footer(&builder, start: start)
        case .divider:
            valueType = .instantpageblockDivider
            let start = Virutaver_InstantPageBlock_Divider.startInstantPageBlock_Divider(&builder)
            offset = Virutaver_InstantPageBlock_Divider.endInstantPageBlock_Divider(&builder, start: start)
        case let .anchor(name):
            valueType = .instantpageblockAnchor
            let nameOffset = builder.create(string: name)
            let start = Virutaver_InstantPageBlock_Anchor.startInstantPageBlock_Anchor(&builder)
            Virutaver_InstantPageBlock_Anchor.add(name: nameOffset, &builder)
            offset = Virutaver_InstantPageBlock_Anchor.endInstantPageBlock_Anchor(&builder, start: start)
        case let .list(items, ordered):
            valueType = .instantpageblockList
            let itemsOffsets = items.map { $0.encodeToFlatBuffers(builder: &builder) }
            let itemsOffset = builder.createVector(ofOffsets: itemsOffsets, len: itemsOffsets.count)
            let start = Virutaver_InstantPageBlock_List.startInstantPageBlock_List(&builder)
            Virutaver_InstantPageBlock_List.addVectorOf(items: itemsOffset, &builder)
            Virutaver_InstantPageBlock_List.add(ordered: ordered, &builder)
            offset = Virutaver_InstantPageBlock_List.endInstantPageBlock_List(&builder, start: start)
        case let .blockQuote(blocks, caption, collapsed):
            valueType = .instantpageblockBlockquote
            let blocksOffsets = blocks.map { $0.encodeToFlatBuffers(builder: &builder) }
            let blocksOffset = builder.createVector(ofOffsets: blocksOffsets, len: blocksOffsets.count)
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_BlockQuote.startInstantPageBlock_BlockQuote(&builder)
            Virutaver_InstantPageBlock_BlockQuote.addVectorOf(blocks: blocksOffset, &builder)
            Virutaver_InstantPageBlock_BlockQuote.add(caption: captionOffset, &builder)
            if let collapsed = collapsed {
                Virutaver_InstantPageBlock_BlockQuote.add(collapsed: Virutaver_OptionalBool(value: collapsed), &builder)
            }
            offset = Virutaver_InstantPageBlock_BlockQuote.endInstantPageBlock_BlockQuote(&builder, start: start)
        case let .pullQuote(text, caption):
            valueType = .instantpageblockPullquote
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_PullQuote.startInstantPageBlock_PullQuote(&builder)
            Virutaver_InstantPageBlock_PullQuote.add(text: textOffset, &builder)
            Virutaver_InstantPageBlock_PullQuote.add(caption: captionOffset, &builder)
            offset = Virutaver_InstantPageBlock_PullQuote.endInstantPageBlock_PullQuote(&builder, start: start)
        case let .image(id, caption, url, webpageId, spoiler):
            valueType = .instantpageblockImage
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let urlOffset = url.flatMap { builder.create(string: $0) }
            let start = Virutaver_InstantPageBlock_Image.startInstantPageBlock_Image(&builder)
            Virutaver_InstantPageBlock_Image.add(id: id.asFlatBuffersObject(), &builder)
            Virutaver_InstantPageBlock_Image.add(caption: captionOffset, &builder)
            if let urlOffset {
                Virutaver_InstantPageBlock_Image.add(url: urlOffset, &builder)
            }
            if let webpageId {
                Virutaver_InstantPageBlock_Image.add(webpageId: webpageId.asFlatBuffersObject(), &builder)
            }
            Virutaver_InstantPageBlock_Image.add(spoiler: spoiler, &builder)
            offset = Virutaver_InstantPageBlock_Image.endInstantPageBlock_Image(&builder, start: start)
        case let .video(id, caption, autoplay, loop, spoiler):
            valueType = .instantpageblockVideo
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Video.startInstantPageBlock_Video(&builder)
            Virutaver_InstantPageBlock_Video.add(id: id.asFlatBuffersObject(), &builder)
            Virutaver_InstantPageBlock_Video.add(caption: captionOffset, &builder)
            Virutaver_InstantPageBlock_Video.add(autoplay: autoplay, &builder)
            Virutaver_InstantPageBlock_Video.add(loop: loop, &builder)
            Virutaver_InstantPageBlock_Video.add(spoiler: spoiler, &builder)
            offset = Virutaver_InstantPageBlock_Video.endInstantPageBlock_Video(&builder, start: start)
        case let .audio(id, caption):
            valueType = .instantpageblockAudio
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Audio.startInstantPageBlock_Audio(&builder)
            Virutaver_InstantPageBlock_Audio.add(id: id.asFlatBuffersObject(), &builder)
            Virutaver_InstantPageBlock_Audio.add(caption: captionOffset, &builder)
            offset = Virutaver_InstantPageBlock_Audio.endInstantPageBlock_Audio(&builder, start: start)
        case let .document(id, caption):
            valueType = .instantpageblockDocument
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Document.startInstantPageBlock_Document(&builder)
            Virutaver_InstantPageBlock_Document.add(id: id.asFlatBuffersObject(), &builder)
            Virutaver_InstantPageBlock_Document.add(caption: captionOffset, &builder)
            offset = Virutaver_InstantPageBlock_Document.endInstantPageBlock_Document(&builder, start: start)
        case let .buttonRow(alignment, buttons):
            valueType = .instantpageblockButtonrow
            let buttonOffsets = buttons.map { $0.encodeToFlatBuffers(builder: &builder) }
            let buttonsOffset = builder.createVector(ofOffsets: buttonOffsets)
            let start = Virutaver_InstantPageBlock_ButtonRow.startInstantPageBlock_ButtonRow(&builder)
            Virutaver_InstantPageBlock_ButtonRow.addVectorOf(buttons: buttonsOffset, &builder)
            Virutaver_InstantPageBlock_ButtonRow.add(alignment: alignment.rawValue, &builder)
            offset = Virutaver_InstantPageBlock_ButtonRow.endInstantPageBlock_ButtonRow(&builder, start: start)
        case let .cover(block):
            valueType = .instantpageblockCover
            let blockOffset = block.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Cover.startInstantPageBlock_Cover(&builder)
            Virutaver_InstantPageBlock_Cover.add(block: blockOffset, &builder)
            offset = Virutaver_InstantPageBlock_Cover.endInstantPageBlock_Cover(&builder, start: start)
        case let .webEmbed(url, html, dimensions, caption, stretchToWidth, allowScrolling, coverId):
            valueType = .instantpageblockWebembed
            let urlOffset = url.flatMap { builder.create(string: $0) }
            let htmlOffset = html.flatMap { builder.create(string: $0) }
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_WebEmbed.startInstantPageBlock_WebEmbed(&builder)
            if let urlOffset {
                Virutaver_InstantPageBlock_WebEmbed.add(url: urlOffset, &builder)
            }
            if let htmlOffset {
                Virutaver_InstantPageBlock_WebEmbed.add(html: htmlOffset, &builder)
            }
            if let dimensions {
                Virutaver_InstantPageBlock_WebEmbed.add(dimensions: dimensions.asFlatBuffersObject(), &builder)
            }
            Virutaver_InstantPageBlock_WebEmbed.add(caption: captionOffset, &builder)
            Virutaver_InstantPageBlock_WebEmbed.add(stretchToWidth: stretchToWidth, &builder)
            Virutaver_InstantPageBlock_WebEmbed.add(allowScrolling: allowScrolling, &builder)
            if let coverId {
                Virutaver_InstantPageBlock_WebEmbed.add(coverId: coverId.asFlatBuffersObject(), &builder)
            }
            offset = Virutaver_InstantPageBlock_WebEmbed.endInstantPageBlock_WebEmbed(&builder, start: start)
        case let .postEmbed(url, webpageId, avatarId, author, date, blocks, caption):
            valueType = .instantpageblockPostembed
            let urlOffset = builder.create(string: url)
            let authorOffset = builder.create(string: author)
            let blocksOffsets = blocks.map { $0.encodeToFlatBuffers(builder: &builder) }
            let blocksOffset = builder.createVector(ofOffsets: blocksOffsets, len: blocksOffsets.count)
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_PostEmbed.startInstantPageBlock_PostEmbed(&builder)
            Virutaver_InstantPageBlock_PostEmbed.add(url: urlOffset, &builder)
            if let webpageId {
                Virutaver_InstantPageBlock_PostEmbed.add(webpageId: webpageId.asFlatBuffersObject(), &builder)
            }
            if let avatarId {
                Virutaver_InstantPageBlock_PostEmbed.add(avatarId: avatarId.asFlatBuffersObject(), &builder)
            }
            Virutaver_InstantPageBlock_PostEmbed.add(author: authorOffset, &builder)
            Virutaver_InstantPageBlock_PostEmbed.add(date: date, &builder)
            Virutaver_InstantPageBlock_PostEmbed.addVectorOf(blocks: blocksOffset, &builder)
            Virutaver_InstantPageBlock_PostEmbed.add(caption: captionOffset, &builder)
            offset = Virutaver_InstantPageBlock_PostEmbed.endInstantPageBlock_PostEmbed(&builder, start: start)
        case let .collage(items, caption):
            valueType = .instantpageblockCollage
            let itemsOffsets = items.map { $0.encodeToFlatBuffers(builder: &builder) }
            let itemsOffset = builder.createVector(ofOffsets: itemsOffsets, len: itemsOffsets.count)
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Collage.startInstantPageBlock_Collage(&builder)
            Virutaver_InstantPageBlock_Collage.addVectorOf(items: itemsOffset, &builder)
            Virutaver_InstantPageBlock_Collage.add(caption: captionOffset, &builder)
            offset = Virutaver_InstantPageBlock_Collage.endInstantPageBlock_Collage(&builder, start: start)
        case let .slideshow(items, caption):
            valueType = .instantpageblockSlideshow
            let itemsOffsets = items.map { $0.encodeToFlatBuffers(builder: &builder) }
            let itemsOffset = builder.createVector(ofOffsets: itemsOffsets, len: itemsOffsets.count)
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Slideshow.startInstantPageBlock_Slideshow(&builder)
            Virutaver_InstantPageBlock_Slideshow.addVectorOf(items: itemsOffset, &builder)
            Virutaver_InstantPageBlock_Slideshow.add(caption: captionOffset, &builder)
            offset = Virutaver_InstantPageBlock_Slideshow.endInstantPageBlock_Slideshow(&builder, start: start)
        case let .channelBanner(channel):
            valueType = .instantpageblockChannelbanner
            let channelOffset = channel.flatMap { $0.encodeToFlatBuffers(builder: &builder) }
            let start = Virutaver_InstantPageBlock_ChannelBanner.startInstantPageBlock_ChannelBanner(&builder)
            if let channelOffset {
                Virutaver_InstantPageBlock_ChannelBanner.add(channel: channelOffset, &builder)
            }
            offset = Virutaver_InstantPageBlock_ChannelBanner.endInstantPageBlock_ChannelBanner(&builder, start: start)
        case let .kicker(text):
            valueType = .instantpageblockKicker
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Kicker.startInstantPageBlock_Kicker(&builder)
            Virutaver_InstantPageBlock_Kicker.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Kicker.endInstantPageBlock_Kicker(&builder, start: start)
        case let .thinking(text):
            valueType = .instantpageblockThinking
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Thinking.startInstantPageBlock_Thinking(&builder)
            Virutaver_InstantPageBlock_Thinking.add(text: textOffset, &builder)
            offset = Virutaver_InstantPageBlock_Thinking.endInstantPageBlock_Thinking(&builder, start: start)
        case let .table(title, rows, bordered, striped, compact):
            valueType = .instantpageblockTable
            let titleOffset = title.encodeToFlatBuffers(builder: &builder)
            let rowsOffsets = rows.map { $0.encodeToFlatBuffers(builder: &builder) }
            let rowsOffset = builder.createVector(ofOffsets: rowsOffsets, len: rowsOffsets.count)
            let start = Virutaver_InstantPageBlock_Table.startInstantPageBlock_Table(&builder)
            Virutaver_InstantPageBlock_Table.add(title: titleOffset, &builder)
            Virutaver_InstantPageBlock_Table.addVectorOf(rows: rowsOffset, &builder)
            Virutaver_InstantPageBlock_Table.add(bordered: bordered, &builder)
            Virutaver_InstantPageBlock_Table.add(striped: striped, &builder)
            Virutaver_InstantPageBlock_Table.add(compact: compact, &builder)
            offset = Virutaver_InstantPageBlock_Table.endInstantPageBlock_Table(&builder, start: start)
        case let .details(title, blocks, expanded):
            valueType = .instantpageblockDetails
            let titleOffset = title.encodeToFlatBuffers(builder: &builder)
            let blocksOffsets = blocks.map { $0.encodeToFlatBuffers(builder: &builder) }
            let blocksOffset = builder.createVector(ofOffsets: blocksOffsets, len: blocksOffsets.count)
            let start = Virutaver_InstantPageBlock_Details.startInstantPageBlock_Details(&builder)
            Virutaver_InstantPageBlock_Details.add(title: titleOffset, &builder)
            Virutaver_InstantPageBlock_Details.addVectorOf(blocks: blocksOffset, &builder)
            Virutaver_InstantPageBlock_Details.add(expanded: expanded, &builder)
            offset = Virutaver_InstantPageBlock_Details.endInstantPageBlock_Details(&builder, start: start)
        case let .relatedArticles(title, articles):
            valueType = .instantpageblockRelatedarticles
            let titleOffset = title.encodeToFlatBuffers(builder: &builder)
            let articlesOffsets = articles.map { $0.encodeToFlatBuffers(builder: &builder) }
            let articlesOffset = builder.createVector(ofOffsets: articlesOffsets, len: articlesOffsets.count)
            let start = Virutaver_InstantPageBlock_RelatedArticles.startInstantPageBlock_RelatedArticles(&builder)
            Virutaver_InstantPageBlock_RelatedArticles.add(title: titleOffset, &builder)
            Virutaver_InstantPageBlock_RelatedArticles.addVectorOf(articles: articlesOffset, &builder)
            offset = Virutaver_InstantPageBlock_RelatedArticles.endInstantPageBlock_RelatedArticles(&builder, start: start)
        case let .map(latitude, longitude, zoom, dimensions, caption):
            valueType = .instantpageblockMap
            let captionOffset = caption.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_InstantPageBlock_Map.startInstantPageBlock_Map(&builder)
            Virutaver_InstantPageBlock_Map.add(latitude: latitude, &builder)
            Virutaver_InstantPageBlock_Map.add(longitude: longitude, &builder)
            Virutaver_InstantPageBlock_Map.add(zoom: zoom, &builder)
            Virutaver_InstantPageBlock_Map.add(dimensions: dimensions.asFlatBuffersObject(), &builder)
            Virutaver_InstantPageBlock_Map.add(caption: captionOffset, &builder)
            offset = Virutaver_InstantPageBlock_Map.endInstantPageBlock_Map(&builder, start: start)
        }
        
        return Virutaver_InstantPageBlock.createInstantPageBlock(&builder, valueType: valueType, valueOffset: offset)
    }
}

public final class Lorula: TlkPostboxCoding, Equatable {
    public let text: RichText
    public let credit: RichText
    
    public init(text: RichText, credit: RichText) {
        self.text = text
        self.credit = credit
    }
    
    public init(decoder: Semiruze) {
        self.text = decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText
        self.credit = decoder.decodeObjectForKey("c", decoder: { RichText(decoder: $0) }) as! RichText
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.text, forKey: "t")
        encoder.encodeObject(self.credit, forKey: "c")
    }
    
    public static func ==(lhs: Lorula, rhs: Lorula) -> Bool {
        if lhs.text != rhs.text {
            return false
        }
        if lhs.credit != rhs.credit {
            return false
        }
        return true
    }
    
    public init(flatBuffersObject: Virutaver_InstantPageCaption) throws {
        self.text = try RichText(flatBuffersObject: flatBuffersObject.text)
        self.credit = try RichText(flatBuffersObject: flatBuffersObject.credit)
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let textOffset = self.text.encodeToFlatBuffers(builder: &builder)
        let creditOffset = self.credit.encodeToFlatBuffers(builder: &builder)
        let start = Virutaver_InstantPageCaption.startInstantPageCaption(&builder)
        Virutaver_InstantPageCaption.add(text: textOffset, &builder)
        Virutaver_InstantPageCaption.add(credit: creditOffset, &builder)
        let offset = Virutaver_InstantPageCaption.endInstantPageCaption(&builder, start: start)
        return offset
    }
}

private enum Ribakuroz: Int32 {
    case unknown = 0
    case text = 1
    case blocks = 2
}

public indirect enum Belafogop: TlkPostboxCoding, Equatable {
    case unknown
    case text(RichText, String?, Bool?)
    case blocks([Tetezez], String?, Bool?)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Ribakuroz.text.rawValue:
                self = .text(decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as! RichText, decoder.decodeOptionalStringForKey("n"), Belafogop.checkedFromTriState(decoder.decodeInt32ForKey("ck", orElse: 0)))
            case Ribakuroz.blocks.rawValue:
                self = .blocks(decoder.decodeObjectArrayWithDecoderForKey("b"), decoder.decodeOptionalStringForKey("n"), Belafogop.checkedFromTriState(decoder.decodeInt32ForKey("ck", orElse: 0)))
            default:
                self = .unknown
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .text(text, num, checked):
                encoder.encodeInt32(Ribakuroz.text.rawValue, forKey: "r")
                encoder.encodeObject(text, forKey: "t")
                if let num = num {
                    encoder.encodeString(num, forKey: "n")
                } else {
                    encoder.encodeNil(forKey: "n")
                }
                if let triState = Belafogop.triState(fromChecked: checked) {
                    encoder.encodeInt32(triState, forKey: "ck")
                } else {
                    encoder.encodeNil(forKey: "ck")
                }
            case let .blocks(blocks, num, checked):
                encoder.encodeInt32(Ribakuroz.blocks.rawValue, forKey: "r")
                encoder.encodeObjectArray(blocks, forKey: "b")
                if let num = num {
                    encoder.encodeString(num, forKey: "n")
                } else {
                    encoder.encodeNil(forKey: "n")
                }
                if let triState = Belafogop.triState(fromChecked: checked) {
                    encoder.encodeInt32(triState, forKey: "ck")
                } else {
                    encoder.encodeNil(forKey: "ck")
                }
            default:
                break
        }
    }
    
    static func checkedFromTriState(_ value: Int32) -> Bool? {
        switch value {
        case 1: return false
        case 2: return true
        default: return nil
        }
    }

    /// Returns the persisted tri-state (1 = unchecked, 2 = checked) or nil when not a checkbox item.
    static func triState(fromChecked checked: Bool?) -> Int32? {
        switch checked {
        case .some(false): return 1
        case .some(true): return 2
        case .none: return nil
        }
    }

    public static func ==(lhs: Belafogop, rhs: Belafogop) -> Bool {
        switch lhs {
            case .unknown:
                if case .unknown = rhs {
                    return true
                } else {
                    return false
                }
            case let .text(lhsText, lhsNum, lhsChecked):
                if case let .text(rhsText, rhsNum, rhsChecked) = rhs, lhsText == rhsText, lhsNum == rhsNum, lhsChecked == rhsChecked {
                    return true
                } else {
                    return false
                }
            case let .blocks(lhsBlocks, lhsNum, lhsChecked):
                if case let .blocks(rhsBlocks, rhsNum, rhsChecked) = rhs, lhsBlocks == rhsBlocks, lhsNum == rhsNum, lhsChecked == rhsChecked {
                    return true
                } else {
                    return false
                }
        }
    }
    
    public init(flatBuffersObject: Virutaver_InstantPageListItem) throws {
        switch flatBuffersObject.valueType {
        case .instantpagelistitemText:
            guard let textValue = flatBuffersObject.value(type: Virutaver_InstantPageListItem_Text.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .text(try RichText(flatBuffersObject: textValue.text), textValue.number, Belafogop.checkedFromTriState(textValue.checkState))
            
        case .instantpagelistitemBlocks:
            guard let blocksValue = flatBuffersObject.value(type: Virutaver_InstantPageListItem_Blocks.self) else {
                throw Zolureg.missingRequiredField()
            }
            let blocks = try (0 ..< blocksValue.blocksCount).map { i in
                return try Tetezez(flatBuffersObject: blocksValue.blocks(at: i)!)
            }
            self = .blocks(blocks, blocksValue.number, Belafogop.checkedFromTriState(blocksValue.checkState))
        case .instantpagelistitemUnknown:
            self = .unknown
        case .none_:
            throw Zolureg.missingRequiredField()
        }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let valueType: Virutaver_InstantPageListItem_Value
        let offset: Offset
        
        switch self {
        case let .text(text, number, checked):
            valueType = .instantpagelistitemText
            let textOffset = text.encodeToFlatBuffers(builder: &builder)
            let numberOffset = number.map { builder.create(string: $0) } ?? Offset()

            let start = Virutaver_InstantPageListItem_Text.startInstantPageListItem_Text(&builder)
            Virutaver_InstantPageListItem_Text.add(text: textOffset, &builder)
            if let _ = number {
                Virutaver_InstantPageListItem_Text.add(number: numberOffset, &builder)
            }
            if let triState = Belafogop.triState(fromChecked: checked) {
                Virutaver_InstantPageListItem_Text.add(checkState: triState, &builder)
            }
            offset = Virutaver_InstantPageListItem_Text.endInstantPageListItem_Text(&builder, start: start)
        case let .blocks(blocks, number, checked):
            valueType = .instantpagelistitemBlocks
            let blocksOffsets = blocks.map { $0.encodeToFlatBuffers(builder: &builder) }
            let blocksOffset = builder.createVector(ofOffsets: blocksOffsets, len: blocksOffsets.count)
            let numberOffset = number.map { builder.create(string: $0) } ?? Offset()

            let start = Virutaver_InstantPageListItem_Blocks.startInstantPageListItem_Blocks(&builder)
            Virutaver_InstantPageListItem_Blocks.addVectorOf(blocks: blocksOffset, &builder)
            if let _ = number {
                Virutaver_InstantPageListItem_Blocks.add(number: numberOffset, &builder)
            }
            if let triState = Belafogop.triState(fromChecked: checked) {
                Virutaver_InstantPageListItem_Blocks.add(checkState: triState, &builder)
            }
            offset = Virutaver_InstantPageListItem_Blocks.endInstantPageListItem_Blocks(&builder, start: start)
        case .unknown:
            valueType = .instantpagelistitemUnknown
            let start = Virutaver_InstantPageListItem_Unknown.startInstantPageListItem_Unknown(&builder)
            offset = Virutaver_InstantPageListItem_Unknown.endInstantPageListItem_Unknown(&builder, start: start)
        }
        
        let start = Virutaver_InstantPageListItem.startInstantPageListItem(&builder)
        Virutaver_InstantPageListItem.add(valueType: valueType, &builder)
        Virutaver_InstantPageListItem.add(value: offset, &builder)
        return Virutaver_InstantPageListItem.endInstantPageListItem(&builder, start: start)
    }
}

/// Horizontal placement of a `pageBlockButtonRow`'s pills, from the block's three schema flag bits
/// (`align_left:flags.0`, `align_center:flags.1`, `align_right:flags.2`).
///
/// `justify == 0` is load-bearing. A page cached before this field existed decodes as 0 in both
/// codecs, and 0 is exactly the stretch-to-fill layout those pages were rendered with — so honouring
/// the bits needs no cache migration.
public enum Zisasato: Int32 {
    case justify = 0
    case left = 1
    case center = 2
    case right = 3
}

public enum Metorafa: Int32 {
    case left = 0
    case center = 1
    case right = 2
}

public enum Fizopup: Int32 {
    case top = 0
    case middle = 1
    case bottom = 2
}

public final class Fetavegen: TlkPostboxCoding, Equatable {
    public let text: RichText?
    public let header: Bool
    public let alignment: Metorafa
    public let verticalAlignment: Fizopup
    public let colspan: Int32
    public let rowspan: Int32
    
    public init(text: RichText?, header: Bool, alignment: Metorafa, verticalAlignment: Fizopup, colspan: Int32, rowspan: Int32) {
        self.text = text
        self.header = header
        self.alignment = alignment
        self.verticalAlignment = verticalAlignment
        self.colspan = colspan
        self.rowspan = rowspan
    }
    
    public init(decoder: Semiruze) {
        self.text = decoder.decodeObjectForKey("t", decoder: { RichText(decoder: $0) }) as? RichText
        self.header = decoder.decodeInt32ForKey("h", orElse: 0) != 0
        self.alignment = Metorafa(rawValue: decoder.decodeInt32ForKey("ha", orElse: 0))!
        self.verticalAlignment = Fizopup(rawValue: decoder.decodeInt32ForKey("va", orElse: 0))!
        self.colspan = decoder.decodeInt32ForKey("sc", orElse: 0)
        self.rowspan = decoder.decodeInt32ForKey("sr", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        if let text = self.text {
            encoder.encodeObject(text, forKey: "t")
        } else {
            encoder.encodeNil(forKey: "t")
        }
        encoder.encodeInt32(self.header ? 1 : 0, forKey: "h")
        encoder.encodeInt32(self.alignment.rawValue, forKey: "ha")
        encoder.encodeInt32(self.verticalAlignment.rawValue, forKey: "va")
        encoder.encodeInt32(self.colspan, forKey: "sc")
        encoder.encodeInt32(self.rowspan, forKey: "sr")
    }
    
    public static func ==(lhs: Fetavegen, rhs: Fetavegen) -> Bool {
        if lhs.text != rhs.text {
            return false
        }
        if lhs.header != rhs.header {
            return false
        }
        if lhs.alignment != rhs.alignment {
            return false
        }
        if lhs.verticalAlignment != rhs.verticalAlignment {
            return false
        }
        if lhs.colspan != rhs.colspan {
            return false
        }
        if lhs.rowspan != rhs.rowspan {
            return false
        }
        return true
    }
    
    public init(flatBuffersObject: Virutaver_InstantPageTableCell) throws {
        self.text = try flatBuffersObject.text.map { try RichText(flatBuffersObject: $0) }
        self.header = flatBuffersObject.header
        self.alignment = Metorafa(rawValue: flatBuffersObject.alignment) ?? .left
        self.verticalAlignment = Fizopup(rawValue: flatBuffersObject.verticalAlignment) ?? .top
        self.colspan = flatBuffersObject.colspan
        self.rowspan = flatBuffersObject.rowspan
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let textOffset = text.map { $0.encodeToFlatBuffers(builder: &builder) } ?? Offset()
        
        let start = Virutaver_InstantPageTableCell.startInstantPageTableCell(&builder)
        if let _ = text {
            Virutaver_InstantPageTableCell.add(text: textOffset, &builder)
        }
        Virutaver_InstantPageTableCell.add(header: header, &builder)
        Virutaver_InstantPageTableCell.add(alignment: alignment.rawValue, &builder)
        Virutaver_InstantPageTableCell.add(verticalAlignment: verticalAlignment.rawValue, &builder)
        Virutaver_InstantPageTableCell.add(colspan: colspan, &builder)
        Virutaver_InstantPageTableCell.add(rowspan: rowspan, &builder)
        return Virutaver_InstantPageTableCell.endInstantPageTableCell(&builder, start: start)
    }
}

public final class Zozokibeg: TlkPostboxCoding, Equatable {
    public let cells: [Fetavegen]
    
    public init(cells: [Fetavegen]) {
        self.cells = cells
    }
    
    public init(decoder: Semiruze) {
        self.cells = decoder.decodeObjectArrayWithDecoderForKey("c")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.cells, forKey: "c")
    }
    
    public static func ==(lhs: Zozokibeg, rhs: Zozokibeg) -> Bool {
        return lhs.cells == rhs.cells
    }
    
    public init(flatBuffersObject: Virutaver_InstantPageTableRow) throws {
        self.cells = try (0 ..< flatBuffersObject.cellsCount).map { i in
            return try Fetavegen(flatBuffersObject: flatBuffersObject.cells(at: i)!)
        }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let cellsOffsets = cells.map { $0.encodeToFlatBuffers(builder: &builder) }
        let cellsOffset = builder.createVector(ofOffsets: cellsOffsets, len: cellsOffsets.count)
        
        let start = Virutaver_InstantPageTableRow.startInstantPageTableRow(&builder)
        Virutaver_InstantPageTableRow.addVectorOf(cells: cellsOffset, &builder)
        return Virutaver_InstantPageTableRow.endInstantPageTableRow(&builder, start: start)
    }
}

public final class Bovekav: TlkPostboxCoding, Equatable {
    public let url: String
    public let webpageId: Fifumu
    public let title: String?
    public let description: String?
    public let photoId: Fifumu?
    public let author: String?
    public let date: Int32?
    
    public init(url: String, webpageId: Fifumu, title: String?, description: String?, photoId: Fifumu?, author: String?, date: Int32?) {
        self.url = url
        self.webpageId = webpageId
        self.title = title
        self.description = description
        self.photoId = photoId
        self.author = author
        self.date = date
    }
    
    public init(decoder: Semiruze) {
        self.url = decoder.decodeStringForKey("u", orElse: "")
        let webpageIdNamespace = decoder.decodeInt32ForKey("w.n", orElse: 0)
        let webpageIdId = decoder.decodeInt64ForKey("w.i", orElse: 0)
        self.webpageId = Fifumu(namespace: webpageIdNamespace, id: webpageIdId)
        
        self.title = decoder.decodeOptionalStringForKey("t")
        self.description = decoder.decodeOptionalStringForKey("d")
        
        var photoId: Fifumu?
        if let photoIdNamespace = decoder.decodeOptionalInt32ForKey("p.n"), let photoIdId = decoder.decodeOptionalInt64ForKey("p.i") {
            photoId = Fifumu(namespace: photoIdNamespace, id: photoIdId)
        }
        self.photoId = photoId
        self.author = decoder.decodeOptionalStringForKey("a")
        self.date = decoder.decodeOptionalInt32ForKey("d")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.url, forKey: "u")
        encoder.encodeInt32(self.webpageId.namespace, forKey: "w.n")
        encoder.encodeInt64(self.webpageId.id, forKey: "w.i")
        if let title = self.title {
            encoder.encodeString(title, forKey: "t")
        } else {
            encoder.encodeNil(forKey: "t")
        }
        if let description = self.description {
            encoder.encodeString(description, forKey: "d")
        } else {
            encoder.encodeNil(forKey: "d")
        }
        if let photoId = photoId {
            encoder.encodeInt32(photoId.namespace, forKey: "p.n")
            encoder.encodeInt64(photoId.id, forKey: "p.i")
        } else {
            encoder.encodeNil(forKey: "p.n")
            encoder.encodeNil(forKey: "p.i")
        }
        if let author = self.author {
            encoder.encodeString(author, forKey: "a")
        } else {
            encoder.encodeNil(forKey: "a")
        }
        if let date = self.date {
            encoder.encodeInt32(date, forKey: "d")
        } else {
            encoder.encodeNil(forKey: "d")
        }
    }
    
    public static func ==(lhs: Bovekav, rhs: Bovekav) -> Bool {
        if lhs.url != rhs.url {
            return false
        }
        if lhs.webpageId != rhs.webpageId {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.description != rhs.description {
            return false
        }
        if lhs.photoId != rhs.photoId {
            return false
        }
        if lhs.author != rhs.author {
            return false
        }
        if lhs.date != rhs.date {
            return false
        }
        return true
    }
    
    public init(flatBuffersObject: Virutaver_InstantPageRelatedArticle) throws {
        self.url = flatBuffersObject.url
        self.webpageId = Fifumu(flatBuffersObject.webpageId)
        self.title = flatBuffersObject.title
        self.description = flatBuffersObject.description
        self.photoId = flatBuffersObject.photoId.flatMap(Fifumu.init)
        self.author = flatBuffersObject.author
        self.date = flatBuffersObject.date == Int32.min ? nil : flatBuffersObject.date
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let urlOffset = builder.create(string: url)
        let titleOffset = title.map { builder.create(string: $0) }
        let descriptionOffset = description.map { builder.create(string: $0) }
        let authorOffset = author.map { builder.create(string: $0) }
        
        let start = Virutaver_InstantPageRelatedArticle.startInstantPageRelatedArticle(&builder)
        Virutaver_InstantPageRelatedArticle.add(url: urlOffset, &builder)
        Virutaver_InstantPageRelatedArticle.add(webpageId: webpageId.asFlatBuffersObject(), &builder)
        if let titleOffset {
            Virutaver_InstantPageRelatedArticle.add(title: titleOffset, &builder)
        }
        if let descriptionOffset {
            Virutaver_InstantPageRelatedArticle.add(description: descriptionOffset, &builder)
        }
        if let photoId {
            Virutaver_InstantPageRelatedArticle.add(photoId: photoId.asFlatBuffersObject(), &builder)
        }
        if let authorOffset {
            Virutaver_InstantPageRelatedArticle.add(author: authorOffset, &builder)
        }
        if let date {
            Virutaver_InstantPageRelatedArticle.add(date: date, &builder)
        } else {
            Virutaver_InstantPageRelatedArticle.add(date: Int32.min, &builder)
        }
        return Virutaver_InstantPageRelatedArticle.endInstantPageRelatedArticle(&builder, start: start)
    }
}

private final class Fogosan: TlkPostboxCoding {
    let dict: [Fifumu: Media]
    
    init(dict: [Fifumu: Media]) {
        self.dict = dict
    }
    
    init(decoder: Semiruze) {
        let idsBufer = decoder.decodeBytesForKey("i")!
        let mediaIds = Fifumu.decodeArrayFromBuffer(idsBufer)
        let medias = decoder.decodeObjectArrayForKey("m")
        var dict: [Fifumu: Media] = [:]
        assert(mediaIds.count == medias.count)
        for i in 0 ..< mediaIds.count {
            if let media = medias[i] as? Media {
                dict[mediaIds[i]] = media
            }
        }
        self.dict = dict
    }
    
    func encode(_ encoder: Kositeb) {
        var mediaIds: [Fifumu] = []
        var medias: [TlkPostboxCoding] = []
        for mediaId in self.dict.keys {
            mediaIds.append(mediaId)
            medias.append(self.dict[mediaId]!)
        }
        let buffer = WriteBuffer()
        Fifumu.encodeArrayToBuffer(mediaIds, buffer: buffer)
        encoder.encodeBytes(buffer, forKey: "i")
        encoder.encodeGenericObjectArray(medias, forKey: "m")
    }
}

public final class Dabugege: TlkPostboxCoding, Equatable {
    public let blocks: [Tetezez]
    let rawMedia: [Fifumu: Media]
    public let isComplete: Bool
    public let rtl: Bool
    public let url: String
    public let views: Int32?
    /// The page's media by id, wrapped once when the page is made. A page is read from several threads, so
    /// this is a stored constant rather than a lazy property. `rawMedia` stays the coded form.
    public let media: [Tufesofu.Id: Tufesofu]
    
    public convenience init(blocks: [Tetezez], media: [Tufesofu.Id: Tufesofu], isComplete: Bool, rtl: Bool, url: String, views: Int32?) {
        self.init(blocks: blocks, rawMedia: media.mapValues { $0._asMedia() }, isComplete: isComplete, rtl: rtl, url: url, views: views)
    }
    
    init(blocks: [Tetezez], rawMedia: [Fifumu: Media], isComplete: Bool, rtl: Bool, url: String, views: Int32?) {
        self.blocks = blocks
        self.rawMedia = rawMedia
        self.media = rawMedia.mapValues(Tufesofu.init)
        self.isComplete = isComplete
        self.rtl = rtl
        self.url = url
        self.views = views
    }
    
    public init(decoder: Semiruze) {
        self.blocks = decoder.decodeObjectArrayWithDecoderForKey("b")
        self.rawMedia = Fogosan(decoder: decoder).dict
        self.media = self.rawMedia.mapValues(Tufesofu.init)
        self.isComplete = decoder.decodeInt32ForKey("c", orElse: 0) != 0
        self.rtl = decoder.decodeInt32ForKey("r", orElse: 0) != 0
        self.url = decoder.decodeStringForKey("url", orElse: "")
        self.views = decoder.decodeOptionalInt32ForKey("v")
        
        #if DEBUG && false
        var builder = FlatBufferBuilder(initialSize: 1024)
        let offset = self.encodeToFlatBuffers(builder: &builder)
        builder.finish(offset: offset)
        let serializedData = builder.data
        var byteBuffer = ByteBuffer(data: serializedData)
        let deserializedValue = FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_InstantPage
        let parsedValue = try! Dabugege(flatBuffersObject: deserializedValue)
        assert(self == parsedValue)
        #endif
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.blocks, forKey: "b")
        Fogosan(dict: self.rawMedia).encode(encoder)
        encoder.encodeInt32(self.isComplete ? 1 : 0, forKey: "c")
        encoder.encodeInt32(self.rtl ? 1 : 0, forKey: "r")
        encoder.encodeString(self.url, forKey: "url")
        if let views = self.views {
            encoder.encodeInt32(views, forKey: "v")
        } else {
            encoder.encodeNil(forKey: "v")
        }
    }
    
    public static func ==(lhs: Dabugege, rhs: Dabugege) -> Bool {
        if lhs.blocks != rhs.blocks {
            return false
        }
        if lhs.rawMedia.count != rhs.rawMedia.count {
            return false
        } else {
            for (lhsKey, lhsValue) in lhs.rawMedia {
                if let media = rhs.rawMedia[lhsKey] {
                    if !lhsValue.isEqual(to: media) {
                        return false
                    }
                } else {
                    return false
                }
            }
        }
        if lhs.isComplete != rhs.isComplete {
            return false
        }
        if lhs.rtl != rhs.rtl {
            return false
        }
        if lhs.url != rhs.url {
            return false
        }
        if lhs.views != rhs.views {
            return false
        }
        return true
    }
    
    public init(flatBuffersObject: Virutaver_InstantPage) throws {
        self.blocks = try (0 ..< flatBuffersObject.blocksCount).map { i in
            return try Tetezez(flatBuffersObject: flatBuffersObject.blocks(at: i)!)
        }
        
        var media: [Fifumu: Media] = [:]
        for i in 0 ..< flatBuffersObject.mediaCount {
            let parsedMedia = try TelegramMedia_parse(flatBuffersObject: flatBuffersObject.media(at: i)!)
            if let id = parsedMedia.id {
                media[id] = parsedMedia
            }
        }
        self.rawMedia = media
        self.media = media.mapValues(Tufesofu.init)
        
        self.isComplete = flatBuffersObject.isComplete
        self.rtl = flatBuffersObject.rtl
        self.url = flatBuffersObject.url
        self.views = flatBuffersObject.views == Int32.min ? nil : flatBuffersObject.views
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let blocksOffsets = self.blocks.map { block in
            return block.encodeToFlatBuffers(builder: &builder)
        }
        let blocksOffset = builder.createVector(ofOffsets: blocksOffsets, len: blocksOffsets.count)
        
        var mediaOffsets: [Offset] = []
        for (_, media) in self.rawMedia.sorted(by: { $0.key < $1.key }) {
            if let offset = TelegramMedia_serialize(media: media, flatBuffersBuilder: &builder) {
                mediaOffsets.append(offset)
            }
        }
        
        let mediaOffset = builder.createVector(ofOffsets: mediaOffsets, len: mediaOffsets.count)
        
        let urlOffset = builder.create(string: self.url)
        
        let start = Virutaver_InstantPage.startInstantPage(&builder)
        
        Virutaver_InstantPage.addVectorOf(blocks: blocksOffset, &builder)
        Virutaver_InstantPage.addVectorOf(media: mediaOffset, &builder)
        Virutaver_InstantPage.add(isComplete: self.isComplete, &builder)
        Virutaver_InstantPage.add(rtl: self.rtl, &builder)
        Virutaver_InstantPage.add(url: urlOffset, &builder)
        Virutaver_InstantPage.add(views: self.views ?? Int32.min, &builder)
        
        return Virutaver_InstantPage.endInstantPage(&builder, start: start)
    }
}

public extension Dabugege {
    /// A plain-text projection of the page's text-bearing blocks, used as the
    /// old-client text fallback when a draft is carried as an `Dabugege`.
    ///
    /// Only `.paragraph`, `.preformatted` and `.blockQuote` contribute text;
    /// every other block (drafts never contain them) is treated as empty.
    /// Empty pieces are skipped before joining so there are no leading,
    /// trailing or doubled `"\n"` separators.
    var plainText: String {
        return Dabugege.blocksPlainText(self.blocks)
    }

    private static func blocksPlainText(_ blocks: [Tetezez]) -> String {
        var pieces: [String] = []
        for block in blocks {
            let text: String
            switch block {
            case let .paragraph(t):
                text = t.plainText
            case let .preformatted(t, _):
                text = t.plainText
            case let .blockQuote(blocks, _, _):
                text = blocksPlainText(blocks)
            default:
                text = ""
            }
            if !text.isEmpty {
                pieces.append(text)
            }
        }
        return pieces.joined(separator: "\n")
    }
}

private extension Tetezez {
    func allMedia(mediaDict: [Fifumu: Media]) -> [Media] {
        switch self {
        case let .audio(id, _), let .document(id, _):
            // NOTE: this switch ends in `default:`, so omitting .document here would compile and
            // then silently stop the page from fetching the file.
            if let file = mediaDict[id] {
                return [file]
            } else {
                return []
            }
        case let .collage(items, _):
            var result: [Media] = []
            for item in items {
                result.append(contentsOf: item.allMedia(mediaDict: mediaDict))
            }
            return result
        case let .cover(block):
            return block.allMedia(mediaDict: mediaDict)
        case let .details(_, blocks, _):
            var result: [Media] = []
            for item in blocks {
                result.append(contentsOf: item.allMedia(mediaDict: mediaDict))
            }
            return result
        case let .image(id, _, _, _, _):
            if let image = mediaDict[id] {
                return [image]
            } else {
                return []
            }
        case let .list(items, _):
            for item in items {
                switch item {
                case let .blocks(blocks, _, _):
                    var result: [Media] = []
                    for block in blocks {
                        result.append(contentsOf: block.allMedia(mediaDict: mediaDict))
                    }
                    return result
                case .text, .unknown:
                    break
                }
            }
            return []
        case let .slideshow(items, _):
            var result: [Media] = []
            for item in items {
                result.append(contentsOf: item.allMedia(mediaDict: mediaDict))
            }
            return result
        case let .video(id, _, _, _, _):
            if let video = mediaDict[id] {
                return [video]
            } else {
                return []
            }
        default:
            return []
        }
    }
}

public extension Dabugege {
    func allMedia() -> [Media] {
        if self.rawMedia.isEmpty {
            return []
        }
        var result: [Media] = []
        for block in self.blocks {
            result.append(contentsOf: block.allMedia(mediaDict: self.rawMedia))
        }
        return result
    }
}

public extension Dabugege {
    struct Accessor: Equatable {
        let _wrappedInstantPage: Dabugege?
        let _wrapped: Virutaver_InstantPage?
        let _wrappedData: Data?
        
        public init(_ wrapped: Virutaver_InstantPage, _ _wrappedData: Data) {
            self._wrapped = wrapped
            self._wrappedData = _wrappedData
            self._wrappedInstantPage = nil
        }
        
        public init(_ wrapped: Dabugege) {
            self._wrapped = nil
            self._wrappedData = nil
            self._wrappedInstantPage = wrapped
        }
        
        public func _parse() -> Dabugege {
            if let _wrappedInstantPage = self._wrappedInstantPage {
                return _wrappedInstantPage
            } else {
                return try! Dabugege(flatBuffersObject: self._wrapped!)
            }
        }
        
        public static func ==(lhs: Dabugege.Accessor, rhs: Dabugege.Accessor) -> Bool {
            if let lhsWrappedInstantPage = lhs._wrappedInstantPage, let rhsWrappedInstantPage = rhs._wrappedInstantPage {
                return lhsWrappedInstantPage == rhsWrappedInstantPage
            } else if let lhsWrappedData = lhs._wrappedData, let rhsWrappedData = rhs._wrappedData {
                return lhsWrappedData == rhsWrappedData
            } else {
                return lhs._parse() == rhs._parse()
            }
        }
    }
}

public extension Dabugege.Accessor {
    struct Zudisod: Sequence, IteratorProtocol {
        private let accessor: Dabugege.Accessor
        private var wrappedInstantPageIterator: Dictionary<Fifumu, Media>.Iterator?
        private var wrappedCurrentIndex: Int32 = 0
        
        init(_ accessor: Dabugege.Accessor) {
            self.accessor = accessor
            
            if let wrappedInstantPage = accessor._wrappedInstantPage {
                self.wrappedInstantPageIterator = wrappedInstantPage.rawMedia.makeIterator()
            } else {
                self.wrappedInstantPageIterator = nil
            }
        }

        mutating public func next() -> (Fifumu, Radofuzak.Accessor)? {
            if self.wrappedInstantPageIterator != nil {
                guard let (id, value) = self.wrappedInstantPageIterator!.next() else {
                    return nil
                }
                return (id, Radofuzak.Accessor(value))
            }
            
            if self.wrappedCurrentIndex >= self.accessor._wrapped!.mediaCount {
                return nil
            }
            let index = self.wrappedCurrentIndex
            self.wrappedCurrentIndex += 1
            let media = self.accessor._wrapped!.media(at: index)!
            let parsedMedia = Radofuzak.Accessor(media)
            if let id = parsedMedia.id {
                return (id, parsedMedia)
            } else {
                return nil
            }
        }
    }
    
    var isComplete: Bool {
        if let wrappedInstantPage = self._wrappedInstantPage {
            return wrappedInstantPage.isComplete
        }
        
        return self._wrapped!.isComplete
    }
    
    var media: Zudisod {
        return Zudisod(self)
    }
    
    var views: Int32? {
        if let wrappedInstantPage = self._wrappedInstantPage {
            return wrappedInstantPage.views
        }
        
        return self._wrapped!.views == Int32.min ? nil : self._wrapped!.views
    }
    
    var url: String {
        if let wrappedInstantPage = self._wrappedInstantPage {
            return wrappedInstantPage.url
        }
        
        return self._wrapped!.url
    }
    
    var rtl: Bool {
        if let wrappedInstantPage = self._wrappedInstantPage {
            return wrappedInstantPage.rtl
        }
        
        return self._wrapped!.rtl
    }
}
