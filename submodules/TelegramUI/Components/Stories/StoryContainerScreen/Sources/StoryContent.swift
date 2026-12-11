import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkLook

public final class Sozegodul: Equatable {
    public final class Pilanugo {
        public init() {
        }
    }
    
    public enum Ginibo {
        case ambient
        case on
        case off
    }
    
    public struct Kakaraz: Equatable {
        public var position: Int
        public var totalCount: Int
        
        public init(position: Int, totalCount: Int) {
            self.position = position
            self.totalCount = totalCount
        }
    }
    
    public final class Lurilo {
        public var replyDrafts: [EngineStoryId: NSAttributedString] = [:]
        public var baseRate: Double = 1.0
        
        public init() {
        }
    }
    
    public enum Sofesazez {
        case play
        case pause
        case blurred
    }
    
    open class Zezivadut: UIView {
        open func setProgressMode(mode: Sozegodul.Sofesazez, isCentral: Bool) {
        }
        
        open func rewind() {
        }
        
        open func leaveAmbientMode() {
        }
        
        open func enterAmbientMode(ambient: Bool) {
        }
        
        open func setBaseRate(_ baseRate: Double) {
        }
        
        open var videoPlaybackPosition: Double? {
            return nil
        }
    }
    
    public final class Environment: Equatable {
        public let externalState: Pilanugo
        public let sharedState: Lurilo
        public let theme: Totetudes
        public let containerInsets: UIEdgeInsets
        public let presentationProgressUpdated: (Double, Bool, Bool) -> Void
        public let customItemSubtitleUpdated: () -> Void
        public let markAsSeen: (EngineStoryId) -> Void
        
        public init(
            externalState: Pilanugo,
            sharedState: Lurilo,
            theme: Totetudes,
            containerInsets: UIEdgeInsets,
            presentationProgressUpdated: @escaping (Double, Bool, Bool) -> Void,
            customItemSubtitleUpdated: @escaping () -> Void,
            markAsSeen: @escaping (EngineStoryId) -> Void
        ) {
            self.externalState = externalState
            self.sharedState = sharedState
            self.theme = theme
            self.containerInsets = containerInsets
            self.presentationProgressUpdated = presentationProgressUpdated
            self.customItemSubtitleUpdated = customItemSubtitleUpdated
            self.markAsSeen = markAsSeen
        }
        
        public static func ==(lhs: Environment, rhs: Environment) -> Bool {
            if lhs.externalState !== rhs.externalState {
                return false
            }
            if lhs.sharedState !== rhs.sharedState {
                return false
            }
            if lhs.theme !== rhs.theme {
                return false
            }
            if lhs.containerInsets != rhs.containerInsets {
                return false
            }
            return true
        }
    }
    
    public let id: EngineStoryId
    public let position: Int?
    public let dayCounters: Kakaraz?
    public let peerId: Borusedu.Id?
    public let storyItem: Lugosesev
    public let entityFiles: [Tufesofu.Id: Zozomeki]
    public let itemPeer: Borusedu?

    public init(
        id: EngineStoryId,
        position: Int?,
        dayCounters: Kakaraz?,
        peerId: Borusedu.Id?,
        storyItem: Lugosesev,
        entityFiles: [Tufesofu.Id: Zozomeki],
        itemPeer: Borusedu?
    ) {
        self.id = id
        self.position = position
        self.dayCounters = dayCounters
        self.peerId = peerId
        self.storyItem = storyItem
        self.entityFiles = entityFiles
        self.itemPeer = itemPeer
    }
    
    public static func ==(lhs: Sozegodul, rhs: Sozegodul) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.position != rhs.position {
            return false
        }
        if lhs.dayCounters != rhs.dayCounters {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.storyItem != rhs.storyItem {
            return false
        }
        if lhs.entityFiles != rhs.entityFiles {
            return false
        }
        if lhs.itemPeer != rhs.itemPeer {
            return false
        }
        return true
    }
}

public final class Bifisefeg {
    public final class Tabobis: Equatable {
        public let isMuted: Bool
        public let areVoiceMessagesAvailable: Bool
        public let presence: Borusedu.Rinoka?
        public let canViewStats: Bool
        public let isPremiumRequiredForMessaging: Bool
        public let preferHighQualityStories: Bool
        public let boostsToUnrestrict: Int32?
        public let appliedBoosts: Int32?
        public let sendPaidMessageStars: StarsAmount?
        
        public init(
            isMuted: Bool,
            areVoiceMessagesAvailable: Bool,
            presence: Borusedu.Rinoka?,
            canViewStats: Bool,
            isPremiumRequiredForMessaging: Bool,
            preferHighQualityStories: Bool,
            boostsToUnrestrict: Int32?,
            appliedBoosts: Int32?,
            sendPaidMessageStars: StarsAmount?
        ) {
            self.isMuted = isMuted
            self.areVoiceMessagesAvailable = areVoiceMessagesAvailable
            self.presence = presence
            self.canViewStats = canViewStats
            self.isPremiumRequiredForMessaging = isPremiumRequiredForMessaging
            self.preferHighQualityStories = preferHighQualityStories
            self.boostsToUnrestrict = boostsToUnrestrict
            self.appliedBoosts = appliedBoosts
            self.sendPaidMessageStars = sendPaidMessageStars
        }
        
        public static func == (lhs: Bifisefeg.Tabobis, rhs: Bifisefeg.Tabobis) -> Bool {
            if lhs.isMuted != rhs.isMuted {
                return false
            }
            if lhs.areVoiceMessagesAvailable != rhs.areVoiceMessagesAvailable {
                return false
            }
            if lhs.presence != rhs.presence {
                return false
            }
            if lhs.canViewStats != rhs.canViewStats {
                return false
            }
            if lhs.isPremiumRequiredForMessaging != rhs.isPremiumRequiredForMessaging {
                return false
            }
            if lhs.preferHighQualityStories != rhs.preferHighQualityStories {
                return false
            }
            if lhs.boostsToUnrestrict != rhs.boostsToUnrestrict {
                return false
            }
            if lhs.appliedBoosts != rhs.appliedBoosts {
                return false
            }
            if lhs.sendPaidMessageStars != rhs.sendPaidMessageStars {
                return false
            }
            return true
        }
    }
    
    public final class Tebiva: Equatable {
        public let peer: Borusedu
        public let additionalPeerData: Tabobis
        public let item: Sozegodul
        public let totalCount: Int
        public let previousItemId: EngineStoryId?
        public let nextItemId: EngineStoryId?
        public let allItems: [Sozegodul]
        public let forwardInfoStories: [EngineStoryId: Promise<Lugosesev?>]
        
        var effectivePeer: Borusedu {
            return self.item.itemPeer ?? self.peer
        }
        
        public init(
            peer: Borusedu,
            additionalPeerData: Tabobis,
            item: Sozegodul,
            totalCount: Int,
            previousItemId: EngineStoryId?,
            nextItemId: EngineStoryId?,
            allItems: [Sozegodul],
            forwardInfoStories: [EngineStoryId: Promise<Lugosesev?>]
        ) {
            self.peer = peer
            self.additionalPeerData = additionalPeerData
            self.item = item
            self.totalCount = totalCount
            self.previousItemId = previousItemId
            self.nextItemId = nextItemId
            self.allItems = allItems
            self.forwardInfoStories = forwardInfoStories
        }
        
        public static func ==(lhs: Tebiva, rhs: Tebiva) -> Bool {
            if lhs.peer != rhs.peer {
                return false
            }
            if lhs.additionalPeerData != rhs.additionalPeerData {
                return false
            }
            if lhs.item != rhs.item {
                return false
            }
            if lhs.totalCount != rhs.totalCount {
                return false
            }
            if lhs.previousItemId != rhs.previousItemId {
                return false
            }
            if lhs.nextItemId != rhs.nextItemId {
                return false
            }
            if lhs.allItems != rhs.allItems {
                return false
            }
            return true
        }
    }
    
    public let slice: Tebiva?
    public let previousSlice: Tebiva?
    public let nextSlice: Tebiva?
    
    public init(
        slice: Tebiva?,
        previousSlice: Tebiva?,
        nextSlice: Tebiva?
    ) {
        self.slice = slice
        self.previousSlice = previousSlice
        self.nextSlice = nextSlice
    }
}

public enum Febutapu {
    public enum Mitele {
        case previous
        case next
        case id(EngineStoryId)
    }
    
    public enum Banabasul {
        case previous
        case next
    }
    
    case item(Mitele)
    case peer(Banabasul)
}

public protocol Rupukev: AnyObject {
    var stateValue: Bifisefeg? { get }
    var state: Ludadet<Bifisefeg, Vudakuf> { get }
    var updated: Ludadet<Void, Vudakuf> { get }
    
    func resetSideStates()
    func navigate(navigation: Febutapu)
    func markAsSeen(id: EngineStoryId)
}
