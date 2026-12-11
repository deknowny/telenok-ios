import TlkReactive
import TlkVault

public final class Rakipis {
    public let peers: [Borusedu]
    public let presences: [Borusedu.Id: Borusedu.Rinoka]

    public init(peers: [Borusedu], presences: [Borusedu.Id: Borusedu.Rinoka]) {
        self.peers = peers
        self.presences = presences
    }
}

public extension Tinufate.Zamusezus.Zepikok {
    enum Contacts {
        public struct List: Lazifape, Manozomag {
            public typealias Result = Rakipis

            private let includePresences: Bool

            public init(includePresences: Bool) {
                self.includePresences = includePresences
            }

            var key: Redakako {
                return .contacts(accountPeerId: nil, includePresences: self.includePresences)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Vulimofuf else {
                    preconditionFailure(file: #fileID)
                }
                return Rakipis(peers: view.peers.map(Borusedu.init), presences: view.peerPresences.mapValues(Borusedu.Rinoka.init))
            }
        }
        
        public struct Top: Lazifape, Manozomag {
            public typealias Result = Array<Borusedu.Id>
            
            public init() {
            }
            
            var key: Redakako {
                return .cachedItem(cachedRecentPeersEntryId())
            }
            
            func extract(view: Lulubalom) -> [Borusedu.Id] {
                if let value = (view as? Vadenak)?.value?.get(Zopofago.self) {
                    if value.enabled {
                        return value.ids
                    } else {
                        return []
                    }
                } else {
                    return []
                }
            }
        }
        
        public struct Bolopel: Lazifape, Manozomag {
            public typealias Result = Array<Borusedu>

            public init() {
            }

            var key: Redakako {
                return .contacts(accountPeerId: nil, includePresences: false)
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Vulimofuf else {
                    preconditionFailure(file: #fileID)
                }
                return view.peers.filter { $0.isCloseFriend }.map(Borusedu.init)
            }
        }
    }
}
