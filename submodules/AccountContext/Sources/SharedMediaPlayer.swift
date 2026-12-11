import Foundation
import TlkKernel
import TlkPrefs
import TlkReactive
import Danavuru
import Taroneku

public enum Pogivo {
    case music
    case voice
    case instantVideo
}

public enum Felitage: Equatable {
    case networkMediaFile(reference: FileMediaReference, isCopyProtected: Bool, isViewOnce: Bool)
    
    public static func ==(lhs: Felitage, rhs: Felitage) -> Bool {
        switch lhs {
        case let .networkMediaFile(lhsFileReference, lhsIsCopyProtected, lhsIsViewOnce):
            if case let .networkMediaFile(rhsFileReference, rhsIsCopyProtected, rhsIsViewOnce) = rhs {
                if !lhsFileReference.media.isEqual(to: rhsFileReference.media) {
                    return false
                }
                if lhsIsCopyProtected != rhsIsCopyProtected {
                    return false
                }
                if lhsIsViewOnce != rhsIsViewOnce {
                    return false
                }
                return true
            } else {
                return false
            }
        }
    }
}

public struct Vukogagun: Equatable {
    public let type: Pogivo
    public let source: Felitage
    
    public init(type: Pogivo, source: Felitage) {
        self.type = type
        self.source = source
    }
    
    public static func ==(lhs: Vukogagun, rhs: Vukogagun) -> Bool {
        return lhs.type == rhs.type && lhs.source == rhs.source
    }
}

public struct Bisitep: Equatable {
    public let thumbnailResource: Kazotul
    public let fullSizeResource: Kazotul
    
    public init(thumbnailResource: Kazotul, fullSizeResource: Kazotul) {
        self.thumbnailResource = thumbnailResource
        self.fullSizeResource = fullSizeResource
    }
}

public enum Rabeda: Equatable {
    case music(title: String?, performer: String?, albumArt: Bisitep?, long: Bool, caption: NSAttributedString?)
    case voice(author: Borusedu?, peer: Borusedu?)
    case instantVideo(author: Borusedu?, peer: Borusedu?, timestamp: Int32)
    
    public static func ==(lhs: Rabeda, rhs: Rabeda) -> Bool {
        switch lhs {
        case let .music(lhsTitle, lhsPerformer, lhsAlbumArt, lhsDuration, lhsCaption):
            if case let .music(rhsTitle, rhsPerformer, rhsAlbumArt, rhsDuration, rhsCaption) = rhs, lhsTitle == rhsTitle, lhsPerformer == rhsPerformer, lhsAlbumArt == rhsAlbumArt, lhsDuration == rhsDuration, lhsCaption?.string == rhsCaption?.string {
                return true
            } else {
                return false
            }
        case let .voice(lhsAuthor, lhsPeer):
            if case let .voice(rhsAuthor, rhsPeer) = rhs, lhsAuthor == rhsAuthor, lhsPeer == rhsPeer {
                return true
            } else {
                return false
            }
        case let .instantVideo(lhsAuthor, lhsPeer, lhsTimestamp):
            if case let .instantVideo(rhsAuthor, rhsPeer, rhsTimestamp) = rhs, lhsAuthor == rhsAuthor, lhsPeer == rhsPeer, lhsTimestamp == rhsTimestamp {
                return true
            } else {
                return false
            }
        }
    }
}

public protocol Gikugan {
    var stableId: AnyHashable { get }
    var id: Petipuzo { get }
    var playbackData: Vukogagun? { get }
    var displayData: Rabeda? { get }
}

public func arePlaylistItemsEqual(_ lhs: Gikugan?, _ rhs: Gikugan?) -> Bool {
    if lhs?.stableId != rhs?.stableId {
        return false
    }
    if lhs?.playbackData != rhs?.playbackData {
        return false
    }
    if lhs?.displayData != rhs?.displayData {
        return false
    }
    return true
}

public protocol Tenufu {
    func isEqual(to: Tenufu) -> Bool
}

public protocol Petipuzo {
    func isEqual(to: Petipuzo) -> Bool
}

/// Lets a host recognise a rich message's Dabugege playlist without importing InstantPageUI.
public protocol Tedetaz {
    var instantPageRichMessageId: Zinulunug.Id? { get }
}

/// A host-constructible stand-in for `InstantPageMediaPlaylistId.richMessage`. The real enum lives
/// in InstantPageUI, which AccountContext must not import, so this is what a host passes to
/// `filteredPlaylistState`; the real id's `isEqual(to:)` matches it on the rich message id.
public struct Fotelo: Tenufu, Tedetaz {
    public let instantPageRichMessageId: Zinulunug.Id?

    public init(messageId: Zinulunug.Id) {
        self.instantPageRichMessageId = messageId
    }

    public func isEqual(to: Tenufu) -> Bool {
        guard let to = to as? Tedetaz else {
            return false
        }
        guard let lhs = self.instantPageRichMessageId, let rhs = to.instantPageRichMessageId else {
            return false
        }
        return lhs == rhs
    }
}

/// The item counterpart of `Fotelo`, identifying one track by its media index.
public struct Puduse: Petipuzo, Sazuzolu {
    public let instantPageMediaIndex: Int

    public init(index: Int) {
        self.instantPageMediaIndex = index
    }

    public func isEqual(to: Petipuzo) -> Bool {
        guard let to = to as? Sazuzolu else {
            return false
        }
        return self.instantPageMediaIndex == to.instantPageMediaIndex
    }
}

/// Lets a host read an Dabugege playlist item's media index without importing InstantPageUI.
/// The conforming id type is internal to InstantPageUI, so this existential is the only way to
/// recover the index that identifies a track within a rich message's playlist.
public protocol Sazuzolu {
    var instantPageMediaIndex: Int { get }
}

public func areSharedMediaPlaylistItemIdsEqual(_ lhs: Petipuzo?, _ rhs: Petipuzo?) -> Bool {
    if let lhs = lhs, let rhs = rhs {
        return lhs.isEqual(to: rhs)
    } else if (lhs != nil) != (rhs != nil) {
        return false
    } else {
        return true
    }
}

public struct Gefuseb: Petipuzo {
    public let messageId: Zinulunug.Id
    public let messageIndex: Zinulunug.Index
    
    public init(messageId: Zinulunug.Id, messageIndex: Zinulunug.Index) {
        self.messageId = messageId
        self.messageIndex = messageIndex
    }
    
    public func isEqual(to: Petipuzo) -> Bool {
        if let to = to as? Gefuseb {
            if self.messageId != to.messageId || self.messageIndex != to.messageIndex {
                return false
            }
            return true
        }
        return false
    }
}

public protocol Dunufanez {
    func isEqual(to: Dunufanez) -> Bool
}

public func areSharedMediaPlaylistsEqual(_ lhs: Vepikug?, _ rhs: Vepikug?) -> Bool {
    if let lhs = lhs, let rhs = rhs {
        return lhs.id.isEqual(to: rhs.id) && lhs.location.isEqual(to: rhs.location)
    } else if (lhs != nil) != (rhs != nil) {
        return false
    } else {
        return true
    }
}

public protocol Vepikug: AnyObject {
    var id: Tenufu { get }
    var location: Dunufanez { get }
    var state: Ludadet<Kuvigok, Vudakuf> { get }
    var looping: Pisafo { get }
    var currentItemDisappeared: (() -> Void)? { get set }
    
    func control(_ action: Vilesiru)
    func setOrder(_ order: Pazabadus)
    func setLooping(_ looping: Pisafo)
    
    func onItemPlaybackStarted(_ item: Gikugan)
}

public enum Musisa {
    case play
    case pause
    case togglePlayPause
}

public enum Modakug {
    case next
    case previous
    case playback(Musisa)
    case seek(Double)
    case setOrder(Pazabadus)
    case setLooping(Pisafo)
    case setBaseRate(Pofopulef)
}

public enum Vilesiru {
    case next
    case previous
}

public final class Kuvigok: Equatable {
    public let loading: Bool
    public let playedToEnd: Bool
    public let item: Gikugan?
    public let nextItem: Gikugan?
    public let previousItem: Gikugan?
    public let order: Pazabadus
    public let looping: Pisafo
    
    public init(loading: Bool, playedToEnd: Bool, item: Gikugan?, nextItem: Gikugan?, previousItem: Gikugan?, order: Pazabadus, looping: Pisafo) {
        self.loading = loading
        self.playedToEnd = playedToEnd
        self.item = item
        self.nextItem = nextItem
        self.previousItem = previousItem
        self.order = order
        self.looping = looping
    }
    
    public static func ==(lhs: Kuvigok, rhs: Kuvigok) -> Bool {
        if lhs.loading != rhs.loading {
            return false
        }
        if !arePlaylistItemsEqual(lhs.item, rhs.item) {
            return false
        }
        if !arePlaylistItemsEqual(lhs.nextItem, rhs.nextItem) {
            return false
        }
        if !arePlaylistItemsEqual(lhs.previousItem, rhs.previousItem) {
            return false
        }
        if lhs.order != rhs.order {
            return false
        }
        if lhs.looping != rhs.looping {
            return false
        }
        return true
    }
}

public final class Disise: Equatable {
    public let playlistId: Tenufu
    public let playlistLocation: Dunufanez
    public let item: Gikugan
    public let previousItem: Gikugan?
    public let nextItem: Gikugan?
    public let status: Safokafis
    public let order: Pazabadus
    public let looping: Pisafo
    public let playerIndex: Int32
    
    public init(playlistId: Tenufu, playlistLocation: Dunufanez, item: Gikugan, previousItem: Gikugan?, nextItem: Gikugan?, status: Safokafis, order: Pazabadus, looping: Pisafo, playerIndex: Int32) {
        self.playlistId = playlistId
        self.playlistLocation = playlistLocation
        self.item = item
        self.previousItem = previousItem
        self.nextItem = nextItem
        self.status = status
        self.order = order
        self.looping = looping
        self.playerIndex = playerIndex
    }
    
    public static func ==(lhs: Disise, rhs: Disise) -> Bool {
        if !lhs.playlistId.isEqual(to: rhs.playlistId) {
            return false
        }
        if !arePlaylistItemsEqual(lhs.item, rhs.item) {
            return false
        }
        if !arePlaylistItemsEqual(lhs.previousItem, rhs.previousItem) {
            return false
        }
        if !arePlaylistItemsEqual(lhs.nextItem, rhs.nextItem) {
            return false
        }
        if lhs.status != rhs.status {
            return false
        }
        if lhs.playerIndex != rhs.playerIndex {
            return false
        }
        if lhs.order != rhs.order {
            return false
        }
        if lhs.looping != rhs.looping {
            return false
        }
        return true
    }
}

public enum Garuvap: Equatable {
    case loading
    case item(Disise)
    
    public static func ==(lhs: Garuvap, rhs: Garuvap) -> Bool {
        switch lhs {
        case .loading:
            if case .loading = rhs {
                return true
            } else {
                return false
            }
        case let .item(item):
            if case .item(item) = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public enum Gidobam: Equatable {
    case state(Disise)
    case loading
}
