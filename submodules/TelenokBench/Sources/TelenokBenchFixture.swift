import Foundation
import UIKit
import TlkKernel
import TlkAccountHub

/// The synthetic chats. Deterministic (a fixed seed), local only: no real chat, no network. A 1:1 chat with
/// "Bench Chat", messages from both sides.
final class TelenokBenchFixture {
    /// The other side of the chat.
    static let chatPeer = Veponis(
        id: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(777002)),
        accessHash: nil, firstName: "Bench", lastName: "Chat", username: nil, phone: nil,
        photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [],
        storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil,
        profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)

    private let context: AccountContext
    private let accountPeer: Veponis
    private var peers = EngineSimpleDictionary<Borusedu.Id, EngineRawPeer>()
    private var rng: SplitMix
    private var nextStableId: UInt32 = 1
    private var nextMessageId: Int32 = 1
    private var timestamp: Int32
    private var photos: [Vorolasak] = []

    init(context: AccountContext, seed: UInt64) {
        self.context = context
        self.rng = SplitMix(seed: seed)
        self.accountPeer = Veponis(
            id: context.account.peerId, accessHash: nil, firstName: "Bench", lastName: "Account", username: nil, phone: nil,
            photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil,
            nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil,
            verificationIconFileId: nil)
        self.peers[TelenokBenchFixture.chatPeer.id] = TelenokBenchFixture.chatPeer
        self.peers[self.accountPeer.id] = self.accountPeer
        // About a year of history behind now, so the day headers appear as in a long chat.
        self.timestamp = Int32(Date().timeIntervalSince1970) - 365 * 24 * 3600
    }

    var accountPeerValue: Borusedu {
        return Borusedu(self.accountPeer)
    }

    // MARK: - Chats

    /// The long chat: 30% short, 30% medium, 15% long texts, links and mentions in some, emoji; 10% of messages reply
    /// to an earlier one (`-tkbenchReplies 0` drops them). Text only: the feed's commonest bubble and TKRender's first.
    func mixedChat(count: Int, replies: Bool) -> [EngineRawMessage] {
        var messages: [EngineRawMessage] = []
        messages.reserveCapacity(count)
        var outgoing = false
        for _ in 0 ..< count {
            if self.chance(0.45) {
                outgoing.toggle()
            }
            var replyTo: EngineRawMessage?
            if replies, messages.count > 10, self.chance(0.1) {
                replyTo = messages[messages.count - 1 - self.int(below: min(30, messages.count - 1))]
            }
            let (text, entities) = self.text()
            messages.append(self.message(text: text, entities: entities, media: [], outgoing: outgoing, replyTo: replyTo))
        }
        return messages
    }

    /// The media chat: 45% photos (a third with a caption), the rest short and medium texts.
    func mediaChat(count: Int) -> [EngineRawMessage] {
        self.preparePhotos()
        var messages: [EngineRawMessage] = []
        messages.reserveCapacity(count)
        var outgoing = false
        for _ in 0 ..< count {
            if self.chance(0.45) {
                outgoing.toggle()
            }
            if self.chance(0.45) {
                let caption = self.chance(0.33) ? self.pick(TelenokBenchFixture.captions) : ""
                messages.append(self.message(text: caption, entities: [], media: [self.photo()], outgoing: outgoing, replyTo: nil))
            } else {
                let text = self.chance(0.6) ? self.pick(TelenokBenchFixture.short) : self.sentences(2 ... 4)
                messages.append(self.message(text: text, entities: [], media: [], outgoing: outgoing, replyTo: nil))
            }
        }
        return messages
    }

    /// One new incoming message for the live scenario.
    func liveMessage() -> EngineRawMessage {
        let text = self.chance(0.7) ? self.pick(TelenokBenchFixture.short) : self.sentences(1 ... 3)
        self.timestamp = max(self.timestamp, Int32(Date().timeIntervalSince1970) - 1)
        return self.message(text: text, entities: [], media: [], outgoing: false, replyTo: nil)
    }

    /// One message the account is sending (the send scenario): outgoing and still pending (`.Unsent`, the clock), as the
    /// chat shows it the moment the input panel hands it over.
    func sendingMessage() -> EngineRawMessage {
        let text = self.chance(0.7) ? self.pick(TelenokBenchFixture.short) : self.sentences(1 ... 2)
        self.timestamp = max(self.timestamp, Int32(Date().timeIntervalSince1970) - 1)
        return self.message(text: text, entities: [], media: [], outgoing: true, replyTo: nil).withUpdatedFlags([.Unsent])
    }

    /// The same message once the server has it: the pending flag gone (the clock becomes the check), same stable id.
    func sent(_ message: EngineRawMessage) -> EngineRawMessage {
        return message.withUpdatedFlags([]).withUpdatedStableVersion(stableVersion: message.stableVersion + 1)
    }

    // MARK: - Messages

    private func message(text: String, entities: [Vafumelu], media: [EngineRawMedia], outgoing: Bool, replyTo: EngineRawMessage?) -> EngineRawMessage {
        let stableId = self.nextStableId
        self.nextStableId += 1
        let id = Zinulunug.Id(peerId: TelenokBenchFixture.chatPeer.id, namespace: Namespaces.Message.Cloud, id: self.nextMessageId)
        self.nextMessageId += 1
        self.timestamp += Int32(20 + self.int(below: 3000))
        var attributes: [Zinulunug.Attribute] = []
        if !entities.isEmpty {
            attributes.append(Lenemamol(entities: entities))
        }
        var associatedMessages = EngineSimpleDictionary<Zinulunug.Id, EngineRawMessage>()
        if let replyTo {
            attributes.append(Mozulivam(messageId: replyTo.id, threadMessageId: nil, quote: nil, isQuote: false, innerSubject: nil))
            associatedMessages[replyTo.id] = replyTo
        }
        return EngineRawMessage(
            stableId: stableId, stableVersion: 0, id: id, globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil,
            timestamp: self.timestamp, flags: outgoing ? [] : [.Incoming], tags: [], globalTags: [], localTags: [], customTags: [],
            forwardInfo: nil, author: outgoing ? self.accountPeer : TelenokBenchFixture.chatPeer, text: text, attributes: attributes,
            media: media, peers: self.peers, associatedMessages: associatedMessages, associatedMessageIds: [], associatedMedia: [:],
            associatedThreadInfo: nil, associatedStories: [:])
    }

    // MARK: - Text

    private func text() -> (String, [Vafumelu]) {
        let roll = self.unit()
        var text: String
        if roll < 0.30 {
            text = self.pick(TelenokBenchFixture.short)
        } else if roll < 0.60 {
            text = self.sentences(1 ... 3)
        } else if roll < 0.75 {
            text = self.sentences(5 ... 12)
        } else if roll < 0.85 {
            text = self.sentences(1 ... 2) + " " + self.pick(TelenokBenchFixture.emoji)
        } else {
            text = self.sentences(1 ... 3)
        }
        var entities: [Vafumelu] = []
        if self.chance(0.12) {
            let link = self.pick(TelenokBenchFixture.links)
            let start = (text as NSString).length + 1
            text += " " + link
            entities.append(Vafumelu(range: start ..< start + (link as NSString).length, type: .Url))
        }
        if self.chance(0.05) {
            let mention = "@bench_friend"
            let start = (text as NSString).length + 1
            text += " " + mention
            entities.append(Vafumelu(range: start ..< start + (mention as NSString).length, type: .Mention))
        }
        if self.chance(0.08), (text as NSString).length > 12 {
            entities.append(Vafumelu(range: 0 ..< 8, type: .Bold))
        }
        return (text, entities)
    }

    private func sentences(_ range: ClosedRange<Int>) -> String {
        let count = range.lowerBound + self.int(below: range.upperBound - range.lowerBound + 1)
        return (0 ..< count).map { _ in self.pick(TelenokBenchFixture.sentences) }.joined(separator: " ")
    }

    static let short = ["Ок", "Да", "Нет", "Привет!", "Спасибо 🙏", "Ага", "Хорошо, договорились", "Буду через 10 минут", "😂😂", "👍", "Понял", "Скинь потом", "Завтра?", "Ну такое", "Смотри, что нашёл"]
    static let sentences = [
        "Слушай, я тут подумал насчёт выходных.", "Давай встретимся у метро в семь.", "Мне кажется, это не лучшая идея.",
        "Вчера посмотрел тот фильм, о котором ты говорил, и он правда хороший.", "Купи, пожалуйста, хлеба и молока по дороге.",
        "Отчёт будет готов к пятнице, если ничего не сломается.", "The meeting moved to Thursday, same time.",
        "Я отправил тебе файл на почту, проверь.", "Погода сегодня просто ужасная, весь день дождь.",
        "Если что, я на связи до вечера.", "Кстати, ты не забыл про день рождения Маши?", "Это лучший кофе в городе, честно.",
        "Не могу найти ключи уже полчаса.", "Посмотри, пожалуйста, когда будет минутка.", "Всё получилось, спасибо за помощь!",
        "We should try the new place on the corner.", "Поезд опаздывает минут на двадцать.", "У нас опять отключили горячую воду.",
        "Нужно ещё раз всё проверить перед отправкой.", "Звонил врач, анализы в порядке."
    ]
    static let emoji = ["🔥", "❤️", "😅", "🎉", "🤔", "🐮", "👀", "🙌"]
    static let links = ["https://example.com/article/42", "https://telenok.me", "example.org/docs?page=3"]
    static let captions = ["С прогулки", "Вот это закат 🔥", "Как тебе?", "Макет v2", "Смотри", "Ахах"]

    // MARK: - Photos

    /// Eight distinct camera-sized pictures (1280×960 JPEG), stored once in the account's media box as local resources,
    /// so the bubbles decode real images and nothing is fetched.
    private func preparePhotos() {
        guard self.photos.isEmpty else {
            return
        }
        let size = CGSize(width: 1280.0, height: 960.0)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        for index in 0 ..< 8 {
            let hue = CGFloat(index) / 8.0
            let image = renderer.image { context in
                let colors = [UIColor(hue: hue, saturation: 0.7, brightness: 0.9, alpha: 1.0).cgColor, UIColor(hue: hue + 0.1, saturation: 0.6, brightness: 0.4, alpha: 1.0).cgColor] as CFArray
                if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
                    context.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
                }
                for circle in 0 ..< 24 {
                    let radius = CGFloat(30 + (circle * 37 + index * 11) % 140)
                    let x = CGFloat((circle * 173 + index * 59) % Int(size.width))
                    let y = CGFloat((circle * 97 + index * 131) % Int(size.height))
                    UIColor(white: CGFloat(circle % 5) / 5.0, alpha: 0.35).setFill()
                    context.cgContext.fillEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2.0, height: radius * 2.0))
                }
            }
            guard let data = image.jpegData(compressionQuality: 0.85) else {
                continue
            }
            let resource = Noduvudu(fileId: Int64(9_000_000 + index), size: Int64(data.count))
            self.context.engine.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data, synchronous: true)
            self.photos.append(Vorolasak(dimensions: Vomigeto(width: Int32(size.width), height: Int32(size.height)), resource: resource, progressiveSizes: [], immediateThumbnailData: nil))
        }
    }

    private var nextImageId: Int64 = 1

    private func photo() -> Pelagif {
        let imageId = self.nextImageId
        self.nextImageId += 1
        var representation: [Vorolasak] = []
        if !self.photos.isEmpty {
            representation.append(self.pick(self.photos))
        }
        return Pelagif(imageId: Tufesofu.Id(namespace: Namespaces.Media.LocalImage, id: imageId), representations: representation, immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
    }

    // MARK: - Randomness

    private func unit() -> Double {
        return self.rng.unit()
    }

    private func chance(_ p: Double) -> Bool {
        return self.unit() < p
    }

    private func int(below upper: Int) -> Int {
        guard upper > 0 else {
            return 0
        }
        return min(upper - 1, Int(self.unit() * Double(upper)))
    }

    private func pick<T>(_ values: [T]) -> T {
        return values[self.int(below: values.count)]
    }
}

/// A small seeded generator (SplitMix64), so every launch builds the same chat.
struct SplitMix {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed
    }

    mutating func next() -> UInt64 {
        self.state &+= 0x9E3779B97F4A7C15
        var z = self.state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func unit() -> Double {
        return Double(self.next() >> 11) / Double(1 << 53)
    }
}
