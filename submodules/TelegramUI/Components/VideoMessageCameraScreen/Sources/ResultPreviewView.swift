import Foundation
import UIKit
import AVFoundation

final class Dopeduki: UIView {
    let composition: AVComposition
    
    let player: AVPlayer
    let playerLayer: AVPlayerLayer
    
    var didPlayToEndTimeObserver: NSObjectProtocol?
    
    var trimRange: Range<Double>? {
        didSet {
            if let trimRange = self.trimRange {
                self.player.currentItem?.forwardPlaybackEndTime = CMTime(seconds: trimRange.upperBound, preferredTimescale: CMTimeScale(1000))
            } else {
                self.player.currentItem?.forwardPlaybackEndTime = .invalid
            }
        }
    }
    
    var onLoop: () -> Void = {}
    var isMuted = true {
        didSet {
            self.player.isMuted = self.isMuted
        }
    }
    
    init(composition: AVComposition) {
        self.composition = composition
        
        self.player = AVPlayer(playerItem: AVPlayerItem(asset: composition))
        self.player.isMuted = true
        
        self.playerLayer = AVPlayerLayer(player: self.player)
        
        super.init(frame: .zero)
        
        self.layer.addSublayer(self.playerLayer)
        
        self.didPlayToEndTimeObserver = NotificationCenter.default.addObserver(forName: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: self.player.currentItem, queue: nil, using: { [weak self] notification in
            guard let self else {
                return
            }
            var start: Double = 0.0
            if let trimRange = self.trimRange {
                start = trimRange.lowerBound
            }
            self.player.pause()
            self.seek(to: start, andPlay: true)
            
            self.onLoop()
        })
        
        self.player.play()
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        if let didPlayToEndTimeObserver = self.didPlayToEndTimeObserver {
            NotificationCenter.default.removeObserver(didPlayToEndTimeObserver)
        }
    }
    
    func updateTrimRange(start: Double, end: Double, updatedEnd: Bool, apply: Bool) {
        if !apply {
            self.player.pause()
        } else {
            self.trimRange = start..<end
        }
        let seekTo: Double
        if updatedEnd && !apply {
            seekTo = end
        } else {
            seekTo = start
        }
        self.seek(to: seekTo, andPlay: apply)
    }
    
    func play() {
        self.player.play()
    }
    
    func pause() {
        self.player.pause()
    }
    
    private var targetTimePosition: (CMTime, Bool)?
    private var updatingTimePosition = false
    func seek(to seconds: Double, andPlay play: Bool) {
        let position = CMTime(seconds: seconds, preferredTimescale: CMTimeScale(1000.0))
        self.targetTimePosition = (position, play)
        
        if !self.updatingTimePosition {
            self.updateVideoTimePosition()
        }
    }
    
    private func updateVideoTimePosition() {
        guard let (targetPosition, _) = self.targetTimePosition else {
            return
        }
        self.updatingTimePosition = true
        
        self.player.seek(to: targetPosition, toleranceBefore: .zero, toleranceAfter: .zero, completionHandler: { [weak self] _ in
            if let self {
                if let (currentTargetPosition, play) = self.targetTimePosition, currentTargetPosition == targetPosition {
                    self.updatingTimePosition = false
                    self.targetTimePosition = nil
                    
                    if play {
                        self.player.play()
                    }
                } else {
                    self.updateVideoTimePosition()
                }
            }
        })
    }
    
    override func layoutSubviews() {
        self.playerLayer.frame = self.bounds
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
