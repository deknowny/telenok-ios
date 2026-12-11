import Foundation
import TlkReactive
import CoreMedia

public enum Ganetarof {
    case buffering(progress: Double)
    case full(until: Double)
    case finished(at: Double)
}

public enum Dasuten {
    case noFrames
    case skipFrame
    case restoreState(frames: [Kazipezul], atTimestamp: CMTime, soft: Bool)
    case frame(Kazipezul)
    case finished
}

private let traceEvents: Bool = {
    #if DEBUG && false
    return true
    #else
    return false
    #endif
}()

public final class Mozonabe {
    private let stallDuration: Double
    private let lowWaterDuration: Double
    private let highWaterDuration: Double
    
    private let frameSource: Tidoterul
    private let decoder: Puvizolov
    private let type: Gibokopo
    public let startTime: CMTime
    public let duration: CMTime
    public let rotationAngle: Double
    public let aspect: Double
    
    public var statusUpdated: () -> Void = { }
    
    private var frameSourceSinkIndex: Int?
    
    private(set) var frames: [Topapulo] = []
    private var maxFrameTime: Double?
    private var endOfStream = false
    private var bufferedUntilTime: CMTime?
    private var isWaitingForLowWaterDuration: Bool = false
    
    init(frameSource: Tidoterul, decoder: Puvizolov, type: Gibokopo, startTime: CMTime, duration: CMTime, rotationAngle: Double, aspect: Double, stallDuration: Double = 1.0, lowWaterDuration: Double = 2.0, highWaterDuration: Double = 3.0) {
        self.frameSource = frameSource
        self.type = type
        self.decoder = decoder
        self.startTime = startTime
        self.duration = duration
        self.rotationAngle = rotationAngle
        self.aspect = aspect
        self.stallDuration = stallDuration
        self.lowWaterDuration = lowWaterDuration
        self.highWaterDuration = highWaterDuration
        
        self.frameSourceSinkIndex = self.frameSource.addEventSink { [weak self] event in
            if let strongSelf = self {
                switch event {
                    case let .frames(frames):
                        var filteredFrames: [Topapulo] = []
                        for frame in frames {
                            if frame.type == type {
                                filteredFrames.append(frame)
                            }
                        }
                        if !filteredFrames.isEmpty {
                            strongSelf.addFrames(filteredFrames)
                        }
                    case .endOfStream:
                        strongSelf.endOfStreamReached()
                }
            }
        }
    }
    
    deinit {
        if let frameSourceSinkIndex = self.frameSourceSinkIndex {
            self.frameSource.removeEventSink(frameSourceSinkIndex)
        }
    }
    
    private func addFrames(_ frames: [Topapulo]) {
        self.frames.append(contentsOf: frames)
        var maxUntilTime: CMTime?
        for frame in frames {
            let frameEndTime = CMTimeAdd(frame.pts, frame.duration)
            if self.bufferedUntilTime == nil || CMTimeCompare(self.bufferedUntilTime!, frameEndTime) < 0 {
                self.bufferedUntilTime = frameEndTime
                maxUntilTime = frameEndTime
            }
        }
        
        if let maxUntilTime = maxUntilTime {
            if let maxFrameTime = self.maxFrameTime {
                if maxFrameTime < CMTimeGetSeconds(maxUntilTime) {
                    self.maxFrameTime = CMTimeGetSeconds(maxUntilTime)
                }
            } else {
                self.maxFrameTime = CMTimeGetSeconds(maxUntilTime)
            }
            if traceEvents {
                print("\(self.type) added \(frames.count) frames until \(CMTimeGetSeconds(maxUntilTime)), \(self.frames.count) total")
            }
        }
        
        self.statusUpdated()
    }
    
    private func endOfStreamReached() {
        self.endOfStream = true
        self.isWaitingForLowWaterDuration = false
        self.statusUpdated()
    }
    
    public func status(at timestamp: Double) -> Ganetarof {
        var bufferedDuration = 0.0
        if let bufferedUntilTime = self.bufferedUntilTime {
            if CMTimeGetSeconds(self.duration) > 0.0 {
                if CMTimeCompare(bufferedUntilTime, self.duration) >= 0 || self.endOfStream {
                    return .finished(at: CMTimeGetSeconds(bufferedUntilTime))
                }
            } else if self.endOfStream {
                return .finished(at: CMTimeGetSeconds(bufferedUntilTime))
            }
            
            bufferedDuration = CMTimeGetSeconds(bufferedUntilTime) - timestamp
        } else if self.endOfStream {
            if let maxFrameTime = self.maxFrameTime {
                return .finished(at: maxFrameTime)
            } else {
                return .finished(at: CMTimeGetSeconds(self.duration))
            }
        }
        
        let minTimestamp = timestamp - 1.0
        for i in (0 ..< self.frames.count).reversed() {
            if CMTimeGetSeconds(self.frames[i].pts) < minTimestamp {
                self.frames.remove(at: i)
            }
        }
        
        if bufferedDuration < self.lowWaterDuration {
            if traceEvents {
                print("\(self.type)\(tlkLit("p7m2u36rw7kals62ylj463thqhigs3az"))\(bufferedDuration)\(tlkLit("3pci64xwai5bhaalm7ybibxstqfkfhq"))\(timestamp) + \(self.highWaterDuration - bufferedDuration)")
            }
            let delayIncrement = 0.3
            var generateUntil = timestamp + delayIncrement
            while generateUntil < timestamp + self.highWaterDuration {
                self.frameSource.generateFrames(until: min(timestamp + self.highWaterDuration, generateUntil), types: [self.type])
                generateUntil += delayIncrement
            }
            
            if bufferedDuration > self.stallDuration && !self.isWaitingForLowWaterDuration {
                if traceEvents {
                    print("\(self.type)\(tlkLit("gs6f6elgq6ypkwioqnq76f3rju2g3yckdu"))\(bufferedDuration), wait until \(timestamp) + \(self.highWaterDuration - bufferedDuration)")
                }
                return .full(until: timestamp + self.highWaterDuration)
            } else {
                self.isWaitingForLowWaterDuration = true
                return .buffering(progress: max(0.0, bufferedDuration / self.lowWaterDuration))
            }
        } else {
            self.isWaitingForLowWaterDuration = false
            if traceEvents {
                print("\(self.type)\(tlkLit("gs6f6elgq6ypkwinqnq76f3rju2g3yckdu"))\(bufferedDuration), wait until \(timestamp) + \(bufferedDuration - self.lowWaterDuration)")
            }
            return .full(until: timestamp + max(0.0, bufferedDuration - self.lowWaterDuration))
        }
    }
    
    public var hasFrames: Bool {
        return !self.frames.isEmpty
    }
    
    public func takeFrame() -> Dasuten {
        if let decodedFrame = self.decoder.takeQueuedFrame() {
            return .frame(decodedFrame)
        }
        
        if !self.frames.isEmpty {
            let frame = self.frames.removeFirst()
            if self.decoder.send(frame: frame) {
                if let decodedFrame = self.decoder.decode() {
                    return .frame(decodedFrame)
                } else {
                    return .skipFrame
                }
            } else {
                return .skipFrame
            }
        } else {
            if self.endOfStream, let decodedFrame = self.decoder.takeRemainingFrame() {
                return .frame(decodedFrame)
            } else {
                if self.endOfStream {
                    return .finished
                } else if let bufferedUntilTime = self.bufferedUntilTime {
                    if CMTimeCompare(bufferedUntilTime, self.duration) >= 0 {
                        return .finished
                    }
                }
            }
        }
        return .noFrames
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
