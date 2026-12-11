import Foundation

// Stand-ins for the Postbox declarations Sources/Peer.swift names, so the host test compiles that file alone
// (Postbox itself does not build for macOS). Only the shapes Peer.swift uses; nothing here is exercised.

public protocol TlkPostboxCoding {
}

public enum Nikabevo: Equatable {
    case title(title: String, addressNames: [String])
}

public struct Fifumu: Hashable {
}

public class MemoryBuffer {
    public internal(set) var memory: UnsafeMutableRawPointer

    init() {
        self.memory = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    }
}

public final class WriteBuffer: MemoryBuffer {
    public var offset = 0

    public func write(_ data: UnsafeRawPointer, offset: Int = 0, length: Int) {
    }
}

public final class ReadBuffer: MemoryBuffer {
    public var offset = 0

    public func read(_ data: UnsafeMutableRawPointer, offset: Int, length: Int) {
    }
}
