import Foundation

/// The screencast's system audio mixed into our microphone, as tgcalls' `addExternalAudioSamples`
/// fed its recorder (stock: submodules/TgVoipWebrtc/tgcalls@591d0d8f40, the broadcast extension's
/// 48 kHz mono 16-bit PCM): samples wait in a FIFO of at most `capacity` (the oldest go first when
/// it overflows) and are added to the microphone's, clipped to −1...1.
public struct TelenokRustExternalAudio {
    public static let capacity = 48_000

    private var samples: [Float] = []
    private var head = 0

    public init() {
    }

    public var count: Int {
        return self.samples.count - self.head
    }

    /// 16-bit little-endian samples.
    public mutating func push(_ data: Data) {
        let count = data.count / 2
        guard count > 0 else {
            return
        }
        if self.head > 0 && self.head >= self.samples.count / 2 {
            self.samples.removeFirst(self.head)
            self.head = 0
        }
        data.withUnsafeBytes { raw in
            let values = raw.bindMemory(to: Int16.self)
            for index in 0 ..< count {
                self.samples.append(Float(Int16(littleEndian: values[index])) / 32768.0)
            }
        }
        let overflow = self.count - TelenokRustExternalAudio.capacity
        if overflow > 0 {
            self.head += overflow
        }
    }

    /// Adds the waiting samples to `count` microphone samples (fewer when fewer wait).
    public mutating func mix(into buffer: UnsafeMutablePointer<Float>, count: Int) {
        let taken = min(count, self.count)
        guard taken > 0 else {
            return
        }
        for index in 0 ..< taken {
            buffer[index] = max(-1.0, min(1.0, buffer[index] + self.samples[self.head + index]))
        }
        self.head += taken
        if self.head == self.samples.count {
            self.samples.removeAll(keepingCapacity: true)
            self.head = 0
        }
    }
}
