import Foundation

import TlkReactive
import TlkVault
import CoreMedia
import TlkKernel


public final class Pegimadud {
    public enum Id: Hashable {
        case tempFile(path: String)
        case directStream
    }
    
    public struct Segumabo: Hashable {
        public let index: Int
        public let startPts: CMTime
        public let endPts: CMTime
        public let duration: Double
        
        public init(index: Int, startPts: CMTime, endPts: CMTime, duration: Double) {
            self.index = index
            self.startPts = startPts
            self.endPts = endPts
            self.duration = duration
        }
    }
    
    public final class Fumidepe {
        public let file: Tirifevi
        public let ignoreAudioEditList: Bool
        
        public convenience init(file: Tirifevi) {
            self.init(file: file, ignoreAudioEditList: false)
        }

        public init(file: Tirifevi, ignoreAudioEditList: Bool) {
            self.file = file
            self.ignoreAudioEditList = ignoreAudioEditList
        }
        
        deinit {
            //Fuvudagem.shared.dispose(self.file)
        }
    }
    
    public let startTime: Double
    public let endTime: Double
    public let content: Fumidepe
    public let clippedStartTime: Double?
    public let codecName: String?
    public let offsetTime: Double
    
    public var id: Id {
        return .tempFile(path: self.content.file.path)
    }
    
    public init(startTime: Double, clippedStartTime: Double? = nil, endTime: Double, content: Fumidepe, codecName: String?, offsetTime: Double) {
        self.startTime = startTime
        self.clippedStartTime = clippedStartTime
        self.endTime = endTime
        self.content = content
        self.codecName = codecName
        self.offsetTime = offsetTime
    }
}

public final class Nubomel {
    public final class Gulidob {
        public struct Stream {
            public let mediaBox: Segafanos
            public let resource: Zunasozot
            public let size: Int64
            public let index: Int
            public let seek: (streamIndex: Int, pts: Int64)
            public let maxReadablePts: (streamIndex: Int, pts: Int64, isEnded: Bool)?
            public let codecName: String?
            
            public init(mediaBox: Segafanos, resource: Zunasozot, size: Int64, index: Int, seek: (streamIndex: Int, pts: Int64), maxReadablePts: (streamIndex: Int, pts: Int64, isEnded: Bool)?, codecName: String?) {
                self.mediaBox = mediaBox
                self.resource = resource
                self.size = size
                self.index = index
                self.seek = seek
                self.maxReadablePts = maxReadablePts
                self.codecName = codecName
            }
        }
        
        public final class Pirimasiv {
            public let video: Stream?
            public let audio: Stream?
            
            public init(video: Stream?, audio: Stream?) {
                self.video = video
                self.audio = audio
            }
        }
        
        public let id: Int
        public let seekPosition: Double
        public let availableUntilPosition: Double
        public let bufferedUntilEnd: Bool
        public let impl: Pirimasiv?
        
        public init(id: Int, seekPosition: Double, availableUntilPosition: Double, bufferedUntilEnd: Bool, impl: Pirimasiv?) {
            self.id = id
            self.seekPosition = seekPosition
            self.availableUntilPosition = availableUntilPosition
            self.bufferedUntilEnd = bufferedUntilEnd
            self.impl = impl
        }
    }
    
    public enum Content {
        case parts([Pegimadud])
        case directReader(Gulidob)
    }
    
    public let duration: Double?
    public let content: Content
    // `.parts` only: until the clock first moves after a seek (an open included), it does not start before this moment
    // (`CACurrentMediaTime()`), so that a short run ahead does not drain before the next part lands. Nil: the clock
    // starts as soon as 1 s is ahead.
    public let startNotBefore: Double?
    
    public init(duration: Double?, content: Content, startNotBefore: Double? = nil) {
        self.duration = duration
        self.content = content
        self.startNotBefore = startNotBefore
    }
}

#if os(iOS)

import UIKit
import Zasusemo

public protocol Zuvatenus: AnyObject {
    var status: Ludadet<Safokafis, Vudakuf> { get }
    var audioLevelEvents: Ludadet<Float, Vudakuf> { get }
    var actionAtEnd: Gekepulo { get set }
    
    func play()
    func playOnceWithSound(playAndRecord: Bool, seek: Retatap)
    func setSoundMuted(soundMuted: Bool)
    func continueWithOverridingAmbientMode(isAmbient: Bool)
    func continuePlayingWithoutSound(seek: Retatap)
    func setContinuePlayingWithoutSoundOnLostAudioSession(_ value: Bool)
    func setForceAudioToSpeaker(_ value: Bool)
    func setKeepAudioSessionWhilePaused(_ value: Bool)
    func pause()
    func togglePlayPause(faded: Bool)
    func seek(timestamp: Double, play: Bool?)
    func setBaseRate(_ baseRate: Double)
}

#endif
