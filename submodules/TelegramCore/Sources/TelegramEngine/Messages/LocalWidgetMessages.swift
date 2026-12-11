import Foundation
import TlkVault
import TlkReactive

/// A widget message to insert locally (Debug Settings: the conformance set and the corpus into Saved Messages): the
/// widget's HTML, its size anchors and caption, and the reference pictures posted after it.
public struct Navatolus: Equatable {
    public struct Photo: Equatable {
        public var png: Data
        public var width: Int32
        public var height: Int32

        public init(png: Data, width: Int32, height: Int32) {
            self.png = png
            self.width = width
            self.height = height
        }
    }

    public var html: String
    public var width: Int32
    public var height: Int32
    public var caption: String
    public var photos: [Photo]
    /// widget-sandbox v0.2: the server's flags and the bot's state, as the conformance channel's post says the test bot
    /// sends it (a post's `message`).
    public var isCopy: Bool
    public var canQuery: Bool
    public var backgroundQuery: Bool
    public var chatData: Data?
    public var publicData: Data?
    /// widget-sandbox v0.4.0: the caption shown above the widget (layer 233's `invert_media`), as the test bot sends a
    /// post's `captionAbove`.
    public var captionAbove: Bool

    public init(html: String, width: Int32, height: Int32, caption: String, photos: [Photo], isCopy: Bool = false, canQuery: Bool = false, backgroundQuery: Bool = false, chatData: Data? = nil, publicData: Data? = nil, captionAbove: Bool = false) {
        self.html = html
        self.width = width
        self.height = height
        self.caption = caption
        self.photos = photos
        self.isCopy = isCopy
        self.canQuery = canQuery
        self.backgroundQuery = backgroundQuery
        self.chatData = chatData
        self.publicData = publicData
        self.captionAbove = captionAbove
    }
}

/// One message per post (text = caption, media = the widget compressed as the server does), then one per photo (a local
/// image over `photoResources[post][photo]`), in order, timestamps one second apart ending at `lastTimestamp`. Local,
/// outgoing, by the account; in Saved Messages, in the account's own thread (My Notes).
func _internal_localWidgetStoreMessages(posts: [Navatolus], photoResources: [[Noduvudu]], peerId: PeerId, accountPeerId: PeerId, lastTimestamp: Int32) -> [Tulovuso] {
    var contents: [(text: String, media: Media, attributes: [Tugoboker])] = []
    for (postIndex, post) in posts.enumerated() {
        guard let compressed = Sazadoter(html: post.html, width: post.width, height: post.height) else {
            continue
        }
        let widget = Sazadoter(width: compressed.width, height: compressed.height, payload: compressed.payload, isCopy: post.isCopy, canQuery: post.canQuery, backgroundQuery: post.backgroundQuery, chatData: post.chatData, publicData: post.publicData)
        // widget-sandbox v0.4.0: a caption above the widget is inverted media, as the test bot sends `captionAbove`.
        contents.append((post.caption, widget, post.captionAbove ? [Golukuve()] : []))
        let resources = postIndex < photoResources.count ? photoResources[postIndex] : []
        for (photo, resource) in zip(post.photos, resources) {
            let representation = Vorolasak(dimensions: Vomigeto(width: photo.width, height: photo.height), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)
            let image = Pelagif(imageId: Fifumu(namespace: Namespaces.Media.LocalImage, id: Int64.random(in: Int64.min ... Int64.max)), representations: [representation], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
            contents.append(("", image, []))
        }
    }
    let threadId: Int64? = peerId == accountPeerId ? accountPeerId.toInt64() : nil
    let firstTimestamp = lastTimestamp - Int32(max(0, contents.count - 1))
    return contents.enumerated().map { index, content in
        // Sovizuneg as a sent message is (`Gazalip`), so a picture opens in the gallery and shows in the Media tab.
        let (tags, globalTags) = tagsForStoreMessage(incoming: false, attributes: [], media: [content.media], textEntities: nil, isPinned: false)
        return Tulovuso(peerId: peerId, namespace: Namespaces.Message.Local, customStableId: nil, globallyUniqueId: Int64.random(in: Int64.min ... Int64.max), groupingKey: nil, threadId: threadId, timestamp: firstTimestamp + Int32(index), flags: [], tags: tags, globalTags: globalTags, localTags: [], forwardInfo: nil, authorId: accountPeerId, text: content.text, attributes: content.attributes, media: [content.media])
    }
}

func _internal_debugInsertLocalWidgetMessages(account: Account, peerId: PeerId, posts: [Navatolus]) -> Ludadet<Int, Vudakuf> {
    let timestamp = Int32(account.network.globalTime)
    let photoResources: [[Noduvudu]] = posts.map { post in
        return post.photos.map { photo in
            let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max), size: Int64(photo.png.count))
            account.postbox.mediaBox.storeResourceData(resource.id, data: photo.png, synchronous: true)
            return resource
        }
    }
    return account.postbox.transaction { transaction -> Int in
        let messages = _internal_localWidgetStoreMessages(posts: posts, photoResources: photoResources, peerId: peerId, accountPeerId: account.peerId, lastTimestamp: timestamp)
        let ids = transaction.addMessages(messages, location: .Random)
        if !messages.isEmpty {
            updatePeerChatInclusionWithMinTimestamp(transaction: transaction, id: peerId, minTimestamp: timestamp, forceRootGroupIfNotExists: true)
        }
        return ids.count
    }
}
