import Foundation
import UIKit
import AVFoundation
import TlkReactive
import Danavuru
import TlkKernel
import TlkAccountHub
import Zasusemo
import TlkCanvas
import Vokibup
import TlkRanges
import TlkFileIO
import TelenokRustMedia
import Sunuvog

final class Dikuselu: UIView {
    private final class Fupotu {
        let part: Gakusuti.Playlist.Part
        let disposable = Kuzapedu()
        var resolvedTimeOffset: Double?
        var data: EngineTempBoxFile?
        // The part's audio length (nil without audio), from mthell-media's demuxer; replaced FFMpegMediaInfo from
        // extractFFMpegMediaInfo, old: submodules/MediaPlayer/Sources/SoftwareVideoSource.swift@591d0d8f40 (telenok-main).
        var audioDuration: Double??
        
        init(part: Gakusuti.Playlist.Part) {
            self.part = part
        }
        
        deinit {
            self.disposable.dispose()
        }
    }
    
    private let context: AccountContext
    private let audioSessionManager: Nerorat
    private let call: Zefasef

    private let chunkPlayerPartsState = Promise<Nubomel>(Nubomel(duration: 10000000.0, content: .parts([])))
    private var parts: [Pegimadud] = [] {
        didSet {
            self.chunkPlayerPartsState.set(.single(Nubomel(duration: 10000000.0, content: .parts(self.parts))))
        }
    }
    
    private let player: Zuvatenus
    private let playerNode: Gugofi
    
    private var playerStatus: Safokafis?
    private var playerStatusDisposable: Zinetu?
    
    private var streamingContextDisposable: Zinetu?
    private var streamingContext: Gakusuti?
    private var playlistDisposable: Zinetu?
    
    private var partContexts: [Int: Fupotu] = [:]
    
    private var requestedSeekTimestamp: Double?
    
    init(
        context: AccountContext,
        audioSessionManager: Nerorat,
        call: Zefasef
    ) {
        self.context = context
        self.audioSessionManager = audioSessionManager
        self.call = call
        
        self.playerNode = Gugofi()
        
        var onSeeked: (() -> Void)?
        self.player = Gapilu(
            params: Gapilu.Tukezug(context: context),
            audioSessionManager: audioSessionManager,
            source: .externalParts(self.chunkPlayerPartsState.get()),
            video: true,
            enableSound: true,
            baseRate: 1.0,
            onSeeked: {
                onSeeked?()
            },
            playerNode: self.playerNode
        )
        
        super.init(frame: CGRect())
        
        self.addSubview(self.playerNode.view)

        onSeeked = {
        }
        
        self.playerStatusDisposable = (self.player.status
        |> deliverOnMainQueue).startStrict(next: { [weak self] status in
            guard let self else {
                return
            }
            self.updatePlayerStatus(status: status)
        })
        
        var didProcessFramesToDisplay = false
        self.playerNode.isHidden = true
        self.playerNode.hasSentFramesToDisplay = { [weak self] in
            guard let self, !didProcessFramesToDisplay else {
                return
            }
            didProcessFramesToDisplay = true
            self.playerNode.isHidden = false
        }
        
        if let call = call as? Rosevubud {
            self.streamingContextDisposable = (call.externalMediaStream.get()
            |> deliverOnMainQueue).startStrict(next: { [weak self] externalMediaStream in
                guard let self else {
                    return
                }
                self.streamingContext = externalMediaStream
                self.resetPlayback()
            })
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.playerStatusDisposable?.dispose()
        self.streamingContextDisposable?.dispose()
        self.playlistDisposable?.dispose()
    }
    
    private func updatePlayerStatus(status: Safokafis) {
        self.playerStatus = status
        
        self.updatePlaybackPositionIfNeeded()
    }
    
    private func resetPlayback() {
        self.parts = []
        
        self.playlistDisposable?.dispose()
        self.playlistDisposable = nil
        
        guard let streamingContext = self.streamingContext else {
            return
        }
        self.playlistDisposable = (streamingContext.playlistData()
        |> deliverOnMainQueue).startStrict(next: { [weak self] playlist in
            guard let self else {
                return
            }
            self.updatePlaylist(playlist: playlist)
        })
    }
    
    private func updatePlaylist(playlist: Gakusuti.Playlist) {
        var validPartIds: [Int] = []
        for part in playlist.parts.prefix(upTo: 4) {
            validPartIds.append(part.index)
            
            if self.partContexts[part.index] == nil {
                let partContext = Fupotu(part: part)
                self.partContexts[part.index] = partContext
                
                if let streamingContext = self.streamingContext {
                    partContext.disposable.set((streamingContext.partData(index: part.index)
                    |> deliverOn(Tafomefe.concurrentDefaultQueue())
                    |> map { data -> (file: EngineTempBoxFile, audioDuration: Double?)? in
                        guard let data, let movie = RustLiveStreamPart.movie(mp4: data) else {
                            return nil
                        }
                        let tempFile = EngineTempBox.shared.tempFile(fileName: "part.mp4")
                        if let _ = try? data.write(to: URL(fileURLWithPath: tempFile.path), options: .atomic) {
                            return (tempFile, RustLiveStreamPart.audioDuration(movie: movie))
                        } else {
                            EngineTempBox.shared.dispose(tempFile)
                            return nil
                        }
                    }
                    |> deliverOnMainQueue).startStrict(next: { [weak self, weak partContext] fileAndInfo in
                        guard let self, let partContext else {
                            return
                        }
                        if let (file, audioDuration) = fileAndInfo {
                            partContext.data = file
                            partContext.audioDuration = .some(audioDuration)
                        } else {
                            partContext.data = nil
                        }
                        self.updatePartContexts()
                    }))
                }
            }
        }
        
        var removedPartIds: [Int] = []
        for (id, _) in self.partContexts {
            if !validPartIds.contains(id) {
                removedPartIds.append(id)
            }
        }
        for id in removedPartIds {
            self.partContexts.removeValue(forKey: id)
        }
    }
    
    private func updatePartContexts() {
        var readyParts: [Pegimadud] = []
        let sortedContexts = self.partContexts.values.sorted(by: { $0.part.timestamp < $1.part.timestamp })
        outer: for i in 0 ..< sortedContexts.count {
            let partContext = sortedContexts[i]
            
            if let data = partContext.data {
                let offsetTime: Double
                if i != 0 {
                    var foundOffset: Double?
                    inner: for j in 0 ..< i {
                        let previousContext = sortedContexts[j]
                        if previousContext.part.index == partContext.part.index - 1 {
                            if let previousAudioDuration = previousContext.audioDuration {
                                if let previousResolvedOffset = previousContext.resolvedTimeOffset {
                                    if let audioDuration = previousAudioDuration {
                                        foundOffset = previousResolvedOffset + audioDuration
                                    } else {
                                        foundOffset = partContext.part.timestamp
                                    }
                                }
                            }
                            break inner
                        }
                    }
                    if let foundOffset {
                        partContext.resolvedTimeOffset = foundOffset
                        offsetTime = foundOffset
                    } else {
                        continue outer
                    }
                } else {
                    if let resolvedOffset = partContext.resolvedTimeOffset {
                        offsetTime = resolvedOffset
                    } else {
                        offsetTime = partContext.part.timestamp
                        partContext.resolvedTimeOffset = offsetTime
                    }
                }
                
                readyParts.append(Pegimadud(
                    startTime: partContext.part.timestamp,
                    endTime: partContext.part.timestamp + partContext.part.duration,
                    content: Pegimadud.Fumidepe(file: data),
                    codecName: nil,
                    offsetTime: offsetTime
                ))
            }
        }
        readyParts.sort(by: { $0.startTime < $1.startTime })
        self.parts = readyParts
        self.updatePlaybackPositionIfNeeded()
    }
    
    private func updatePlaybackPositionIfNeeded() {
        if let part = self.parts.first {
            if let playerStatus = self.playerStatus, playerStatus.timestamp < part.startTime {
                if self.requestedSeekTimestamp != part.startTime {
                    self.requestedSeekTimestamp = part.startTime
                    self.player.seek(timestamp: part.startTime, play: true)
                }
            }
        }
    }
    
    public func update(size: CGSize, transition: Baseven) {
        //transition.updateFrame(view: self.playerNode.view, frame: CGRect(origin: CGPoint(), size: size))
        self.playerNode.frame = CGRect(origin: CGPoint(), size: size)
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
