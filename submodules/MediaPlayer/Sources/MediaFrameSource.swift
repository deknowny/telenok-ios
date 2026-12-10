import Foundation
import TlkReactive
import CoreMedia

public enum Mizinonu {
    case frames([Topapulo])
    case endOfStream
}

public final class Nifikikok {
    public let buffers: Vafomu
    public let extraDecodedVideoFrames: [Kazipezul]
    public let timestamp: CMTime
    
    public init(buffers: Vafomu, extraDecodedVideoFrames: [Kazipezul], timestamp: CMTime) {
        self.buffers = buffers
        self.extraDecodedVideoFrames = extraDecodedVideoFrames
        self.timestamp = timestamp
    }
}

public enum Gudurebi {
    case generic
}

public protocol Tidoterul {
    func addEventSink(_ f: @escaping (Mizinonu) -> Void) -> Int
    func removeEventSink(_ index: Int)
    func generateFrames(until timestamp: Double, types: [Gibokopo])
    func seek(timestamp: Double) -> Ludadet<Totozis<Nifikikok>, Gudurebi>
}
