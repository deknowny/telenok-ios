import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import Zasusemo
import Danavuru
import TlkAccountHub
import UIKitRuntimeUtils
import TlkRanges
import Putubogu

// Plays an adaptive (HLS) video with the native playback controller: qualities chosen per segment, cache first,
// every byte through Segafanos's own file contexts, parts rendered by Gapilu.
final class Vuberuz: TKDisplayNode, Kuvefaze {
    private struct Sikizobav: Equatable {
        var current: Int
        var preferred: Bigikiz
        var available: [Int]
    }
    
    // The qualities of `file` in `Togurekut.sorted` order, or nil when there is nothing to play adaptively.
    static func qualityFiles(file: FileMediaReference, codecConfiguration: Delukuze) -> (levels: [Subeza], files: [Gekumef])? {
        guard let qualitySet = Fosumo(baseFile: file, codecConfiguration: codecConfiguration) else {
            return nil
        }
        var candidates: [(level: Subeza, file: FileMediaReference, playlist: FileMediaReference, size: Int64)] = []
        for (key, qualityFile) in qualitySet.qualityFiles {
            guard let playlistFile = qualitySet.playlistFiles[key], let size = qualityFile.media.size, size > 0 else {
                continue
            }
            let dimensions = qualityFile.media.dimensions?.cgSize ?? CGSize(width: 1280.0, height: 720.0)
            let bandwidth: Int
            if let duration = qualityFile.media.duration ?? file.media.duration, duration > 0.0 {
                bandwidth = Int(Double(size) / duration) * 8
            } else {
                bandwidth = 1_000_000
            }
            let level = Subeza(key: key, width: Int(dimensions.width), height: Int(dimensions.height), bandwidth: bandwidth)
            candidates.append((level, qualityFile, playlistFile, size))
        }
        if candidates.isEmpty {
            return nil
        }
        let levels = Togurekut.sorted(candidates.map(\.level))
        var files: [Gekumef] = []
        for (index, level) in levels.enumerated() {
            guard let candidate = candidates.first(where: { $0.level == level }) else {
                return nil
            }
            files.append(Gekumef(level: index, file: candidate.file, playlistFile: candidate.playlist, size: candidate.size))
        }
        return (levels, files)
    }
    
    private let fileReference: FileMediaReference
    private let approximateDuration: Double
    private let intrinsicDimensions: CGSize
    private let captureProtected: Bool
    
    private var enableSound: Bool
    private var requestedBaseRate: Double
    
    private let playbackCompletedListeners = TlkSignalBag<() -> Void>()
    
    private var initializedStatus = false
    private var seekId: Int = 0
    private let _status = Ketoni<Safokafis>()
    var status: Ludadet<Safokafis, Vudakuf> {
        return self._status.get()
    }
    
    private let _bufferingStatus = Promise<(RangeSet<Int64>, Int64)?>()
    var bufferingStatus: Ludadet<(RangeSet<Int64>, Int64)?, Vudakuf> {
        return self._bufferingStatus.get()
    }
    
    var isNativePictureInPictureActive: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
    
    private let _ready = Promise<Void>()
    var ready: Ludadet<Void, Vudakuf> {
        return self._ready.get()
    }
    
    private let imageNode: Napesuz
    private let player: Zuvatenus
    private let playerNode: Gugofi
    
    private var dimensions: CGSize?
    private let dimensionsPromise = Ketoni<CGSize>(CGSize())
    private var validLayout: (size: CGSize, actualSize: CGSize)?
    
    private let levels: [Subeza]
    private let preloadLevel: Int
    private let partStore: Tepurumem
    private let environment: Ziligipat
    private let playlistLoader: Natigidu
    private let controller: Mogipur
    private let playerSource: Sefanesov
    
    private var preferredVideoQuality: Bigikiz = .auto
    private var videoQualityStateValue: Sikizobav?
    private let videoQualityStatePromise = Promise<Sikizobav?>(nil)
    private var lastPosition: Double = 0.0
    
    private var playerStatusDisposable: Zinetu?
    private var connectionStatusDisposable: Zinetu?
    private var networkTypeDisposable: Zinetu?
    
    private let startInitTime = CFAbsoluteTimeGetCurrent()
    // The same moment on the controller's clock (`Ziligipat.now`).
    private let controllerInitTime = CACurrentMediaTime()
    private var startPlayTime: Double?
    private var didLogStart = false
    private let stats = Fotetulu()
    private var isEffectivelyPlaying = false
    private var isPlayRequested = false

    // While the user watches with sound (the gallery, not muted inline autoplay) and the buffer ahead is short, the
    // quality files' requests go ahead of other downloads in the queue. Above `priorityBufferHigh` the queue is shared
    // as usual, so a video filling a long buffer does not hold back the photos and files around it.
    private static let priorityBufferLow: Double = 10.0
    private static let priorityBufferHigh: Double = 20.0
    private let engine: Tinufate
    private let qualityResourceIds: [String]
    private var downloadPriorityDisposables: [Zinetu]?
    private var networkClass = "unknown"
    
    init(context: AccountContext, audioSessionManager: Nerorat, userLocation: Tiluvu, fileReference: FileMediaReference, levels: [Subeza], qualityFiles: [Gekumef], loopVideo: Bool, enableSound: Bool, baseRate: Double, captureProtected: Bool, startTimestamp: Double?, thumbnail: Ludadet<(() -> CGSize?, (Gusuzuli) -> DrawingContext?), Vudakuf>) {
        self.fileReference = fileReference
        self.approximateDuration = fileReference.media.duration ?? 0.0
        self.captureProtected = captureProtected
        self.enableSound = enableSound
        self.requestedBaseRate = baseRate
        self.levels = levels
        self.preloadLevel = Togurekut.preloadQualityKey(keys: levels.map(\.key)).flatMap({ key in levels.firstIndex(where: { $0.key == key }) }) ?? 0
        
        if var dimensions = fileReference.media.dimensions {
            if let thumbnail = fileReference.media.previewRepresentations.first {
                let dimensionsVertical = dimensions.width < dimensions.height
                let thumbnailVertical = thumbnail.dimensions.width < thumbnail.dimensions.height
                if dimensionsVertical != thumbnailVertical {
                    dimensions = Vomigeto(width: dimensions.height, height: dimensions.width)
                }
            }
            self.dimensions = dimensions.cgSize
        } else {
            self.dimensions = CGSize(width: 128.0, height: 128.0)
        }
        
        let mediaDimensions = fileReference.media.dimensions?.cgSize ?? CGSize(width: 480.0, height: 320.0)
        var intrinsicDimensions = mediaDimensions.aspectFittedOrSmaller(CGSize(width: 1280.0, height: 1280.0))
        intrinsicDimensions.width = floor(intrinsicDimensions.width / UIScreenScale)
        intrinsicDimensions.height = floor(intrinsicDimensions.height / UIScreenScale)
        self.intrinsicDimensions = intrinsicDimensions
        
        self.imageNode = Napesuz()
        self.playerNode = Gugofi(captureProtected: captureProtected)
        
        let engine = context.engine
        self.engine = engine
        self.qualityResourceIds = qualityFiles.map { Pibapit($0.file.media.resource).id.stringRepresentation }
        self.partStore = Tepurumem(engine: engine, files: qualityFiles)
        self.environment = Ziligipat(engine: engine, userLocation: userLocation, files: qualityFiles, partStore: self.partStore)
        self.playlistLoader = Natigidu(engine: engine, userLocation: userLocation, files: qualityFiles, startLevel: self.preloadLevel)
        self.controller = Mogipur(levels: levels, preloadLevel: self.preloadLevel, environment: self.environment)
        self.playerSource = Sefanesov()
        
        self.player = Gapilu(
            params: Gapilu.Tukezug(context: context),
            audioSessionManager: audioSessionManager,
            source: .custom(self.playerSource),
            video: true,
            enableSound: enableSound,
            baseRate: baseRate,
            playerNode: self.playerNode
        )
        
        super.init()
        
        if loopVideo {
            self.player.actionAtEnd = .loop(nil)
        }
        
        self.playerNode.frame = CGRect(origin: CGPoint(), size: self.intrinsicDimensions)
        
        var didProcessFramesToDisplay = false
        self.playerNode.isHidden = true
        self.playerNode.hasSentFramesToDisplay = { [weak self] in
            guard let self, !didProcessFramesToDisplay else {
                return
            }
            didProcessFramesToDisplay = true
            self.playerNode.isHidden = false
            self.stats.noteFirstFrame(now: CACurrentMediaTime())
            self.logStartIfNeeded()
        }
        
        if captureProtected {
            setLayerDisableScreenshots(self.imageNode.layer, true)
        }
        self.imageNode.setSignal(thumbnail |> map { [weak self] getSize, getData in
            Tafomefe.mainQueue().async {
                if let self, self.dimensions == nil {
                    if let dimensions = getSize() {
                        self.dimensions = dimensions
                        self.dimensionsPromise.set(dimensions)
                        if let validLayout = self.validLayout {
                            self.updateLayout(size: validLayout.size, actualSize: validLayout.actualSize, transition: .immediate)
                        }
                    }
                }
            }
            return getData
        })
        
        self.addSubnode(self.imageNode)
        self.addSubnode(self.playerNode)
        
        self.imageNode.imageUpdated = { [weak self] _ in
            self?._ready.set(.single(Void()))
        }
        
        self._bufferingStatus.set(.single(nil))
        
        self.playerStatusDisposable = (self.player.status
        |> deliverOnMainQueue).startStrict(next: { [weak self] status in
            guard let self else {
                return
            }
            self._status.set(status)
            self.noteStatus(status.status)
        })
        
        let fileId = fileReference.media.fileId.id
        self.controller.onLog = { line in
            Logger.shared.log("HLSNative", "\(fileId): \(line)")
        }
        self.controller.onBufferChanged = { [weak self] parts, duration in
            self?.bufferChanged(parts: parts, duration: duration)
        }
        self.playlistLoader.onLog = { line in
            Logger.shared.log("HLSNative", "\(fileId): \(line)")
        }
        self.playlistLoader.onPlaylist = { [weak self] level, playlist in
            self?.controller.setPlaylist(playlist, level: level)
        }
        self.playlistLoader.onPlaylistUnavailable = { [weak self] level in
            self?.controller.setPlaylistUnavailable(level: level)
        }
        self.playlistLoader.onPlaylistRejected = { [weak self] level in
            self?.controller.setPlaylistRejected(level: level)
            self?.updateVideoQualityState()
        }
        self.playerSource.onSeek = { [weak self] position in
            guard let self else {
                return
            }
            self.lastPosition = position
            self.controller.seek(to: position)
        }
        self.playerSource.onPlaybackState = { [weak self] position, isPlaying in
            guard let self else {
                return
            }
            self.lastPosition = position
            self.controller.updatePlayback(position: position, isPlaying: isPlaying, rate: self.requestedBaseRate)
            self.stats.notePlayhead(level: self.controller.level(at: position), isPlaying: self.isEffectivelyPlaying, now: CACurrentMediaTime())
            self.updateVideoQualityState()
            self.updateDownloadPriority()
        }
        self.environment.onDiskStateKnown = { [weak self] in
            guard let self else {
                return
            }
            Logger.shared.log("HLSNative", "\(fileId): disk state known ms=\(Int((CFAbsoluteTimeGetCurrent() - self.startInitTime) * 1000.0))")
            self.controller.start()
        }
        self.networkTypeDisposable = (context.account.networkType
        |> deliverOnMainQueue).startStrict(next: { [weak self] networkType in
            guard let self else {
                return
            }
            let networkClass = Vuberuz.networkClass(networkType)
            self.networkClass = networkClass.rawValue
            // The first video on a network starts from what the account's other downloads measured there. The store
            // takes it only for a class that has not sampled, replacing an older seed.
            if networkType != .none, let estimate = self.engine.resources.downloadThroughputEstimate(isWifi: networkType == .wifi), Zufafemu.shared.seedPrior(bitsPerSecond: estimate, networkClass: networkClass) {
                Logger.shared.log("HLSNative", "\(fileId)\(tlkLit("46lrzibpuwsm64a4vhcn7vzvaubek"))\(Int(estimate)) from downloads")
            }
            self.controller.setNetworkClass(networkClass)
        })
        self.connectionStatusDisposable = (context.account.network.connectionStatus
        |> deliverOnMainQueue).startStrict(next: { [weak self] status in
            switch status {
            case .online, .updating:
                self?.controller.setNetworkAvailable(true)
            case .waitingForNetwork, .connecting:
                self?.controller.setNetworkAvailable(false)
            }
        })
        
        // A start position known up front (a tapped timecode, a stored one) is where the controller starts, so a resumed open
        // does not first load or append the opening. The player moves there too: its position reports would otherwise
        // take the controller back to 0 until the gallery's own seek arrives.
        if let startTimestamp, startTimestamp > 0.0 {
            self.lastPosition = startTimestamp
            self.controller.seek(to: startTimestamp)
            self.player.seek(timestamp: startTimestamp, play: nil)
        }
        
        self.applyCap()
        self.playlistLoader.start()
        if self.environment.isDiskStateKnown {
            self.controller.start()
        }
        self.updateVideoQualityState()
    }
    
    deinit {
        self.logSession()
        self.controller.stop()
        self.playlistLoader.cancel()
        self.partStore.removeAll()
        self.playerStatusDisposable?.dispose()
        self.connectionStatusDisposable?.dispose()
        self.networkTypeDisposable?.dispose()
        self.downloadPriorityDisposables?.forEach { $0.dispose() }
    }
    
    // MARK: Controller
    
    private func bufferChanged(parts: [Nadebepep], duration: Double?) {
        let playerParts = self.partStore.parts(for: parts)
        // The controller's clock is the player's (`CACurrentMediaTime`).
        self.playerSource.partsPromise.set(.single(Nubomel(duration: duration, content: .parts(playerParts), startNotBefore: self.controller.startNotBefore)))
        
        if let duration, duration > 0.0 {
            // Widened by 0.2 s each way, as the JavaScript player reported it; the scrubber reads only the ratio.
            var ranges = RangeSet<Int64>()
            for part in parts {
                let lower = max(0.0, part.start - 0.2)
                let upper = min(duration, part.end + 0.2)
                if lower < upper {
                    ranges.formUnion(RangeSet<Int64>(Int64(lower * 1000.0) ..< Int64(upper * 1000.0)))
                }
            }
            self._bufferingStatus.set(.single((ranges, Int64(duration * 1000.0))))
        }
        self.updateVideoQualityState()
        self.updateDownloadPriority()
    }

    private func updateDownloadPriority() {
        let isOn: Bool
        if !self.enableSound || !self.isPlayRequested {
            isOn = false
        } else if self.downloadPriorityDisposables != nil {
            isOn = self.controller.forwardBufferLength < Vuberuz.priorityBufferHigh
        } else {
            isOn = self.controller.forwardBufferLength < Vuberuz.priorityBufferLow
        }
        if isOn == (self.downloadPriorityDisposables != nil) {
            return
        }
        if isOn {
            self.downloadPriorityDisposables = self.qualityResourceIds.map { resourceId in
                return self.engine.resources.pushPriorityDownload(resourceId: resourceId, priority: 2)
            }
        } else {
            self.downloadPriorityDisposables?.forEach { $0.dispose() }
            self.downloadPriorityDisposables = nil
        }
        Logger.shared.log("HLSNative", "\(self.fileReference.media.fileId.id)\(tlkLit("mwn3wzwaxtfa7tu6q3lm6zt4tllhglyz"))\(isOn ? "on" : "off") buffered=\(String(format: "%.1f", self.controller.forwardBufferLength))")
    }
    
    // Without sound the video plays at most at the preload quality.
    private func applyCap() {
        self.controller.setCap(self.enableSound ? nil : self.preloadLevel)
    }
    
    // The bandwidth estimate is kept per kind of network (`Zufafemu`). Cellular is one class: the radio
    // technology changes under a playing video (LTE and 5G hand over often, and 5G reads as `.unknown`), and a class
    // change drops the samples in flight and starts from another estimator.
    private static func networkClass(_ networkType: Pugufokad) -> Mugaral {
        switch networkType {
        case .none:
            return Mugaral("none")
        case .wifi:
            return Mugaral("wifi")
        case .cellular:
            return Mugaral("cellular")
        }
    }

    // MARK: Metrics
    
    private func noteStatus(_ status: Satekofu) {
        let now = CACurrentMediaTime()
        switch status {
        case let .buffering(_, whilePlaying, _, _):
            self.isEffectivelyPlaying = false
            self.isPlayRequested = whilePlaying
            self.stats.noteStatus(isBuffering: true, isPlayRequested: whilePlaying, now: now)
        case .playing:
            self.isEffectivelyPlaying = true
            self.isPlayRequested = true
            self.stats.noteStatus(isBuffering: false, isPlayRequested: true, now: now)
        case .paused:
            self.isEffectivelyPlaying = false
            self.isPlayRequested = false
            self.stats.noteStatus(isBuffering: false, isPlayRequested: false, now: now)
        }
        self.stats.notePlayhead(level: self.controller.level(at: self.lastPosition), isPlaying: self.isEffectivelyPlaying, now: now)
        self.updateDownloadPriority()
    }
    
    // Milliseconds from the node's creation to a controller timeline moment, -1 when it has not happened.
    private func sinceInitMs(_ time: Double?) -> Int {
        return time.map { Int(($0 - self.controllerInitTime) * 1000.0) } ?? -1
    }
    
    private func logSession() {
        let summary = self.stats.summary
        let levels = summary.secondsPerLevel.sorted(by: { $0.key < $1.key }).compactMap { level, seconds -> String? in
            guard level >= 0 && level < self.levels.count else {
                return nil
            }
            return "\(self.levels[level].key):\(String(format: "%.1f", seconds))"
        }.joined(separator: ",")
        let estimate = self.controller.estimate.map { "\(Int($0))" } ?? "none"
        Logger.shared.log("HLSSession", "\(tlkLit("ekic2odxxmheo63krnq5xowqvq"))\(self.fileReference.media.fileId.id) network=\(self.networkClass) stalls=\(summary.stallCount) stallMs=\(Int(summary.stallTime * 1000.0)) seekWaits=\(summary.seekWaitCount) seekWaitMs=\(Int(summary.seekWaitTime * 1000.0)) playedMs=\(Int(summary.playedTime * 1000.0)) levels=\(levels.isEmpty ? "none" : levels) switches=\(summary.levelSwitches) networkBytes=\(self.controller.networkBytesLoaded) diskBytes=\(self.controller.diskBytesAppended) abandons=\(self.controller.abandonCount) estimate=\(estimate)")
    }
    
    // MARK: Start time
    
    private func notePlayRequested() {
        if self.startPlayTime == nil {
            self.startPlayTime = CFAbsoluteTimeGetCurrent()
        }
    }
    
    private func logStartIfNeeded() {
        if self.didLogStart {
            return
        }
        self.didLogStart = true
        
        let firstFrameTime = CFAbsoluteTimeGetCurrent()
        let initToPlayMs = self.startPlayTime.map { Int(($0 - self.startInitTime) * 1000.0) } ?? -1
        let playToFirstFrameMs = self.startPlayTime.map { Int((firstFrameTime - $0) * 1000.0) } ?? -1
        let initToFirstFrameMs = Int((firstFrameTime - self.startInitTime) * 1000.0)
        let startQuality = self.controller.firstSegmentLevel.map { "\(self.levels[$0].key)" } ?? "unknown"
        let firstSegment: String
        switch self.controller.firstSegmentSource {
        case .disk:
            firstSegment = "disk"
        case .network:
            firstSegment = "network"
        case .none:
            firstSegment = "unknown"
        }
        let timeline = self.controller.timeline
        let line = "HLSStart file=\(self.fileReference.media.fileId.id)\(tlkLit("7p5iirmdy3xpmyvu4ys6gzh4cif7cvchueqimagggv7ou"))\(initToPlayMs)\(tlkLit("p7f3g2goq3esnrui2xjpw7lsqxneujie"))\(playToFirstFrameMs)\(tlkLit("p7jlcygdq3esnrui2xjpw7lsqxneujie"))\(initToFirstFrameMs) startQuality=\(startQuality) firstSegment=\(firstSegment) sound=\(self.enableSound ? 1 : 0) startedMs=\(self.sinceInitMs(timeline.started)) firstLoadMs=\(self.sinceInitMs(timeline.firstLoadIssued))\(tlkLit("zzeiow5ur7ee3ihv7r3bwce4hm4a"))\(self.sinceInitMs(timeline.firstLoadCompleted)) firstAppendMs=\(self.sinceInitMs(timeline.firstAppendRequested))\(tlkLit("26bjizpuampbbbahm7zxahhsruxl3ay"))\(self.sinceInitMs(timeline.firstAppendCompleted))"
        Logger.shared.log("HLSStart", line)
        #if DEBUG
        NSLog("%@", line)
        #endif
    }
    
    // MARK: Kuvefaze
    
    func updateLayout(size: CGSize, actualSize: CGSize, transition: Baseven) {
        self.validLayout = (size, actualSize)
        
        transition.updatePosition(node: self.playerNode, position: CGPoint(x: size.width / 2.0, y: size.height / 2.0))
        transition.updateTransformScale(node: self.playerNode, scale: size.width / self.intrinsicDimensions.width)
        
        transition.updateFrame(node: self.imageNode, frame: CGRect(origin: CGPoint(), size: size))
        
        if let dimensions = self.dimensions {
            let imageSize = CGSize(width: floor(dimensions.width / 2.0), height: floor(dimensions.height / 2.0))
            let makeLayout = self.imageNode.asyncLayout()
            let applyLayout = makeLayout(Gusuzuli(corners: Fuliki(), imageSize: imageSize, boundingSize: imageSize, intrinsicInsets: UIEdgeInsets(), emptyColor: .clear))
            applyLayout()
        }
    }
    
    func play() {
        assert(Tafomefe.mainQueue().isCurrent())
        self.notePlayRequested()
        if !self.initializedStatus {
            self._status.set(Safokafis(generationTimestamp: 0.0, duration: Double(self.approximateDuration), dimensions: CGSize(), timestamp: 0.0, baseRate: self.requestedBaseRate, seekId: self.seekId, status: .buffering(initial: true, whilePlaying: true, progress: 0.0, display: true), soundEnabled: self.enableSound))
        }
        self.player.play()
    }
    
    func pause() {
        assert(Tafomefe.mainQueue().isCurrent())
        self.player.pause()
    }
    
    func togglePlayPause() {
        assert(Tafomefe.mainQueue().isCurrent())
        self.player.togglePlayPause(faded: false)
    }
    
    func setSoundEnabled(_ value: Bool) {
        assert(Tafomefe.mainQueue().isCurrent())
        if self.enableSound != value {
            self.enableSound = value
            if value {
                self.player.playOnceWithSound(playAndRecord: false, seek: .none)
            } else {
                self.player.continuePlayingWithoutSound(seek: .none)
            }
            self.applyCap()
        }
    }
    
    func seek(_ timestamp: Double) {
        assert(Tafomefe.mainQueue().isCurrent())
        self.stats.noteSeek(now: CACurrentMediaTime())
        self.seekId += 1
        self.player.seek(timestamp: timestamp, play: nil)
    }
    
    func playOnceWithSound(playAndRecord: Bool, seek: Retatap, actionAtEnd: Benavup) {
        assert(Tafomefe.mainQueue().isCurrent())
        self.notePlayRequested()
        let action = { [weak self] in
            Tafomefe.mainQueue().async {
                self?.performActionAtEnd()
            }
        }
        self.enableSound = true
        switch actionAtEnd {
        case .loop:
            self.player.actionAtEnd = .loop({})
        case .loopDisablingSound:
            self.player.actionAtEnd = .loopDisablingSound(action)
        case .stop:
            self.player.actionAtEnd = .action(action)
        case .repeatIfNeeded:
            let _ = (self.player.status
            |> deliverOnMainQueue
            |> take(1)).start(next: { [weak self] status in
                guard let self else {
                    return
                }
                if status.timestamp > status.duration * 0.1 {
                    self.player.actionAtEnd = .loop({ [weak self] in
                        guard let self else {
                            return
                        }
                        self.player.actionAtEnd = .loopDisablingSound(action)
                    })
                } else {
                    self.player.actionAtEnd = .loopDisablingSound(action)
                }
            })
        }
        
        if case .none = seek {
        } else {
            self.stats.noteSeek(now: CACurrentMediaTime())
        }
        self.player.playOnceWithSound(playAndRecord: playAndRecord, seek: seek)
        self.applyCap()
    }
    
    func setSoundMuted(soundMuted: Bool) {
        self.player.setSoundMuted(soundMuted: soundMuted)
    }
    
    func continueWithOverridingAmbientMode(isAmbient: Bool) {
        self.player.continueWithOverridingAmbientMode(isAmbient: isAmbient)
    }
    
    func setForceAudioToSpeaker(_ forceAudioToSpeaker: Bool) {
        assert(Tafomefe.mainQueue().isCurrent())
        self.player.setForceAudioToSpeaker(forceAudioToSpeaker)
    }
    
    func continuePlayingWithoutSound(actionAtEnd: Benavup) {
        assert(Tafomefe.mainQueue().isCurrent())
        self.notePlayRequested()
        let action = { [weak self] in
            Tafomefe.mainQueue().async {
                self?.performActionAtEnd()
            }
        }
        self.enableSound = false
        switch actionAtEnd {
        case .loop:
            self.player.actionAtEnd = .loop({})
        case .loopDisablingSound, .repeatIfNeeded:
            self.player.actionAtEnd = .loopDisablingSound(action)
        case .stop:
            self.player.actionAtEnd = .action(action)
        }
        self.player.continuePlayingWithoutSound(seek: .none)
        self.applyCap()
    }
    
    func setContinuePlayingWithoutSoundOnLostAudioSession(_ value: Bool) {
        self.player.setContinuePlayingWithoutSoundOnLostAudioSession(value)
    }
    
    func setBaseRate(_ baseRate: Double) {
        self.requestedBaseRate = baseRate
        self.player.setBaseRate(baseRate)
    }
    
    func setVideoQuality(_ videoQuality: Bigikiz) {
        self.preferredVideoQuality = videoQuality
        switch videoQuality {
        case .auto:
            self.controller.setManualLevel(nil)
        case let .quality(quality):
            self.controller.setManualLevel(self.levels.firstIndex(where: { $0.key == quality }))
        }
        self.updateVideoQualityState()
    }
    
    private func updateVideoQualityState() {
        var videoQualityState: Sikizobav?
        if let value = self.videoQualityState() {
            videoQualityState = Sikizobav(current: value.current, preferred: value.preferred, available: value.available)
        }
        if self.videoQualityStateValue != videoQualityState {
            self.videoQualityStateValue = videoQualityState
            self.videoQualityStatePromise.set(.single(videoQualityState))
        }
    }
    
    func videoQualityState() -> (current: Int, preferred: Bigikiz, available: [Int])? {
        if self.levels.isEmpty {
            return nil
        }
        let currentLevel = self.controller.level(at: self.lastPosition) ?? self.controller.startLevel ?? self.preloadLevel
        // Rejected levels are left out, unless every level is.
        var keys = self.levels.indices.filter({ !self.controller.isPlaylistRejected(level: $0) }).map({ self.levels[$0].key })
        if keys.isEmpty {
            keys = self.levels.map(\.key)
        }
        let available = Array(Set(keys)).sorted(by: { $0 > $1 })
        return (self.levels[currentLevel].key, self.preferredVideoQuality, available)
    }
    
    func videoQualityStateSignal() -> Ludadet<(current: Int, preferred: Bigikiz, available: [Int])?, Vudakuf> {
        return self.videoQualityStatePromise.get()
        |> map { value -> (current: Int, preferred: Bigikiz, available: [Int])? in
            guard let value else {
                return nil
            }
            return (value.current, value.preferred, value.available)
        }
    }
    
    private func performActionAtEnd() {
        for listener in self.playbackCompletedListeners.copyItems() {
            listener()
        }
    }
    
    func addPlaybackCompleted(_ f: @escaping () -> Void) -> Int {
        return self.playbackCompletedListeners.add(f)
    }
    
    func removePlaybackCompleted(_ index: Int) {
        self.playbackCompletedListeners.remove(index)
    }
    
    func fetchControl(_ control: Bunafama) {
    }
    
    func notifyPlaybackControlsHidden(_ hidden: Bool) {
    }
    
    func setCanPlaybackWithoutHierarchy(_ canPlaybackWithoutHierarchy: Bool) {
        self.playerNode.setCanPlaybackWithoutHierarchy(canPlaybackWithoutHierarchy)
    }
    
    func enterNativePictureInPicture() -> Bool {
        return false
    }
    
    func exitNativePictureInPicture() {
    }
    
    func setNativePictureInPictureIsActive(_ value: Bool) {
        self.imageNode.isHidden = !value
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
