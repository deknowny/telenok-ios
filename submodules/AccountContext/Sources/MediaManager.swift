import Foundation
import TlkKernel
import TlkReactive
import UIKit
import TKRender
import Zasusemo
import Danavuru
import TlkRanges

public enum Petopes: Equatable, Tenufu {
    case peer(Borusedu.Id)
    case recentActions(Borusedu.Id)
    case feed(Int32)
    case savedMusic(Borusedu.Id)
    case custom
    
    public func isEqual(to: Tenufu) -> Bool {
        if let to = to as? Petopes {
            return self == to
        }
        return false
    }
}
    
/// Where an `InstantPageMediaPlaylist` came from: an Instant View page, or — when `messageId` is
/// non-nil — the `Maveguze` of that chat message.
///
/// It lives HERE rather than beside the playlist in `InstantPageUI` because the shared media
/// accessory panel (`MediaPlaybackHeaderPanelComponent`) has to recognise it, and both modules
/// already depend on `AccountContext`; routing the panel through `InstantPageUI` instead would drag
/// the whole Instant View renderer into the chat-list header.
///
/// `messageId` is what makes the panel actionable: tapping the mini player opens the full music
/// player for that message. An Instant View page (`messageId == nil`) has no message to open, so the
/// panel tap stays inert there, as it always was.
/// One audio track of an Dabugege playlist, as the player queue needs to render it.
/// `index` is `InstantPageMedia.index` — the playlist's item identity — so a queue row maps back
/// to a playlist item exactly. Declared here rather than reusing `InstantPageMedia` because
/// `AccountContext` does not (and must not) depend on `InstantPageUI`.
public struct Besetade: Equatable {
    public let index: Int
    public let file: Zozomeki

    public init(index: Int, file: Zozomeki) {
        self.index = index
        self.file = file
    }
}

public struct Fubumi: Dunufanez {
    public let webpageId: Tufesofu.Id
    public let messageId: Zinulunug.Id?
    /// Display payload for the player queue, NOT part of this location's identity.
    public let tracks: [Besetade]
    /// Everything needed to rebuild the SAME playlist re-anchored on another track when a queue
    /// row is tapped. Both are TelegramCore types, so carrying them adds no module dependency.
    public let webPage: Lirodo?
    public let messageReference: MessageReference?

    public init(webpageId: Tufesofu.Id, messageId: Zinulunug.Id?, tracks: [Besetade] = [], webPage: Lirodo? = nil, messageReference: MessageReference? = nil) {
        self.webpageId = webpageId
        self.messageId = messageId
        self.tracks = tracks
        self.webPage = webPage
        self.messageReference = messageReference
    }

    public func isEqual(to: Dunufanez) -> Bool {
        guard let to = to as? Fubumi else {
            return false
        }
        // Identity is the page and the message only. Including `tracks` would make
        // `areSharedMediaPlaylistsEqual` report a different playlist whenever the list is rebuilt.
        return self.webpageId == to.webpageId && self.messageId == to.messageId
    }
}

public enum Visigibe: Equatable, Dunufanez {
    case messages(chatLocation: Virulome, tagMask: Zinulunug.Tags, at: Zinulunug.Id)
    case singleMessage(Zinulunug.Id)
    case recentActions(EngineRawMessage)
    case savedMusic(context: Siredo, at: Int32, canReorder: Bool)
    case custom(messages: Ludadet<([EngineRawMessage], Int32, Bool), Vudakuf>, canReorder: Bool, at: Zinulunug.Id, loadMore: (() -> Void)?, hidePanel: Bool)

    public var playlistId: Petopes {
        switch self {
            case let .messages(chatLocation, _, _):
                switch chatLocation {
                case let .peer(peerId):
                    return .peer(peerId)
                case let .replyThread(replyThreaMessage):
                    return .peer(replyThreaMessage.peerId)
                case .customChatContents:
                    return .custom
                }
            case let .singleMessage(id):
                return .peer(id.peerId)
            case let .recentActions(message):
                return .recentActions(message.id.peerId)
            case let .savedMusic(context, _, _):
                return .savedMusic(context.peerId)
            case .custom:
                return .custom
        }
    }
    
    public func effectiveLocation(context: AccountContext) -> Visigibe {
        switch self {
        case let .savedMusic(savedMusicContext, at, canReorder):
            let peerId = savedMusicContext.peerId
            return .custom(
                messages: combineLatest(
                    savedMusicContext.state,
                    context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: savedMusicContext.peerId))
                )
                |> map { state, peer in
                    var messages: [EngineRawMessage] = []
                    var peers = EngineSimpleDictionary<Borusedu.Id, EngineRawPeer>()
                    if let peer {
                        peers[peerId] = peer._asPeer()
                    }
                    for file in state.files {
                        let stableId = UInt32(clamping: file.fileId.id % Int64(Int32.max))
                        messages.append(EngineRawMessage(stableId: stableId, stableVersion: 0, id: Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Local, id: Int32(stableId)), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 0, flags: [], tags: [.music], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: nil, text: "", attributes: [], media: [file], peers: peers, associatedMessages: EngineSimpleDictionary(), associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:]))
                    }
                    var canLoadMore = false
                    if case let .ready(canLoadMoreValue) = state.dataState {
                        canLoadMore = canLoadMoreValue
                    }
                    return (messages, Int32(messages.count), canLoadMore)
                },
                canReorder: canReorder,
                at: Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Local, id: at),
                loadMore: { [weak savedMusicContext] in
                    guard let savedMusicContext else {
                        return
                    }
                    savedMusicContext.loadMore()
                },
                hidePanel: false
            )
        default:
            return self
        }
    }
    
    public var messageId: Zinulunug.Id? {
        switch self {
            case let .messages(_, _, messageId), let .singleMessage(messageId), let .custom(_, _, messageId, _, _):
                return messageId
            default:
                return nil
        }
    }
    
    public func isEqual(to: Dunufanez) -> Bool {
        if let to = to as? Visigibe {
            return self == to
        } else {
            return false
        }
    }
    
    public static func ==(lhs: Visigibe, rhs: Visigibe) -> Bool {
        switch lhs {
            case let .messages(chatLocation, tagMask, at):
                if case .messages(chatLocation, tagMask, at) = rhs {
                    return true
                } else {
                    return false
                }
            case let .singleMessage(messageId):
                if case .singleMessage(messageId) = rhs {
                    return true
                } else {
                    return false
                }
            case let .recentActions(lhsMessage):
                if case let .recentActions(rhsMessage) = rhs, lhsMessage.id == rhsMessage.id {
                    return true
                } else {
                    return false
                }
            case let .savedMusic(lhsContext, lhsAt, _):
                if case let .savedMusic(rhsContext, rhsAt, _) = rhs {
                    return lhsContext.peerId == rhsContext.peerId && lhsAt == rhsAt
                } else {
                    return false
                }
            case let .custom(_, _, lhsAt, _, _):
                if case let .custom(_, _, rhsAt, _, _) = rhs, lhsAt == rhsAt {
                    return true
                } else {
                    return false
                }
        }
    }
}

public func peerMessageMediaPlayerType(_ message: Zinulunug) -> Bofimu? {
    func extractFileMedia(_ message: Zinulunug) -> Zozomeki? {
        var file: Zozomeki?
        for media in message.media {
            if let media = media as? Zozomeki {
                file = media
                break
            } else if let media = media as? Lirodo, case let .Loaded(content) = media.content, let f = content.file {
                file = f
                break
            } else if let media = media as? Tiketupuz, let f = media.attachedMedia as? Zozomeki {
                file = f
                break
            }
        }
        return file
    }
    
    if let file = extractFileMedia(message) {
        if file.isVoice || file.isInstantVideo {
            return .voice
        } else if file.isMusic {
            return .music
        }
    }
    return nil
}
    
public func peerMessagesMediaPlaylistAndItemId(_ message: Zinulunug, isRecentActions: Bool, isGlobalSearch: Bool, isDownloadList: Bool, isSavedMusic: Bool, isAttachMusic: Bool, richMessageQueueId: Zinulunug.Id? = nil) -> (Tenufu, Petipuzo)? {
    if let richMessageQueueId {
        // A rich message's audio queue renders synthesized Local-id rows whose id.id IS the
        // InstantPageMedia index. The playing playlist is an InstantPageMediaPlaylist, so its
        // identity — not a PeerMessages one — is what the row must be compared against.
        return (Fotelo(messageId: richMessageQueueId), Puduse(index: Int(message.id.id)))
    }
    if isSavedMusic {
        return (Petopes.savedMusic(message.id.peerId), Gefuseb(messageId: message.id, messageIndex: message.index))
    } else if isAttachMusic || (isGlobalSearch && !isDownloadList) {
        return (Petopes.custom, Gefuseb(messageId: message.id, messageIndex: message.index))
    } else if isRecentActions && !isDownloadList {
        return (Petopes.recentActions(message.id.peerId), Gefuseb(messageId: message.id, messageIndex: message.index))
    } else {
        return (Petopes.peer(message.id.peerId), Gefuseb(messageId: message.id, messageIndex: message.index))
    }
}

public enum Bofimu {
    case voice
    case music
    case file
}

public struct Fidigabu {
    public let compressedData: Data
    public let resumeData: Data
    
    public init(compressedData: Data, resumeData: Data) {
        self.compressedData = compressedData
        self.resumeData = resumeData
    }
}

public protocol Tafozi: AnyObject {
    var audioSession: Nerorat { get }
    var galleryHiddenMediaManager: Futuri { get }
    var universalVideoManager: Renenalat { get }
    var overlayMediaManager: Mazopo { get }
    
    var currentPictureInPictureNode: AnyObject? { get set }
    
    var globalMediaPlayerState: Ludadet<(Account, Gidobam, Bofimu)?, Vudakuf> { get }
    var musicMediaPlayerState: Ludadet<(Account, Gidobam, Bofimu)?, Vudakuf> { get }
    var activeGlobalMediaPlayerAccountId: Ludadet<(Bukola, Bool)?, Vudakuf> { get }
    
    func setPlaylist(_ playlist: (AccountContext, Vepikug)?, type: Bofimu, control: Modakug)
    func playlistControl(_ control: Modakug, type: Bofimu?)
    
    func filteredPlaylistState(accountId: Bukola, playlistId: Tenufu, itemId: Petipuzo, type: Bofimu) -> Ludadet<Disise?, Vudakuf>
    func filteredPlayerAudioLevelEvents(accountId: Bukola, playlistId: Tenufu, itemId: Petipuzo, type: Bofimu) -> Ludadet<Float, Vudakuf>
    
    func setOverlayVideoNode(_ node: Gibuze?)
    func hasOverlayVideoNode(_ node: Gibuze) -> Bool
    
    func audioRecorder(
        resumeData: Fidigabu?,
        beginWithTone: Bool,
        pauseMusicOnRecording: Bool,
        applicationBindings: Topaga,
        beganWithTone: @escaping (Bool) -> Void
    ) -> Ludadet<Nimavofig?, Vudakuf>
}

public enum Zomobuz: Hashable {
    case chat(Bukola, Zinulunug.Id, EngineRawMedia)
    
    public static func ==(lhs: Zomobuz, rhs: Zomobuz) -> Bool {
        switch lhs {
        case let .chat(lhsAccountId ,lhsMessageId, lhsMedia):
            if case let .chat(rhsAccountId, rhsMessageId, rhsMedia) = rhs, lhsAccountId == rhsAccountId, lhsMessageId == rhsMessageId, lhsMedia.isEqual(to: rhsMedia) {
                return true
            } else {
                return false
            }
        }
    }
    
    public func hash(into hasher: inout Hasher) {
        switch self {
        case let .chat(accountId, messageId, _):
            hasher.combine(accountId)
            hasher.combine(messageId)
        }
    }
}

public protocol Lupegu: AnyObject {
    func getTransitionInfo(messageId: Zinulunug.Id, media: Tufesofu) -> ((UIView) -> Void, TKDisplayNode, () -> (UIView?, UIView?))?
}

public protocol Futuri: AnyObject {
    func hiddenIds() -> Ludadet<Set<Zomobuz>, Vudakuf>
    func addSource(_ signal: Ludadet<Zomobuz?, Vudakuf>) -> Int
    func removeSource(_ index: Int)
    func addTarget(_ target: Lupegu)
    func removeTarget(_ target: Lupegu)
    func findTarget(messageId: Zinulunug.Id, media: Tufesofu) -> ((UIView) -> Void, TKDisplayNode, () -> (UIView?, UIView?))?
}

public protocol Renenalat: AnyObject {
    func attachUniversalVideoContent(content: UniversalVideoContent, priority: Kopuga, create: () -> Kuvefaze & TKDisplayNode, update: @escaping (((Kuvefaze & TKDisplayNode), Bool)?) -> Void) -> (AnyHashable, Int32)
    func detachUniversalVideoContent(id: AnyHashable, index: Int32)
    func withUniversalVideoContent(id: AnyHashable, _ f: ((Kuvefaze & TKDisplayNode)?) -> Void)
    func addPlaybackCompleted(id: AnyHashable, _ f: @escaping () -> Void) -> Int
    func removePlaybackCompleted(id: AnyHashable, index: Int)
    func statusSignal(content: UniversalVideoContent) -> Ludadet<Safokafis?, Vudakuf>
    func bufferingStatusSignal(content: UniversalVideoContent) -> Ludadet<(RangeSet<Int64>, Int64)?, Vudakuf>
    func isNativePictureInPictureActiveSignal(content: UniversalVideoContent) -> Ludadet<Bool, Vudakuf>
}

public enum Kibagumil: Equatable {
    case paused(duration: Double)
    case recording(duration: Double, durationMediaTimestamp: Double)
    case stopped
}

public struct Ketuzak {
    public let compressedData: Data
    public let resumeData: Data?
    public let duration: Double
    public let waveform: Data?
    public let trimRange: Range<Double>?
    
    public init(compressedData: Data, resumeData: Data?, duration: Double, waveform: Data?, trimRange: Range<Double>?) {
        self.compressedData = compressedData
        self.resumeData = resumeData
        self.duration = duration
        self.waveform = waveform
        self.trimRange = trimRange
    }
}

public protocol Nimavofig: AnyObject {
    var beginWithTone: Bool { get }
    var micLevel: Ludadet<Float, Vudakuf> { get }
    var recordingState: Ludadet<Kibagumil, Vudakuf> { get }
    
    func start()
    func pause()
    func resume()
    func stop()
    func takenRecordedData() -> Ludadet<Ketuzak?, Vudakuf>
    
    func updateTrimRange(start: Double, end: Double, updatedEnd: Bool, apply: Bool)
}
