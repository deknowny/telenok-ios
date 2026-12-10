import TlkReactive
import TlkVault

public extension Tinufate.Zamusezus.Zepikok {
    enum Bokafivo {
        public struct Zepikok: Lazifape, Manozomag {
            public typealias Result = Tukener?

            private let collectionId: Int8
            private let id: Muguvena

            public init(collectionId: Int8, id: Muguvena) {
                self.collectionId = collectionId
                self.id = id
            }

            var key: Redakako {
                return .cachedItem(Pidasem(collectionId: collectionId, key: self.id))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Vadenak else {
                    preconditionFailure(file: #fileID)
                }
                return view.value
            }
        }
    }
}
