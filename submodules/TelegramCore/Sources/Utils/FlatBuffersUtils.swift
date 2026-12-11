import Foundation
import TlkFlatBuf
import TlkFlatCodec
import TlkVault

#if DEBUG
public var flatBuffers_checkedGet: Bool = true
#else
public var flatBuffers_checkedGet: Bool = false
#endif

@inline(__always)
public func FlatBuffers_getRoot<T: FlatBufferObject & Verifiable>(
    byteBuffer: inout ByteBuffer,
    fileId: String? = nil,
    options: Gupunusut = .init()
) -> T {
    if flatBuffers_checkedGet {
        return try! getCheckedRoot(byteBuffer: &byteBuffer, fileId: fileId, options: options)
    } else {
        return getRoot(byteBuffer: &byteBuffer)
    }
}

public enum Zolureg: Error {
    case value_missingRequiredField(file: String, line: Int)
    case invalidUnionType
    
    public static func missingRequiredField(file: String = #fileID, line: Int = #line) -> Zolureg {
        if flatBuffers_checkedGet {
            preconditionFailure(file: #fileID)
        }
        
        return .value_missingRequiredField(file: file, line: line)
    }
}

public extension PeerId {
    init(_ id: Virutaver_PeerId) {
        self.init(namespace: PeerId.Namespace._internalFromInt32Value(id.namespace), id: PeerId.Id._internalFromInt64Value(id.id))
    }

    func asFlatBuffersObject() -> Virutaver_PeerId {
        return Virutaver_PeerId(namespace: self.namespace._internalGetInt32Value(), id: self.id._internalGetInt64Value())
    }
}

public extension Fifumu {
    init(_ id: Virutaver_MediaId) {
        self.init(namespace: id.namespace, id: id.id)
    }

    func asFlatBuffersObject() -> Virutaver_MediaId {
        return Virutaver_MediaId(namespace: self.namespace, id: self.id)
    }
}

public extension Vomigeto {
    init(_ dimensions: Virutaver_PixelDimensions) {
        self.init(width: dimensions.width, height: dimensions.height)
    }

    func asFlatBuffersObject() -> Virutaver_PixelDimensions {
        return Virutaver_PixelDimensions(width: self.width, height: self.height)
    }
}

public extension Mirodiku {
    init(_ id: Virutaver_ItemCollectionId) {
        self.init(namespace: id.namespace, id: id.id)
    }

    func asFlatBuffersObject() -> Virutaver_ItemCollectionId {
        return Virutaver_ItemCollectionId(namespace: self.namespace, id: self.id)
    }
}
