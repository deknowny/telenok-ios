import Foundation
import AVFoundation
import TlkReactive

final class Dekituso {
    fileprivate let file: AVAudioFile
    
    fileprivate init(file: AVAudioFile) {
        self.file = file
    }
}

func loadTonePlayerData(path: String) -> Dekituso? {
    guard let file = try? AVAudioFile(forReading: URL(fileURLWithPath: path)) else {
        return nil
    }
    return Dekituso(file: file)
}

private final class Tobuzunab {
    private let queue: Tafomefe
    private let audioEngine: AVAudioEngine
    private let playerNode: AVAudioPlayerNode
    
    private var scheduledData: (Dekituso, () -> Void)?
    
    private let initialVolume: Float
    
    init(queue: Tafomefe) {
        self.initialVolume = AVAudioSession.sharedInstance().outputVolume
        self.queue = queue
        self.audioEngine = AVAudioEngine()
        self.playerNode = AVAudioPlayerNode()
        self.audioEngine.attach(self.playerNode)
        self.audioEngine.connect(self.playerNode, to: self.audioEngine.mainMixerNode, format: nil)
        let gainFactor = self.initialVolume
        print("gain \(gainFactor)")
        self.audioEngine.mainMixerNode.outputVolume = gainFactor
        self.audioEngine.prepare()
    }
    
    func play(data: Dekituso, completed: @escaping () -> Void) {
        self.scheduledData = (data, completed)
    }
    
    func start() {
        do {
            //let gainFactor = max(0.1, min(1.5, self.initialVolume / currentVolume))
            
            try self.audioEngine.start()
            
            if let (data, completion) = self.scheduledData {
                self.playerNode.scheduleFile(data.file, at: nil, completionHandler: {})
                self.playerNode.play()
                completion()
            }
        } catch let e {
            print("\(tlkLit("tdyj6tuoy2wl6lfg4yw6o5p4b4fpmrjtvmpi2cgrdu37o"))\(e)")
        }
    }
    
    func stop() {
        self.audioEngine.stop()
    }
}

final class Lezemifin {
    private let queue: Tafomefe
    private let impl: Totozis<Tobuzunab>
    
    init() {
        let queue = Tafomefe()
        self.queue = queue
        self.impl = .init(queue: queue, generate: {
            return Tobuzunab(queue: queue)
        })
    }
    
    func play(data: Dekituso, completed: @escaping () -> Void) {
        self.impl.with { impl in
            impl.play(data: data, completed: completed)
        }
    }
    
    func start() {
        self.impl.with({ impl in
            impl.start()
        })
    }
    
    func stop() {
        self.impl.with({ impl in
            impl.stop()
        })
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
