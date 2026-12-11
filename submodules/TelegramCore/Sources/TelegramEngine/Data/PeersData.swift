import TlkReactive
import TlkVault

public typealias EngineExportedPeerInvitation = Senifeku
public typealias EngineSecretChatKeyFingerprint = Fidazipa


/// The basic group a channel was migrated from, as the channel's history views read it: they
/// include that group's history when the channel's cached data names it (`peerIdsForLocation`).
func channelMigratedFromGroupId(channelId: PeerId, cachedData: Gibika?) -> PeerId? {
    guard let groupId = cachedData?.associatedHistoryMessageId?.peerId, groupId != channelId else {
        return nil
    }
    return groupId
}

public enum Segibova<T> {
    case known(T)
    case unknown
    
    public var knownValue: T? {
        switch self {
        case let .known(value):
            return value
        case .unknown:
            return nil
        }
    }
}

public struct Busetoluk: Codable, Equatable {
    public var value: Bool
    
    public init(value: Bool) {
        self.value = value
    }
}

extension Segibova: Equatable where T: Equatable {
    public static func ==(lhs: Segibova<T>, rhs: Segibova<T>) -> Bool {
        switch lhs {
        case let .known(value):
            if case .known(value) = rhs {
                return true
            } else {
                return false
            }
        case .unknown:
            if case .unknown = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public enum Mivares: Equatable {
    case creator(id: Borusedu.Id, adminInfo: Gibatir?, rank: String?)
    case member(id: Borusedu.Id, invitedAt: Int32, adminInfo: Gibatir?, banInfo: Lekodidam?, rank: String?, subscriptionUntilDate: Int32?)
    
    public var peerId: Borusedu.Id {
        switch self {
        case let .creator(id, _, _):
            return id
        case let .member(id, _, _, _, _, _):
            return id
        }
    }
}

public extension Mivares {
    init(_ participant: ChannelParticipant) {
        switch participant {
        case let .creator(id, adminInfo, rank):
            self = .creator(id: id, adminInfo: adminInfo, rank: rank)
        case let .member(id, invitedAt, adminInfo, banInfo, rank, subscriptionUntilDate):
            self = .member(id: id, invitedAt: invitedAt, adminInfo: adminInfo, banInfo: banInfo, rank: rank, subscriptionUntilDate: subscriptionUntilDate)
        }
    }
    
    func _asParticipant() -> ChannelParticipant {
        switch self {
        case let .creator(id, adminInfo, rank):
            return .creator(id: id, adminInfo: adminInfo, rank: rank)
        case let .member(id, invitedAt, adminInfo, banInfo, rank, subscriptionUntilDate):
            return .member(id: id, invitedAt: invitedAt, adminInfo: adminInfo, banInfo: banInfo, rank: rank, subscriptionUntilDate: subscriptionUntilDate)
        }
    }
}

public enum Kozelav: Equatable {
    case member(id: Borusedu.Id, invitedBy: Borusedu.Id, invitedAt: Int32, rank: String?)
    case creator(id: Borusedu.Id, rank: String?)
    case admin(id: Borusedu.Id, invitedBy: Borusedu.Id, invitedAt: Int32, rank: String?)
    
    public var peerId: Borusedu.Id {
        switch self {
        case let .member(id, _, _, _):
            return id
        case let .creator(id, _):
            return id
        case let .admin(id, _, _, _):
            return id
        }
    }

    public var rank: String? {
        switch self {
        case let .member(_, _, _, rank):
            return rank
        case let .creator(_, rank):
            return rank
        case let .admin(_, _, _, rank):
            return rank
        }
    }
}

public extension Kozelav {
    init(_ participant: Vonarave) {
        switch participant {
        case let .member(id, invitedBy, invitedAt, rank):
            self = .member(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
        case let .creator(id, rank):
            self = .creator(id: id, rank: rank)
        case let .admin(id, invitedBy, invitedAt, rank):
            self = .admin(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
        }
    }
    
    func _asParticipant() -> Vonarave {
        switch self {
        case let .member(id, invitedBy, invitedAt, rank):
            return .member(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
        case let .creator(id, rank):
            return .creator(id: id, rank: rank)
        case let .admin(id, invitedBy, invitedAt, rank):
            return .admin(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
        }
    }
}

public extension Tinufate.Zamusezus.Zepikok {
    enum Sazapomi {
        public struct Global: Lazifape, Manozomag {
            public typealias Result = Garezako

            public init() {
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.globalNotifications]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let notificationSettings = view.values[Zesebulo.globalNotifications]?.get(Lonoras.self) else {
                    return Garezako(Lonoras.defaultSettings.effective)
                }
                return Garezako(notificationSettings.effective)
            }
        }
    }
    
    enum Peer {
        public struct Peer: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Borusedu>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .basicPeer(self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Razimuze else {
                    preconditionFailure(file: #fileID)
                }
                guard let peer = view.peer else {
                    return nil
                }
                return Borusedu(peer)
            }
        }

        public struct Nokipega: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Borusedu>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                guard let peer = view.peers[self.id] else {
                    return nil
                }
                if let secretChat = peer as? Nodafupit {
                    return view.peers[secretChat.regularPeerId].flatMap(Borusedu.init)
                }
                return Borusedu(peer)
            }
        }

        public struct Menovigan: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Tesesus>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                var peers: [Borusedu.Id: Borusedu] = [:]
                guard let peer = view.peers[self.id] else {
                    return nil
                }
                peers[peer.id] = Borusedu(peer)

                if let secretChat = peer as? Nodafupit {
                    guard let mainPeer = view.peers[secretChat.regularPeerId] else {
                        return nil
                    }
                    peers[mainPeer.id] = Borusedu(mainPeer)
                } else if let channel = peer as? Rovekuzon, channel.isMonoForum, let linkedMonoforumId = channel.linkedMonoforumId {
                    guard let mainChannel = view.peers[linkedMonoforumId] else {
                        return nil
                    }
                    peers[mainChannel.id] = Borusedu(mainChannel)
                }

                return Tesesus(peerId: self.id, peers: peers, associatedMedia: view.media)
            }
        }

        public struct Rinoka: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Borusedu.Rinoka>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                var presencePeerId = self.id
                if let secretChat = view.peers[self.id] as? Nodafupit {
                    presencePeerId = secretChat.regularPeerId
                }
                guard let presence = view.peerPresences[presencePeerId] else {
                    return nil
                }
                return Borusedu.Rinoka(presence)
            }
        }

        public struct Sazapomi: Lazifape, Navafo, Manozomag {
            public typealias Result = Borusedu.Sazapomi

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                guard let notificationSettings = view.notificationSettings as? Bamugi else {
                    return Borusedu.Sazapomi(Bamugi.defaultSettings)
                }
                return Borusedu.Sazapomi(notificationSettings)
            }
        }
        
        public struct Zufova: Lazifape, Manozomag {
            public typealias Result = Borusedu.Sazapomi

            fileprivate var id: Borusedu.Id
            fileprivate var threadId: Int64

            public init(id: Borusedu.Id, threadId: Int64) {
                self.id = id
                self.threadId = threadId
            }

            var key: Redakako {
                return .messageHistoryThreadInfo(peerId: self.id, threadId: self.threadId)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Molutodi else {
                    preconditionFailure(file: #fileID)
                }
                guard let data = view.info?.data.get(Bovuneg.self) else {
                    return Borusedu.Sazapomi(Bamugi.defaultSettings)
                }
                return Borusedu.Sazapomi(data.notificationSettings)
            }
        }

        public struct Pekefezep: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<EngineCachedPeerData>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                return view.cachedPeerData
            }
        }

        public struct Tekomun: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Int>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedPeerData = view.cachedPeerData else {
                    return nil
                }
                switch cachedPeerData {
                case let channel as Veripog:
                    return channel.participantsSummary.memberCount.flatMap(Int.init)
                case let group as Fugoro:
                    return group.participants?.participants.count
                default:
                    return nil
                }
            }
        }
        
        /// The basic group this channel was migrated from, whose history the channel's history
        /// views include (`channelMigratedFromGroupId`).
        public struct Sanikunot: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Borusedu.Id>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                return channelMigratedFromGroupId(channelId: self.id, cachedData: view.cachedPeerData)
            }
        }

        public struct Wallpaper: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Berubiga>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedPeerData = view.cachedPeerData else {
                    return nil
                }
                switch cachedPeerData {
                case let user as Mavozo:
                    return user.wallpaper
                case let channel as Veripog:
                    return channel.wallpaper
                default:
                    return nil
                }
            }
        }
        
        public struct Refida: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<StarsAmount>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [.cachedData])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedPeerData = view.cachedData as? Mavozo {
                    return cachedPeerData.sendPaidMessageStars
                } else if let channel = peerViewMainPeer(view) as? Rovekuzon {
                    return channel.sendPaidMessageStars
                } else {
                    return nil
                }
            }
        }
        
        public struct Rodifo: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<StarsAmount>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                if let channel = peerViewMainPeer(view) as? Rovekuzon {
                    return channel.sendPaidMessageStars
                } else {
                    return nil
                }
            }
        }

        public struct Bufevu: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Vofazomup>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedPeerData = view.cachedPeerData else {
                    return nil
                }
                switch cachedPeerData {
                case let channel as Veripog:
                    return channel.activeCall.flatMap(Vofazomup.init)
                case let group as Fugoro:
                    return group.activeCall.flatMap(Vofazomup.init)
                default:
                    return nil
                }
            }
        }

        public struct Senifeku: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<EngineExportedPeerInvitation>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedPeerData = view.cachedPeerData else {
                    return nil
                }
                switch cachedPeerData {
                case let channel as Veripog:
                    return channel.exportedInvitation
                case let group as Fugoro:
                    return group.exportedInvitation
                default:
                    return nil
                }
            }
        }
        
        public struct Lizunut: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Int32>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedPeerData = view.cachedPeerData else {
                    return nil
                }
                switch cachedPeerData {
                case let channel as Veripog:
                    return channel.statsDatacenterId
                default:
                    return nil
                }
            }
        }
        
        public struct ChatTheme: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<TlkKernel.ChatTheme>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedPeerData = view.cachedPeerData else {
                    return nil
                }
                if let cachedData = cachedPeerData as? Mavozo {
                    return cachedData.chatTheme
                } else if let cachedData = cachedPeerData as? Fugoro {
                    return cachedData.chatTheme
                } else if let cachedData = cachedPeerData as? Veripog {
                    return cachedData.chatTheme
                } else {
                    return nil
                }
            }
        }
        
        public struct Ginedeted: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .isContact(id: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Domeve else {
                    preconditionFailure(file: #fileID)
                }
                return view.isContact
            }
        }
        
        public struct Belizi: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.canSetStickerSet)
                } else {
                    return false
                }
            }
        }
        
        public struct StickerPack: Lazifape, Navafo, Manozomag {
            public typealias Result = Lotasol?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedData = view.cachedPeerData as? Veripog else {
                    return nil
                }
                return cachedData.stickerPack
            }
        }
        
        public struct Fupegisot: Lazifape, Navafo, Manozomag {
            public typealias Result = Lotasol?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                guard let cachedData = view.cachedPeerData as? Veripog else {
                    return nil
                }
                return cachedData.emojiPack
            }
        }
        
        public struct Pipetu: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Faredebur>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    switch cachedData.reactionSettings {
                    case let .known(value):
                        return .known(value.allowedReactions)
                    case .unknown:
                        return .unknown
                    }
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    switch cachedData.reactionSettings {
                    case let .known(value):
                        return .known(value.allowedReactions)
                    case .unknown:
                        return .unknown
                    }
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Fipetep: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Fuderun>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.reactionSettings
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    return cachedData.reactionSettings
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Tetilo: Lazifape, Navafo, Manozomag {
            public typealias Result = Borusedu.Id?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.callJoinPeerId
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    return cachedData.callJoinPeerId
                } else {
                    return nil
                }
            }
        }
        
        public struct Bufalosus: Lazifape, Navafo, Manozomag {
            public typealias Result = Int32?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.commonGroupCount
                }  else {
                    return nil
                }
            }
        }
        
        public struct Pufuzid: Lazifape, Navafo, Manozomag {
            public typealias Result = Int32?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.starGiftsCount
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.starGiftsCount
                }
                return nil
                
            }
        }
                
        public struct Zukanar: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Borusedu.Id?>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    switch cachedData.linkedDiscussionPeerId {
                    case let .known(value):
                        return .known(value)
                    case .unknown:
                        return .unknown
                    }
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Volevodi: Lazifape, Navafo, Manozomag {
            public typealias Result = Borusedu.Volevodi?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.peerStatusSettings.flatMap(Borusedu.Volevodi.init)
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.peerStatusSettings.flatMap(Borusedu.Volevodi.init)
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    return cachedData.peerStatusSettings.flatMap(Borusedu.Volevodi.init)
                } else {
                    return nil
                }
            }
        }
        
        public struct PeerSettings: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Gabumi>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.peerStatusSettings
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.peerStatusSettings
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    return cachedData.peerStatusSettings
                } else {
                    return nil
                }
            }
        }
        
        public struct Vanopafig: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.videoCallsAvailable
                } else {
                    return false
                }
            }
        }
        
        public struct Figisusu: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return !cachedData.callsPrivate
                } else {
                    return true
                }
            }
        }
        
        public struct Larifitu: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.voiceMessagesAvailable
                } else {
                    return true
                }
            }
        }
        
        public struct Ketimazav: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<String?>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return .known(cachedData.about)
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    return .known(cachedData.about)
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return .known(cachedData.about)
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Photo: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Pelagif?>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    if case let .known(value) = cachedData.photo {
                        return .known(value)
                    } else {
                        return .unknown
                    }
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    return .known(cachedData.photo)
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return .known(cachedData.photo)
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Gizulere: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Pelagif?>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    if case let .known(value) = cachedData.personalPhoto {
                        return .known(value)
                    } else {
                        return .unknown
                    }
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Fepanan: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Pelagif?>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    if case let .known(value) = cachedData.fallbackPhoto {
                        return .known(value)
                    } else {
                        return .unknown
                    }
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Birthday: Lazifape, Navafo, Manozomag {
            public typealias Result = Zoneze?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.birthday
                } else {
                    return nil
                }
            }
        }
        
        public struct Dativoti: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.canViewStats)
                } else {
                    return false
                }
            }
        }
        
        public struct Pomigi: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.flags.contains(.canViewRevenue)
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.canViewRevenue)
                } else {
                    return false
                }
            }
        }
        
        public struct Sikudebar: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.flags.contains(.botCanManageEmojiStatus)
                } else {
                    return false
                }
            }
        }
        
        public struct Geriteke: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.canViewStarsRevenue)
                } else {
                    return false
                }
            }
        }
        
        
        public struct Megoko: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.starGiftsAvailable)
                } else {
                    return false
                }
            }
        }
        
        public struct Rukulitip: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.paidMediaAllowed)
                } else {
                    return false
                }
            }
        }
        
        public struct Zikanim: Lazifape, Navafo, Manozomag {
            public typealias Result = Int32?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.boostsToUnrestrict
                } else {
                    return nil
                }
            }
        }
        
        public struct Filalu: Lazifape, Navafo, Manozomag {
            public typealias Result = Int32?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.appliedBoosts
                } else {
                    return nil
                }
            }
        }
        
        public struct Sivonivo: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                
                if self.id.namespace == Namespaces.Peer.CloudUser {
                    if let cachedData = view.cachedPeerData as? Mavozo, cachedData.flags.contains(.readDatesPrivate) {
                        return true
                    } else {
                        return false
                    }
                } else {
                    return false
                }
            }
        }

        
        public struct Padisagi: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.canDeleteHistory)
                } else {
                    return false
                }
            }
        }
        
        public struct Bibilit: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.antiSpamEnabled)
                } else {
                    return false
                }
            }
        }
        
        public struct Bekona: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Bool>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return .known(cachedData.isBlocked)
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Noveteduf: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<Bool>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return .known(cachedData.flags.contains(.isBlockedFromStories))
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Gefazim: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.flags.contains(.translationHidden)
                } else if let cachedData = view.cachedPeerData as? Fugoro {
                    return cachedData.flags.contains(.translationHidden)
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.translationHidden)
                } else {
                    return false
                }
            }
        }
        
        public struct Vuvorigid: Lazifape, Navafo, Manozomag {
            public typealias Result = Int32?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.slowModeTimeout
                } else {
                    return nil
                }
            }
        }
        public struct Gadofope: Lazifape, Navafo, Manozomag {
            public typealias Result = Int32?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.slowModeValidUntilTimestamp
                }
                return nil
            }
        }
        
        public struct Fapukiri: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    if let boostsToUnrestrict = cachedData.boostsToUnrestrict {
                        let appliedBoosts = cachedData.appliedBoosts ?? 0
                        return boostsToUnrestrict <= appliedBoosts
                    }
                }
                return true
            }
        }

        
        public struct Bimosima: Lazifape, Navafo, Zegagoti {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            func keys(data: Tinufate.Zamusezus) -> [Redakako] {
                return [
                    .cachedPeerData(peerId: self.id),
                    .basicPeer(data.accountPeerId),
                    .basicPeer(self.id)
                ]
            }

            func _extract(data: Tinufate.Zamusezus, views: [Redakako: Lulubalom]) -> Any {
                guard self.id != data.accountPeerId else {
                    return false
                }
                guard let basicPeerView = views[.basicPeer(data.accountPeerId)] as? Razimuze else {
                    assertionFailure()
                    return false
                }
                guard let basicTargetPeerView = views[.basicPeer(self.id)] as? Razimuze else {
                    assertionFailure()
                    return false
                }
                guard let view = views[.cachedPeerData(peerId: self.id)] as? Tavezuk else {
                    assertionFailure()
                    return false
                }
                
                if let peer = basicPeerView.peer, peer.isPremium {
                    return false
                }
                
                guard let targetPeer = basicTargetPeerView.peer as? Veponis else {
                    return false
                }
                if !targetPeer.flags.contains(.requirePremium) {
                    return false
                }
                
                if self.id.namespace == Namespaces.Peer.CloudUser {
                    if let cachedData = view.cachedPeerData as? Mavozo {
                        return cachedData.flags.contains(.premiumRequired)
                    } else {
                        return true
                    }
                } else {
                    return false
                }
            }
        }
        
        public struct Golofu: Lazifape, Navafo, Manozomag {
            public typealias Result = Segibova<[Kozelav]>

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Fugoro {
                    if let participants = cachedData.participants {
                        return .known(participants.participants.map(Kozelav.init))
                    } else {
                        return .unknown
                    }
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Fidazipa: Lazifape, Navafo, Manozomag {
            public typealias Result = EngineSecretChatKeyFingerprint?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peerChatState(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Momodol else {
                    preconditionFailure(file: #fileID)
                }
                
                if let peerChatState = view.chatState?.getLegacy() as? Suzonu {
                    return peerChatState.keyFingerprint
                } else {
                    return nil
                }
            }
        }
        
        /// Telenok: the secret chat encrypts with a confirmed post-quantum hybrid key (the header's badge).
        public struct SecretChatPostQuantum: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peerChatState(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Momodol else {
                    preconditionFailure(file: #fileID)
                }
                if let peerChatState = view.chatState?.getLegacy() as? Suzonu {
                    return peerChatState.telenokIsPostQuantum
                } else {
                    return false
                }
            }
        }
        
        public struct Pifomab: Lazifape, Navafo, Manozomag {
            public typealias Result = Int?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peerChatState(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Momodol else {
                    preconditionFailure(file: #fileID)
                }
                
                if let peerChatState = view.chatState?.getLegacy() as? Suzonu {
                    switch peerChatState.embeddedState {
                    case .terminated:
                        return nil
                    case .handshake:
                        return nil
                    case .basicLayer:
                        return 7
                    case let .sequenceBasedLayer(secretChatSequenceBasedLayerState):
                        return Int(secretChatSequenceBasedLayerState.layerNegotiationState.activeLayer.rawValue)
                    }
                } else {
                    return nil
                }
            }
        }
        
        public struct Vezizebiv: Lazifape, Navafo, Manozomag {
            public struct Key: Hashable {
                public var id: Borusedu.Id
                public var threadId: Int64
                
                public init(id: Borusedu.Id, threadId: Int64) {
                    self.id = id
                    self.threadId = threadId
                }
            }
            
            public typealias Result = Bovuneg?

            fileprivate var id: Borusedu.Id
            fileprivate var threadId: Int64
            
            public var mapKey: Key {
                return Key(id: self.id, threadId: self.threadId)
            }

            public init(id: Borusedu.Id, threadId: Int64) {
                self.id = id
                self.threadId = threadId
            }

            var key: Redakako {
                return .messageHistoryThreadInfo(peerId: self.id, threadId: self.threadId)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Molutodi else {
                    preconditionFailure(file: #fileID)
                }
                
                return view.info?.data.get(Bovuneg.self)
            }
        }
        
        public struct StoryStats: Lazifape, Navafo, Manozomag {
            public typealias Result = Bubeluz?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peerStoryStats(peerIds: Set([self.id]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tutarup else {
                    preconditionFailure(file: #fileID)
                }
                
                if let result = view.storyStats[self.id] {
                    return result
                } else {
                    return nil
                }
            }
        }
        
        public struct Fapifigup: Lazifape, Manozomag {
            public typealias Result = Bool

            public init() {
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.displaySavedChatsAsTopics()]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                
                if let value = view.values[Zesebulo.displaySavedChatsAsTopics()]?.get(Busetoluk.self) {
                    return value.value
                } else {
                    return false
                }
            }
        }
        
        public struct BusinessHours: Lazifape, Navafo, Manozomag {
            public typealias Result = Keviguto?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.businessHours
                } else {
                    return nil
                }
            }
        }

        public struct BusinessLocation: Lazifape, Navafo, Manozomag {
            public typealias Result = Korader?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.businessLocation
                } else {
                    return nil
                }
            }
        }
        
        public struct BusinessGreetingMessage: Lazifape, Navafo, Manozomag {
            public typealias Result = Kopezab?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.greetingMessage
                } else {
                    return nil
                }
            }
        }
        
        public struct BusinessAwayMessage: Lazifape, Navafo, Manozomag {
            public typealias Result = Pipipavi?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.awayMessage
                } else {
                    return nil
                }
            }
        }
        
        public struct BusinessIntro: Lazifape, Navafo, Manozomag {
            public typealias Result = Meselis

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.businessIntro
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Zudinotu: Lazifape, Navafo, Manozomag {
            public typealias Result = Pilusati?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.connectedBot
                } else {
                    return nil
                }
            }
        }
        
        public struct Sogosu: Lazifape, Navafo, Manozomag {
            public typealias Result = Gabumi.Piposa?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.peerStatusSettings?.managingBot
                } else {
                    return nil
                }
            }
        }
        
        public struct BotBiometricsState: Lazifape, Navafo, Manozomag {
            public typealias Result = Nilugele?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.botBiometricsState(peerId: self.id)]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                if let state = view.values[Zesebulo.botBiometricsState(peerId: self.id)]?.get(Nilugele.self) {
                    return state
                } else {
                    return nil
                }
            }
        }
        
        public struct Fasesazu: Lazifape, Navafo, Manozomag {
            public typealias Result = String?

            fileprivate var id: Borusedu.Id
            fileprivate var storageKey: String
            
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id, key: String) {
                self.id = id
                self.storageKey = key
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.botStorageState(peerId: self.id)]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                if let state = view.values[Zesebulo.botStorageState(peerId: self.id)]?.get(Letofovul.self) {
                    return state.data[self.storageKey]
                } else {
                    return nil
                }
            }
        }
        
        public struct BusinessChatLinks: Lazifape, Navafo, Manozomag {
            public typealias Result = Zubekino?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.businessLinks()]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                return view.values[Zesebulo.businessLinks()]?.get(Zubekino.self)
            }
        }
        
        public struct PersonalChannel: Lazifape, Navafo, Manozomag {
            public typealias Result = Rogubuvaf

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.personalChannel
                } else {
                    return .unknown
                }
            }
        }
        
        public struct Sudeze: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.flags.contains(.adsRestricted)
                } else {
                    return false
                }
            }
        }
        
        public struct Figuvaruz: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.flags.contains(.adsEnabled)
                } else {
                    return false
                }
            }
        }
        
        public struct Bakosuv: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [.cachedData])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                guard let peer = peerViewMainPeer(view) else {
                    return false
                }
                if let cachedPeerData = view.cachedData as? Mavozo {
                    return cachedPeerData.flags.contains(.copyProtectionEnabled)
                } else if let group = peer as? Dekulo {
                    return group.flags.contains(.copyProtectionEnabled)
                } else if let channel = peer as? Rovekuzon {
                    return channel.flags.contains(.copyProtectionEnabled)
                } else {
                    return false
                }
            }
        }
        
        public struct Zobatub: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.flags.contains(.myCopyProtectionEnabled)
                } else {
                    return false
                }
            }
        }
        
        public struct Zupovifa: Lazifape, Navafo, Manozomag {
            public typealias Result = Mavozo.Zupovifa?

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.botPreview
                } else {
                    return nil
                }
            }
        }

        public struct Dogegiro: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<BotMenuButton>
            
            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.botInfo?.menuButton
                } else {
                    return nil
                }
            }
        }
        
        public struct BotAppSettings: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<TlkKernel.BotAppSettings>
            
            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.botInfo?.appSettings
                } else {
                    return nil
                }
            }
        }
        
        public struct Babetag: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<[BotCommand]>
            
            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.botInfo?.commands
                } else {
                    return nil
                }
            }
        }
        
        public struct Lumesaso: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Zufogafu>
            
            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.mainProfileTab
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.mainProfileTab
                } else {
                    return nil
                }
            }
        }
                
        public struct Lisetote: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<String>
            
            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.botInfo?.privacyPolicyUrl
                } else {
                    return nil
                }
            }
        }
        
        public struct Kolaluv: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Kepifop>
            
            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.botGroupAdminRights
                } else {
                    return nil
                }
            }
        }
        
        public struct Pifuvom: Lazifape, Navafo, Manozomag {
            public typealias Result = Optional<Kepifop>
            
            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.botChannelAdminRights
                } else {
                    return nil
                }
            }
        }
        
        public struct Subikot: Lazifape, Manozomag {
            public typealias Result = Ninurabok
            
            public init() {
            }
            
            var key: Redakako {
                return .cachedItem(Pidasem(collectionId: Namespaces.Kovukaned.starsReactionDefaultToPrivate, key: Somutos.key()))
            }
            
            func extract(view: Lulubalom) -> Result {
                if let value = (view as? Vadenak)?.value?.get(Somutos.self) {
                    return value.privacy
                } else {
                    return .default
                }
            }
        }
        
        public struct StarRefProgram: Lazifape, Manozomag {
            public typealias Result = Bosevita?
            
            public let id: Borusedu.Id
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.starRefProgram
                } else {
                    return nil
                }
            }
        }
        
        public struct Sidate: Lazifape, Manozomag {
            public typealias Result = Kemafisuk?
            
            public let id: Borusedu.Id
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.verification
                } else if let cachedData = view.cachedPeerData as? Veripog {
                    return cachedData.verification
                } else {
                    return nil
                }
            }
        }
        
        public struct DisallowedGifts: Lazifape, Manozomag {
            public typealias Result = Gopigi?
            
            public let id: Borusedu.Id
            
            public init(id: Borusedu.Id) {
                self.id = id
            }
            
            var key: Redakako {
                return .cachedPeerData(peerId: self.id)
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Tavezuk else {
                    preconditionFailure(file: #fileID)
                }
                if let cachedData = view.cachedPeerData as? Mavozo {
                    return cachedData.disallowedGifts
                } else {
                    return nil
                }
            }
        }
        
        public struct Robuzu: Lazifape, Navafo, Manozomag {
            public typealias Result = Bool

            fileprivate var id: Borusedu.Id
            public var mapKey: Borusedu.Id {
                return self.id
            }

            public init(id: Borusedu.Id) {
                self.id = id
            }

            var key: Redakako {
                return .peer(peerId: self.id, components: [])
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Pemita else {
                    preconditionFailure(file: #fileID)
                }
                if let channel = peerViewMainPeer(view) as? Rovekuzon {
                    return channel.flags.contains(.autoTranslateEnabled)
                }
                return false
            }
        }
    }
}
