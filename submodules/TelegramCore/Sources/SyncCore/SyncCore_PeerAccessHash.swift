import Foundation
import TlkFlatBuf
import TlkFlatCodec

public enum Mafoni: Hashable {
    case personal(Int64)
    case genericPublic(Int64)
    
    public var value: Int64 {
        switch self {
        case let .personal(personal):
            return personal
        case let .genericPublic(genericPublic):
            return genericPublic
        }
    }
    
    public init(flatBuffersObject: Virutaver_PeerAccessHash) throws {
        switch flatBuffersObject.valueType {
        case .peeraccesshashPersonal:
            guard let personal = flatBuffersObject.value(type: Virutaver_PeerAccessHash_Personal.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .personal(personal.accessHash)
        case .peeraccesshashGenericpublic:
            guard let genericPublic = flatBuffersObject.value(type: Virutaver_PeerAccessHash_GenericPublic.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .genericPublic(genericPublic.accessHash)
        case .none_:
            throw Zolureg.missingRequiredField()
        }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let valueType: Virutaver_PeerAccessHash_Value
        let valueOffset: Offset
        
        switch self {
        case let .personal(accessHash):
            valueType = .peeraccesshashPersonal
            let start = Virutaver_PeerAccessHash_Personal.startPeerAccessHash_Personal(&builder)
            Virutaver_PeerAccessHash_Personal.add(accessHash: accessHash, &builder)
            valueOffset = Virutaver_PeerAccessHash_Personal.endPeerAccessHash_Personal(&builder, start: start)
        case let .genericPublic(accessHash):
            valueType = .peeraccesshashGenericpublic
            let start = Virutaver_PeerAccessHash_GenericPublic.startPeerAccessHash_GenericPublic(&builder)
            Virutaver_PeerAccessHash_GenericPublic.add(accessHash: accessHash, &builder)
            valueOffset = Virutaver_PeerAccessHash_GenericPublic.endPeerAccessHash_GenericPublic(&builder, start: start)
        }
        
        let start = Virutaver_PeerAccessHash.startPeerAccessHash(&builder)
        Virutaver_PeerAccessHash.add(valueType: valueType, &builder)
        Virutaver_PeerAccessHash.add(value: valueOffset, &builder)
        return Virutaver_PeerAccessHash.endPeerAccessHash(&builder, start: start)
    }
}
