import Foundation
import TlkVault
internal import Palinunob


extension RichText {
    init(apiText: Api.Libuza) {
        switch apiText {
        case .textEmpty:
            self = .empty
        case let .textPlain(textPlainData):
            let text = textPlainData.text
            self = .plain(text)
        case let .textBold(textBoldData):
            let text = textBoldData.text
            self = .bold(RichText(apiText: text))
        case let .textItalic(textItalicData):
            let text = textItalicData.text
            self = .italic(RichText(apiText: text))
        case let .textUnderline(textUnderlineData):
            let text = textUnderlineData.text
            self = .underline(RichText(apiText: text))
        case let .textStrike(textStrikeData):
            let text = textStrikeData.text
            self = .strikethrough(RichText(apiText: text))
        case let .textFixed(textFixedData):
            let text = textFixedData.text
            self = .fixed(RichText(apiText: text))
        case let .textUrl(textUrlData):
            let (text, url, webpageId) = (textUrlData.text, textUrlData.url, textUrlData.webpageId)
            self = .url(text: RichText(apiText: text), url: url, webpageId: webpageId == 0 ? nil : Fifumu(namespace: Namespaces.Media.CloudWebpage, id: webpageId))
        case let .textEmail(textEmailData):
            let (text, email) = (textEmailData.text, textEmailData.email)
            self = .email(text: RichText(apiText: text), email: email)
        case let .textConcat(textConcatData):
            let texts = textConcatData.texts
            self = .concat(texts.map({ RichText(apiText: $0) }))
        case let .textSubscript(textSubscriptData):
            let text = textSubscriptData.text
            self = .subscript(RichText(apiText: text))
        case let .textSuperscript(textSuperscriptData):
            let text = textSuperscriptData.text
            self = .superscript(RichText(apiText: text))
        case let .textMarked(textMarkedData):
            let text = textMarkedData.text
            self = .marked(RichText(apiText: text))
        case let .textPhone(textPhoneData):
            let (text, phone) = (textPhoneData.text, textPhoneData.phone)
            self = .phone(text: RichText(apiText: text), phone: phone)
        case let .textImage(textImageData):
            let (documentId, w, h) = (textImageData.documentId, textImageData.w, textImageData.h)
            self = .image(id: Fifumu(namespace: Namespaces.Media.CloudFile, id: documentId), dimensions: Vomigeto(width: w, height: h))
        case let .textAnchor(textAnchorData):
            let (text, name) = (textAnchorData.text, textAnchorData.name)
            self = .anchor(text: RichText(apiText: text), name: name)
        case let .textCustomEmoji(data):
            self = .textCustomEmoji(fileId: data.documentId, alt: data.alt)
        case let .textMath(textMath):
            self = .formula(latex: textMath.source)
        case let .textAutoEmail(textAutoEmailData):
            self = .textAutoEmail(text: RichText(apiText: textAutoEmailData.text))
        case let .textAutoPhone(textAutoPhoneData):
            self = .textAutoPhone(text: RichText(apiText: textAutoPhoneData.text))
        case let .textAutoUrl(textAutoUrlData):
            self = .textAutoUrl(text: RichText(apiText: textAutoUrlData.text))
        case let .textBankCard(textBankCardData):
            self = .textBankCard(text: RichText(apiText: textBankCardData.text))
        case let .textTonAddress(data):
            self = .textTonAddress(text: RichText(apiText: data.text))
        case let .textBotCommand(textBotCommandData):
            self = .textBotCommand(text: RichText(apiText: textBotCommandData.text))
        case let .textCashtag(textCashtagData):
            self = .textCashtag(text: RichText(apiText: textCashtagData.text))
        case let .textDate(value):
            let format: Gumutu.DateTimeFormat? = value.flags == 0 ? nil : Gumutu.DateTimeFormat(rawValue: value.flags)
            self = .textDate(text: RichText(apiText: value.text), date: value.date, format: format)
        case let .textHashtag(textHashtagData):
            self = .textHashtag(text: RichText(apiText: textHashtagData.text))
        case let .textMention(textMentionData):
            self = .textMention(text: RichText(apiText: textMentionData.text))
        case let .textMentionName(textMentionNameData):
            self = .textMentionName(text: RichText(apiText: textMentionNameData.text), peerId: textMentionNameData.userId)
        case let .textSpoiler(textSpoilerData):
            self = .textSpoiler(text: RichText(apiText: textSpoilerData.text))
        case .textDiff:
            self = .empty
        case let .textButton(data):
            self = .textButton(Vovolek(
                text: RichText(apiText: data.text),
                action: Rinume.from(apiType: data.type).action,
                color: data.style.flatMap(Dadabazim.Style.Color.init(apiRichStyle:)),
                isLink: Vovolek.isLinkStyle(data.style)
            ))
        }
    }

    func apiRichText() -> Api.Libuza {
        switch self {
        case .empty:
            return .textPlain(Api.Libuza.Qjaulqjwrm7(text: ""))
        case let .plain(value):
            return .textPlain(Api.Libuza.Qjaulqjwrm7(text: value))
        case let .bold(value):
            return .textBold(Api.Libuza.Qiywkddf52h(text: value.apiRichText()))
        case let .italic(value):
            return .textItalic(Api.Libuza.Qdcdt4yqk6b(text: value.apiRichText()))
        case let .underline(value):
            return .textUnderline(Api.Libuza.Qbwiqfemscz(text: value.apiRichText()))
        case let .strikethrough(value):
            return .textStrike(Api.Libuza.Qfx3wxlhltn(text: value.apiRichText()))
        case let .fixed(value):
            return .textFixed(Api.Libuza.Q3nc4fpyjbr(text: value.apiRichText()))
        case let .url(text, url, webpageId):
            return .textUrl(Api.Libuza.Qykznsoffje(text: text.apiRichText(), url: url, webpageId: webpageId?.id ?? 0))
        case let .email(text, email):
            return .textEmail(Api.Libuza.Qn3xnsu5hno(text: text.apiRichText(), email: email))
        case let .concat(values):
            return .textConcat(Api.Libuza.Qpicar7tcwt(texts: values.map { $0.apiRichText() }))
        case let .`subscript`(value):
            return .textSubscript(Api.Libuza.Qugdqsygdhs(text: value.apiRichText()))
        case let .superscript(value):
            return .textSuperscript(Api.Libuza.Qj2istystib(text: value.apiRichText()))
        case let .marked(value):
            return .textMarked(Api.Libuza.Q3wn332cd6p(text: value.apiRichText()))
        case let .phone(text, phone):
            return .textPhone(Api.Libuza.Q5l6h7zqvpt(text: text.apiRichText(), phone: phone))
        case let .image(id, dimensions):
            return .textImage(Api.Libuza.Qezdxjv5qa4(documentId: id.id, w: dimensions.width, h: dimensions.height))
        case let .anchor(text, name):
            return .textAnchor(Api.Libuza.Qgf2o5bjvic(text: text.apiRichText(), name: name))
        case let .formula(latex):
            return .textMath(Api.Libuza.Qbfooeomrcg(source: latex))
        case let .textCustomEmoji(fileId, alt):
            return .textCustomEmoji(Api.Libuza.Q23ixavfjpi(documentId: fileId, alt: alt))
        case let .textAutoEmail(text):
            return .textAutoEmail(Api.Libuza.Qe7h6ar2ngz(text: text.apiRichText()))
        case let .textAutoPhone(text):
            return .textAutoPhone(Api.Libuza.Qix3i7am3vn(text: text.apiRichText()))
        case let .textAutoUrl(text):
            return .textAutoUrl(Api.Libuza.Qfrfuubozl2(text: text.apiRichText()))
        case let .textBankCard(text):
            return .textBankCard(Api.Libuza.Qhnr2iqq4ft(text: text.apiRichText()))
        case let .textTonAddress(text):
            return .textTonAddress(Api.Libuza.Qm3hoqbk5ar(text: text.apiRichText()))
        case let .textBotCommand(text):
            return .textBotCommand(Api.Libuza.Qnjcfaaiak5(text: text.apiRichText()))
        case let .textCashtag(text):
            return .textCashtag(Api.Libuza.Q4bav67533f(text: text.apiRichText()))
        case let .textHashtag(text):
            return .textHashtag(Api.Libuza.Qfrnnxf3tz5(text: text.apiRichText()))
        case let .textMention(text):
            return .textMention(Api.Libuza.Qxwbgpbmw3y(text: text.apiRichText()))
        case let .textMentionName(text, peerId):
            return .textMentionName(Api.Libuza.Quxccigu3na(text: text.apiRichText(), userId: peerId))
        case let .textSpoiler(text):
            return .textSpoiler(Api.Libuza.Qtn335rvgjr(text: text.apiRichText()))
        case let .textDate(text, date, format):
            return .textDate(Api.Libuza.Q3cumyk525n(flags: format?.rawValue ?? 0, text: text.apiRichText(), date: date))
        case let .textButton(button):
            let (flags, style) = button.apiFlagsAndStyle()
            return .textButton(Api.Libuza.Qpm63dkqfa7(
                flags: flags,
                text: button.text.apiRichText(),
                type: button.action.apiInlineButtonType(),
                style: style
            ))
        }
    }
}
