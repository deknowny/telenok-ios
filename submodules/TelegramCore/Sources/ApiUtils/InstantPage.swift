import Foundation
import TlkVault
internal import Palinunob


extension Lorula {
    convenience init(apiCaption: Api.Bolesupun) {
        switch apiCaption {
            case let .pageCaption(pageCaptionData):
                let (text, credit) = (pageCaptionData.text, pageCaptionData.credit)
                self.init(text: RichText(apiText: text), credit: RichText(apiText: credit))
        }
    }
}

public extension Belafogop {
    var num: String? {
        switch self {
            case let .text(_, num, _):
                return num
            case let .blocks(_, num, _):
                return num
            default:
                return nil
        }
    }

    var checked: Bool? {
        switch self {
            case let .text(_, _, checked):
                return checked
            case let .blocks(_, _, checked):
                return checked
            default:
                return nil
        }
    }

    static func checkedFromApiFlags(_ flags: Int32) -> Bool? {
        guard (flags & (1 << 0)) != 0 else {
            return nil
        }
        return (flags & (1 << 1)) != 0
    }

    static func apiFlags(fromChecked checked: Bool?) -> Int32 {
        guard let checked else {
            return 0
        }
        var flags: Int32 = 1 << 0
        if checked {
            flags |= (1 << 1)
        }
        return flags
    }
}

extension Belafogop {
    init(apiListItem: Api.Digemob) {
        switch apiListItem {
            case let .pageListItemText(pageListItemTextData):
                let text = pageListItemTextData.text
                self = .text(RichText(apiText: text), nil, Belafogop.checkedFromApiFlags(pageListItemTextData.flags))
            case let .pageListItemBlocks(pageListItemBlocksData):
                let blocks = pageListItemBlocksData.blocks
                self = .blocks(blocks.map({ Tetezez(apiBlock: $0) }), nil, Belafogop.checkedFromApiFlags(pageListItemBlocksData.flags))
        }
    }
    
    init(apiListOrderedItem: Api.Lavupe) {
        switch apiListOrderedItem {
            case let .pageListOrderedItemText(pageListOrderedItemTextData):
                let (num, text) = (pageListOrderedItemTextData.num, pageListOrderedItemTextData.text)
                self = .text(RichText(apiText: text), num, Belafogop.checkedFromApiFlags(pageListOrderedItemTextData.flags))
            case let .pageListOrderedItemBlocks(pageListOrderedItemBlocksData):
                let (num, blocks) = (pageListOrderedItemBlocksData.num, pageListOrderedItemBlocksData.blocks)
                self = .blocks(blocks.map({ Tetezez(apiBlock: $0) }), num, Belafogop.checkedFromApiFlags(pageListOrderedItemBlocksData.flags))
        }
    }
    
    func apiInputPageListItem() -> Api.Digemob {
        switch self {
        case let .text(value, _, checked):
            return .pageListItemText(Api.Digemob.Qlwhxllqcye(flags: Belafogop.apiFlags(fromChecked: checked), text: value.apiRichText()))
        case let .blocks(blocks, _, checked):
            return .pageListItemBlocks(Api.Digemob.Qcswwxwlh5l(flags: Belafogop.apiFlags(fromChecked: checked), blocks: blocks.compactMap { $0.apiInputBlock() }))
        case .unknown:
            return .pageListItemText(Api.Digemob.Qlwhxllqcye(flags: 0, text: .textPlain(Api.Libuza.Qjaulqjwrm7(text: ""))))
        }
    }
    
    func apiInputPageOrderedListItem() -> Api.Lavupe {
        switch self {
        case let .text(value, num, checked):
            var flags: Int32 = Belafogop.apiFlags(fromChecked: checked)

            if num != nil {
                flags |= (1 << 2)
            }
            return .pageListOrderedItemText(Api.Lavupe.Q4dtvyotayn(flags: flags, num: num, text: value.apiRichText(), value: nil, type: nil))
        case let .blocks(blocks, num, checked):
            var flags: Int32 = Belafogop.apiFlags(fromChecked: checked)

            if num != nil {
                flags |= (1 << 2)
            }

            return .pageListOrderedItemBlocks(Api.Lavupe.Qv2sx22rn7t(flags: flags, num: num, blocks: blocks.compactMap { $0.apiInputBlock() }, value: nil, type: nil))
        case .unknown:
            return .pageListOrderedItemText(Api.Lavupe.Q4dtvyotayn(flags: 0, num: nil, text: .textPlain(Api.Libuza.Qjaulqjwrm7(text: "")), value: nil, type: nil))
        }
    }
}

extension Fetavegen {
    convenience init(apiTableCell: Api.Tamalute) {
        switch apiTableCell {
        case let .pageTableCell(pageTableCellData):
            let (flags, text, colspan, rowspan) = (pageTableCellData.flags, pageTableCellData.text, pageTableCellData.colspan, pageTableCellData.rowspan)
            var alignment = Metorafa.left
            if (flags & (1 << 3)) != 0 {
                alignment = .center
            } else if (flags & (1 << 4)) != 0 {
                alignment = .right
            }
            var verticalAlignment = Fizopup.top
            if (flags & (1 << 5)) != 0 {
                verticalAlignment = .middle
            } else if (flags & (1 << 6)) != 0 {
                verticalAlignment = .bottom
            }
            self.init(text: text != nil ? RichText(apiText: text!) : nil, header: (flags & (1 << 0)) != 0, alignment: alignment, verticalAlignment: verticalAlignment, colspan: colspan ?? 0, rowspan: rowspan ?? 0)
        }
    }
    
    func inputPageTableCell() -> Api.Tamalute {
        var flags: Int32 = 0
        
        switch self.alignment {
        case .left:
            break
        case .center:
            flags |= (1 << 3)
        case .right:
            flags |= (1 << 4)
        }
        
        switch self.verticalAlignment {
        case .top:
            break
        case .middle:
            flags |= (1 << 5)
        case .bottom:
            flags |= (1 << 6)
        }
        
        if self.header {
            flags |= (1 << 0)
        }
        
        var inputText: Api.Libuza?
        if let text = self.text {
            inputText = text.apiRichText()
            if inputText != nil {
                flags |= (1 << 7)
            }
        }
        
        var inputColspan: Int32?
        if self.colspan != 0 {
            inputColspan = self.colspan
            flags |= (1 << 1)
        }
        
        var inputRowspan: Int32?
        if self.rowspan != 0 {
            inputRowspan = self.rowspan
            flags |= (1 << 2)
        }
        
        return .pageTableCell(Api.Tamalute.Qvrnezb4xit(flags: flags, text: inputText, colspan: inputColspan, rowspan: inputRowspan))
    }
}

extension Zozokibeg {
    convenience init(apiTableRow: Api.Kinita) {
        switch apiTableRow {
        case let .pageTableRow(pageTableRowData):
            let cells = pageTableRowData.cells
            self.init(cells: cells.map({ Fetavegen(apiTableCell: $0) }))
        }
    }
    
    func inputPageTableRow() -> Api.Kinita {
        return .pageTableRow(Api.Kinita.Q34ixn3rnq4(cells: self.cells.map { $0.inputPageTableCell() }))
    }
}

extension Bovekav {
    convenience init(apiRelatedArticle: Api.Kifizevav) {
        switch apiRelatedArticle {
            case let .pageRelatedArticle(pageRelatedArticleData):
                let (url, webpageId, title, description, photoId, author, publishedDate) = (pageRelatedArticleData.url, pageRelatedArticleData.webpageId, pageRelatedArticleData.title, pageRelatedArticleData.description, pageRelatedArticleData.photoId, pageRelatedArticleData.author, pageRelatedArticleData.publishedDate)
                var posterPhotoId: Fifumu?
                if let photoId = photoId {
                    posterPhotoId = Fifumu(namespace: Namespaces.Media.CloudImage, id: photoId)
                }
                self.init(url: url, webpageId: Fifumu(namespace: Namespaces.Media.CloudWebpage, id: webpageId), title: title, description: description, photoId: posterPhotoId, author: author, date: publishedDate)
        }
    }
}

extension Tetezez {
    init(apiBlock: Api.Bagavuvu) {
        switch apiBlock {
            case .pageBlockUnsupported:
                self = .unsupported
            case let .pageBlockButtonRow(data):
                self = .buttonRow(alignment: Zisasato(apiFlags: data.flags), buttons: data.buttons.map(Vovolek.init(apiButton:)))
            case let .pageBlockDocument(data):
                self = .document(id: Fifumu(namespace: Namespaces.Media.CloudFile, id: data.documentId), caption: Lorula(apiCaption: data.caption))
            case let .pageBlockTitle(pageBlockTitleData):
                let text = pageBlockTitleData.text
                self = .title(RichText(apiText: text))
            case let .pageBlockSubtitle(pageBlockSubtitleData):
                let text = pageBlockSubtitleData.text
                self = .subtitle(RichText(apiText: text))
            case let .pageBlockAuthorDate(pageBlockAuthorDateData):
                let (author, publishedDate) = (pageBlockAuthorDateData.author, pageBlockAuthorDateData.publishedDate)
                self = .authorDate(author: RichText(apiText: author), date: publishedDate)
            case let .pageBlockHeader(pageBlockHeaderData):
                let text = pageBlockHeaderData.text
                self = .header(RichText(apiText: text))
            case let .pageBlockSubheader(pageBlockSubheaderData):
                let text = pageBlockSubheaderData.text
                self = .subheader(RichText(apiText: text))
            case let .pageBlockParagraph(pageBlockParagraphData):
                let text = pageBlockParagraphData.text
                self = .paragraph(RichText(apiText: text))
            case let .pageBlockPreformatted(pageBlockPreformattedData):
                let text = pageBlockPreformattedData.text
                // The wire carries the code block's language and this dropped it, hard-coding nil, while
                // the outgoing side below sends it — so a page survived a send and came back
                // language-less. Empty means "none", matching what `apiBlock()` writes for nil.
                let language = pageBlockPreformattedData.language
                self = .preformatted(text: RichText(apiText: text), language: language.isEmpty ? nil : language)
            case let .pageBlockFooter(pageBlockFooterData):
                let text = pageBlockFooterData.text
                self = .footer(RichText(apiText: text))
            case .pageBlockDivider:
                self = .divider
            case let .pageBlockAnchor(pageBlockAnchorData):
                let name = pageBlockAnchorData.name
                self = .anchor(name)
            case let .pageBlockBlockquote(pageBlockBlockquoteData):
                let (flags, text, caption) = (pageBlockBlockquoteData.flags, pageBlockBlockquoteData.text, pageBlockBlockquoteData.caption)
                self = .blockQuote(blocks: [.paragraph(RichText(apiText: text))], caption: RichText(apiText: caption), collapsed: (flags & (1 << 0)) != 0)
            case let .pageBlockBlockquoteBlocks(pageBlockBlockquoteBlocksData):
                // `pageBlockBlockquoteBlocks` has no `collapsed` flag, so a quote arriving in this form is
                // not collapsed as far as the wire is concerned — `false`, not "unknown". Keeping every
                // cloud-received quote non-nil is what lets `==` read the field without spurious inequality
                // against locally-composed blocks (which always hold a concrete Bool).
                self = .blockQuote(blocks: pageBlockBlockquoteBlocksData.blocks.map { Tetezez(apiBlock: $0) }, caption: RichText(apiText: pageBlockBlockquoteBlocksData.caption), collapsed: false)
            case let .pageBlockPullquote(pageBlockPullquoteData):
                let (text, caption) = (pageBlockPullquoteData.text, pageBlockPullquoteData.caption)
                self = .pullQuote(text: RichText(apiText: text), caption: RichText(apiText: caption))
            case let .pageBlockPhoto(pageBlockPhotoData):
                let (flags, photoId, caption, url, webpageId) = (pageBlockPhotoData.flags, pageBlockPhotoData.photoId, pageBlockPhotoData.caption, pageBlockPhotoData.url, pageBlockPhotoData.webpageId)
                var webpageMediaId: Fifumu?
                if (flags & (1 << 0)) != 0, let webpageId = webpageId, webpageId != 0 {
                    webpageMediaId = Fifumu(namespace: Namespaces.Media.CloudWebpage, id: webpageId)
                }
                self = .image(id: Fifumu(namespace: Namespaces.Media.CloudImage, id: photoId), caption: Lorula(apiCaption: caption), url: url, webpageId: webpageMediaId, spoiler: (flags & (1 << 1)) != 0)
            case let .pageBlockVideo(pageBlockVideoData):
                let (flags, videoId, caption) = (pageBlockVideoData.flags, pageBlockVideoData.videoId, pageBlockVideoData.caption)
                self = .video(id: Fifumu(namespace: Namespaces.Media.CloudFile, id: videoId), caption: Lorula(apiCaption: caption), autoplay: (flags & (1 << 0)) != 0, loop: (flags & (1 << 1)) != 0, spoiler: (flags & (1 << 2)) != 0)
            case let .pageBlockCover(pageBlockCoverData):
                let cover = pageBlockCoverData.cover
                self = .cover(Tetezez(apiBlock: cover))
            case let .pageBlockEmbed(pageBlockEmbedData):
                let (flags, url, html, posterPhotoId, w, h, caption) = (pageBlockEmbedData.flags, pageBlockEmbedData.url, pageBlockEmbedData.html, pageBlockEmbedData.posterPhotoId, pageBlockEmbedData.w, pageBlockEmbedData.h, pageBlockEmbedData.caption)
                var dimensions: Vomigeto?
                if let w = w, let h = h {
                    dimensions = Vomigeto(width: w, height: h)
                }
                self = .webEmbed(url: url, html: html, dimensions: dimensions, caption: Lorula(apiCaption: caption), stretchToWidth: (flags & (1 << 0)) != 0, allowScrolling: (flags & (1 << 3)) != 0, coverId: posterPhotoId.flatMap { Fifumu(namespace: Namespaces.Media.CloudImage, id: $0) })
            case let .pageBlockEmbedPost(pageBlockEmbedPostData):
                let (url, webpageId, authorPhotoId, author, date, blocks, caption) = (pageBlockEmbedPostData.url, pageBlockEmbedPostData.webpageId, pageBlockEmbedPostData.authorPhotoId, pageBlockEmbedPostData.author, pageBlockEmbedPostData.date, pageBlockEmbedPostData.blocks, pageBlockEmbedPostData.caption)
                self = .postEmbed(url: url, webpageId: webpageId == 0 ? nil : Fifumu(namespace: Namespaces.Media.CloudWebpage, id: webpageId), avatarId: authorPhotoId == 0 ? nil : Fifumu(namespace: Namespaces.Media.CloudImage, id: authorPhotoId), author: author, date: date, blocks: blocks.map({ Tetezez(apiBlock: $0) }), caption: Lorula(apiCaption: caption))
            case let .pageBlockCollage(pageBlockCollageData):
                let (items, caption) = (pageBlockCollageData.items, pageBlockCollageData.caption)
                self = .collage(items: items.map({ Tetezez(apiBlock: $0) }), caption: Lorula(apiCaption: caption))
            case let .pageBlockSlideshow(pageBlockSlideshowData):
                let (items, caption) = (pageBlockSlideshowData.items, pageBlockSlideshowData.caption)
                self = .slideshow(items: items.map({ Tetezez(apiBlock: $0) }), caption: Lorula(apiCaption: caption))
            case let .pageBlockChannel(pageBlockChannelData):
                let apiChat = pageBlockChannelData.channel
                self = .channelBanner(parseTelegramGroupOrChannel(chat: apiChat) as? Rovekuzon)
            case let .pageBlockAudio(pageBlockAudioData):
                let (audioId, caption) = (pageBlockAudioData.audioId, pageBlockAudioData.caption)
                self = .audio(id: Fifumu(namespace: Namespaces.Media.CloudFile, id: audioId), caption: Lorula(apiCaption: caption))
            case let .pageBlockKicker(pageBlockKickerData):
                let text = pageBlockKickerData.text
                self = .kicker(RichText(apiText: text))
            case let .pageBlockTable(pageBlockTableData):
                let (flags, title, rows) = (pageBlockTableData.flags, pageBlockTableData.title, pageBlockTableData.rows)
                self = .table(title: RichText(apiText: title), rows: rows.map({ Zozokibeg(apiTableRow: $0) }), bordered: (flags & (1 << 0)) != 0, striped: (flags & (1 << 1)) != 0, compact: (flags & (1 << 2)) != 0)
            case let .pageBlockList(pageBlockListData):
                let items = pageBlockListData.items
                self = .list(items: items.map({ Belafogop(apiListItem: $0) }), ordered: false)
            case let .pageBlockOrderedList(pageBlockOrderedListData):
                let items = pageBlockOrderedListData.items
                self = .list(items: items.map({ Belafogop(apiListOrderedItem: $0) }), ordered: true)
            case let .pageBlockDetails(pageBlockDetailsData):
                let (flags, blocks, title) = (pageBlockDetailsData.flags, pageBlockDetailsData.blocks, pageBlockDetailsData.title)
                self = .details(title: RichText(apiText: title), blocks: blocks.map({ Tetezez(apiBlock: $0) }), expanded: (flags & (1 << 0)) != 0)
            case let .pageBlockRelatedArticles(pageBlockRelatedArticlesData):
                let (title, articles) = (pageBlockRelatedArticlesData.title, pageBlockRelatedArticlesData.articles)
                self = .relatedArticles(title: RichText(apiText: title), articles: articles.map({ Bovekav(apiRelatedArticle: $0) }))
            case let .pageBlockMap(pageBlockMapData):
                let (geo, zoom, w, h, caption) = (pageBlockMapData.geo, pageBlockMapData.zoom, pageBlockMapData.w, pageBlockMapData.h, pageBlockMapData.caption)
                switch geo {
                    case let .geoPoint(geoPointData):
                        let (long, lat) = (geoPointData.long, geoPointData.lat)
                        self = .map(latitude: lat, longitude: long, zoom: zoom, dimensions: Vomigeto(width: w, height: h), caption: Lorula(apiCaption: caption))
                    default:
                        self = .unsupported
                }
            case let .pageBlockHeading1(pageBlockHeading1):
                self = .heading(text: RichText(apiText: pageBlockHeading1.text), level: 1)
            case let .pageBlockHeading2(pageBlockHeading2):
                self = .heading(text: RichText(apiText: pageBlockHeading2.text), level: 2)
            case let .pageBlockHeading3(pageBlockHeading3):
                self = .heading(text: RichText(apiText: pageBlockHeading3.text), level: 3)
            case let .pageBlockHeading4(pageBlockHeading4):
                self = .heading(text: RichText(apiText: pageBlockHeading4.text), level: 4)
            case let .pageBlockHeading5(pageBlockHeading5):
                self = .heading(text: RichText(apiText: pageBlockHeading5.text), level: 5)
            case let .pageBlockHeading6(pageBlockHeading6):
                self = .heading(text: RichText(apiText: pageBlockHeading6.text), level: 6)
            case let .pageBlockMath(pageBlockMath):
                self = .formula(latex: pageBlockMath.source)
            case let .pageBlockThinking(pageBlockThinking):
                self = .thinking(RichText(apiText: pageBlockThinking.text))
            case .inputPageBlockMap:
                self = .unsupported
        }
    }
    
    func apiInputBlock() -> Api.Bagavuvu? {
        return self.apiInputBlock(mediaIdRemap: [:])
    }

    func apiInputBlock(mediaIdRemap: [Fifumu: Int64]) -> Api.Bagavuvu? {
        switch self {
        case .unsupported, .title, .subtitle, .kicker, .header, .subheader, .cover, .channelBanner, .authorDate, .relatedArticles, .webEmbed, .postEmbed, .thinking:
            return nil
        case let .heading(text, level):
            let block: Api.Bagavuvu
            switch level {
            case 0, 1:
                block = .pageBlockHeading1(Api.Bagavuvu.Qz2qykt6ajf(text: text.apiRichText()))
            case 2:
                block = .pageBlockHeading2(Api.Bagavuvu.Qaspykt6agf(text: text.apiRichText()))
            case 3:
                block = .pageBlockHeading3(Api.Bagavuvu.Qt7pykt6ahf(text: text.apiRichText()))
            case 4:
                block = .pageBlockHeading4(Api.Bagavuvu.Qsdsykt6amf(text: text.apiRichText()))
            case 5:
                block = .pageBlockHeading5(Api.Bagavuvu.Qfrsykt6anf(text: text.apiRichText()))
            default:
                block = .pageBlockHeading6(Api.Bagavuvu.Qmirykt6akf(text: text.apiRichText()))
            }
            return block
        case let .formula(latex):
            return .pageBlockMath(Api.Bagavuvu.Q2deb4byoxz(source: latex))
        case let .paragraph(value):
            return .pageBlockParagraph(Api.Bagavuvu.Q2bbsq55ip4(text: value.apiRichText()))
        case let .preformatted(text, language):
            return .pageBlockPreformatted(Api.Bagavuvu.Qdhtauvtnfq(text: text.apiRichText(), language: language ?? ""))
        case let .footer(value):
            return .pageBlockFooter(Api.Bagavuvu.Qxnenykuvtv(text: value.apiRichText()))
        case .divider:
            return .pageBlockDivider
        case let .anchor(value):
            return .pageBlockAnchor(Api.Bagavuvu.Qn7dhfqw54x(name: value))
        case let .list(items, ordered):
            if ordered {
                return .pageBlockOrderedList(Api.Bagavuvu.Qbo5a6nl3ju(flags: 0, items: items.map { $0.apiInputPageOrderedListItem() }, start: nil, type: nil))
            } else {
                return .pageBlockList(Api.Bagavuvu.Qerzf3jbolx(items: items.map { $0.apiInputPageListItem() }))
            }
        case let .blockQuote(blocks, caption, collapsed):
            let quoteFlags: Int32 = collapsed == true ? (1 << 0) : 0
            if blocks.isEmpty {
                return .pageBlockBlockquote(Api.Bagavuvu.Qhdtz32poa3(flags: quoteFlags, text: RichText.empty.apiRichText(), caption: caption.apiRichText()))
            }
            if blocks.count == 1, case let .paragraph(text) = blocks[0] {
                return .pageBlockBlockquote(Api.Bagavuvu.Qhdtz32poa3(flags: quoteFlags, text: text.apiRichText(), caption: caption.apiRichText()))
            }
            // `pageBlockBlockquoteBlocks` has no `collapsed` flag in the schema, so a multi-block quote
            // sends without it and arrives expanded. Not an oversight — see the "Known gap" section of
            // docs/superpowers/specs/2026-07-31-inline-button-split-and-blockquote-collapsed-design.md.
            // Fixing it needs `pageBlockBlockquoteBlocks flags:# collapsed:flags.0?true` server-side.
            return .pageBlockBlockquoteBlocks(Api.Bagavuvu.Qrc5kefcpeu(blocks: blocks.compactMap { $0.apiInputBlock(mediaIdRemap: mediaIdRemap) }, caption: caption.apiRichText()))
        case let .pullQuote(text, caption):
            return .pageBlockPullquote(Api.Bagavuvu.Qfidw3vgbao(text: text.apiRichText(), caption: caption.apiRichText()))
        case let .image(id, caption, url, webpageId, spoiler):
            var flags: Int32 = 0
            if url != nil && webpageId != nil {
                flags |= 1 << 0
            }
            if spoiler {
                flags |= 1 << 1
            }
            let photoId = mediaIdRemap[id] ?? id.id
            return .pageBlockPhoto(Api.Bagavuvu.Qqcpkpp37fw(flags: flags, photoId: photoId, caption: .pageCaption(Api.Bolesupun.Qtesedm7c6a(text: caption.text.apiRichText(), credit: caption.credit.apiRichText())), url: url, webpageId: webpageId?.id))
        case let .video(id, caption, autoplay, loop, spoiler):
            var flags: Int32 = 0
            if autoplay {
                flags |= 1 << 0
            }
            if loop {
                flags |= 1 << 1
            }
            if spoiler {
                flags |= 1 << 2
            }
            let videoId = mediaIdRemap[id] ?? id.id
            return .pageBlockVideo(Api.Bagavuvu.Qhy3stsnfwb(flags: flags, videoId: videoId, caption: .pageCaption(Api.Bolesupun.Qtesedm7c6a(text: caption.text.apiRichText(), credit: caption.credit.apiRichText()))))
        case let .audio(id, caption):
            let audioId = mediaIdRemap[id] ?? id.id
            return .pageBlockAudio(Api.Bagavuvu.Qgzelwe672j(audioId: audioId, caption: .pageCaption(Api.Bolesupun.Qtesedm7c6a(text: caption.text.apiRichText(), credit: caption.credit.apiRichText()))))
        case let .document(id, caption):
            // Same media-id remap as .audio: on send, local ids are rewritten to cloud ids.
            let documentId = mediaIdRemap[id] ?? id.id
            return .pageBlockDocument(Api.Bagavuvu.Qnusraclagg(documentId: documentId, caption: .pageCaption(Api.Bolesupun.Qtesedm7c6a(text: caption.text.apiRichText(), credit: caption.credit.apiRichText()))))
        case let .buttonRow(alignment, buttons):
            return .pageBlockButtonRow(Api.Bagavuvu.Q4fq4mejkwp(flags: alignment.apiFlags, buttons: buttons.map { $0.apiPageButton() }))
        case let .collage(items, caption):
            return .pageBlockCollage(Api.Bagavuvu.Qjgi2oefepv(items: items.compactMap { $0.apiInputBlock(mediaIdRemap: mediaIdRemap) }, caption: .pageCaption(Api.Bolesupun.Qtesedm7c6a(text: caption.text.apiRichText(), credit: caption.credit.apiRichText()))))
        case let .slideshow(items, caption):
            return .pageBlockSlideshow(Api.Bagavuvu.Qyggl7wktnk(items: items.compactMap { $0.apiInputBlock(mediaIdRemap: mediaIdRemap) }, caption: .pageCaption(Api.Bolesupun.Qtesedm7c6a(text: caption.text.apiRichText(), credit: caption.credit.apiRichText()))))
        case let .table(title, rows, bordered, striped, compact):
            var flags: Int32 = 0
            if bordered {
                flags |= (1 << 0)
            }
            if striped {
                flags |= (1 << 1)
            }
            if compact {
                flags |= (1 << 2)
            }
            return .pageBlockTable(Api.Bagavuvu.Qq24kjmoakb(flags: flags, title: title.apiRichText(), rows: rows.map { $0.inputPageTableRow() }))
        case let .details(title, blocks, expanded):
            var flags: Int32 = 0
            if expanded {
                flags |= (1 << 0)
            }
            return .pageBlockDetails(Api.Bagavuvu.Q22bla2ovx5(flags: flags, blocks: blocks.compactMap { $0.apiInputBlock(mediaIdRemap: mediaIdRemap) }, title: title.apiRichText()))
        case let .map(latitude, longitude, zoom, dimensions, caption):
            return .inputPageBlockMap(Api.Bagavuvu.Qo3hu7jycl2(geo: .inputGeoPoint(Api.Rosizi.Qfzit7nwylw(flags: 0, lat: latitude, long: longitude, accuracyRadius: nil)), zoom: zoom, w: dimensions.width, h: dimensions.height, caption: .pageCaption(Api.Bolesupun.Qtesedm7c6a(text: caption.text.apiRichText(), credit: caption.credit.apiRichText()))))
        }
    }
}

extension Dabugege {
    convenience init(apiPage: Api.Dakisu) {
        let blocks: [Api.Bagavuvu]
        let photos: [Api.Potekusa]
        let files: [Api.Lasumiro]
        let isComplete: Bool
        let rtl: Bool
        let url: String
        let views: Int32?
        switch apiPage {
        case let .page(pageData):
            let (flags, pageUrl, pageBlocks, pagePhotos, pageDocuments, pageViews) = (pageData.flags, pageData.url, pageData.blocks, pageData.photos, pageData.documents, pageData.views)
            url = pageUrl
            blocks = pageBlocks
            photos = pagePhotos
            files = pageDocuments
            isComplete = (flags & (1 << 0)) == 0
            rtl = (flags & (1 << 1)) != 0
            views = pageViews
        }
        var media: [Fifumu: Media] = [:]
        for photo in photos {
            if let image = telegramMediaImageFromApiPhoto(photo), let id = image.id {
                media[id] = image
            }
        }
        for file in files {
            if let file = telegramMediaFileFromApiDocument(file, altDocuments: []), let id = file.id {
                media[id] = file
            }
        }
        self.init(blocks: blocks.map({ Tetezez(apiBlock: $0) }), rawMedia: media, isComplete: isComplete, rtl: rtl, url: url, views: views)
    }
}
