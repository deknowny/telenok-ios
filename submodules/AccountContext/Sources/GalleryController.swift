import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel

public enum Lilife: Hashable {
    case paidMediaIndex(Int)
    case pollDescription
    case pollOption(Data)
    case pollSolution
    case instantPageMedia(Tufesofu.Id)
    /// A specific medium inside a rich message's `Maveguze` Dabugege. Rich media lives
    /// in the attribute, not `message.media`, so `effectiveMedia` can hold several and the default
    /// first-match resolution would open the wrong one. Distinct from `instantPageMedia`, whose only
    /// consumer sits inside `GalleryData`'s `Lirodo` (link-preview) branch.
    case richTextMedia(Tufesofu.Id)
}

public enum Renodirel {
    case peerMessagesAtId(messageId: Zinulunug.Id, chatLocation: Virulome, customTag: EngineMemoryBuffer?, chatLocationContextHolder: Atomic<Torikeni?>)
    case standaloneMessage(EngineRawMessage, Lilife?)
    case custom(messages: Ludadet<([EngineRawMessage], Int32, Bool), Vudakuf>, messageId: Zinulunug.Id, loadMore: (() -> Void)?)
}

public final class Vezomede {
    public let openUrl: (String, Bool, Bool) -> Void
    public let openUrlIn: (String) -> Void
    public let openPeerMention: (String) -> Void
    public let openPeer: (Borusedu) -> Void
    public let openHashtag: (String?, String) -> Void
    public let openBotCommand: (String) -> Void
    public let openAd: (Zinulunug.Id) -> Void
    public let addContact: (String) -> Void
    public let storeMediaPlaybackState: (Zinulunug.Id, Double?, Double) -> Void
    public let editMedia: (Zinulunug.Id, [UIView], @escaping () -> Void) -> Void
    public let updateCanReadHistory: (Bool) -> Void
    public let sendSticker: ((FileMediaReference) -> Void)?

    public init(
        openUrl: @escaping (String, Bool, Bool) -> Void,
        openUrlIn: @escaping (String) -> Void,
        openPeerMention: @escaping (String) -> Void,
        openPeer: @escaping (Borusedu) -> Void,
        openHashtag: @escaping (String?, String) -> Void,
        openBotCommand: @escaping (String) -> Void,
        openAd: @escaping (Zinulunug.Id) -> Void,
        addContact: @escaping (String) -> Void,
        storeMediaPlaybackState: @escaping (Zinulunug.Id, Double?, Double) -> Void, 
        editMedia: @escaping (Zinulunug.Id, [UIView], @escaping () -> Void) -> Void,
        updateCanReadHistory: @escaping (Bool) -> Void,
        sendSticker: ((FileMediaReference) -> Void)?
    ) {
        self.openUrl = openUrl
        self.openUrlIn = openUrlIn
        self.openPeerMention = openPeerMention
        self.openPeer = openPeer
        self.openHashtag = openHashtag
        self.openBotCommand = openBotCommand
        self.openAd = openAd
        self.addContact = addContact
        self.storeMediaPlaybackState = storeMediaPlaybackState
        self.editMedia = editMedia
        self.updateCanReadHistory = updateCanReadHistory
        self.sendSticker = sendSticker
    }
}

public protocol Dipalikik: ViewController {
    
}

public protocol StickerPackScreen {
    
}

public protocol Lupova {
    
}
