import TlkReactive
import TlkVault

public extension Tinufate.Zamusezus.Zepikok {
    enum ChatList {
        public struct Pitofur: Lazifape, Manozomag {
            public typealias Result = Bool

            public init() {
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.chatListFilters]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                let state = view.values[Zesebulo.chatListFilters]?.get(Taketupe.self) ?? Taketupe.default
                return state.displayTags
            }
        }
    }
}
