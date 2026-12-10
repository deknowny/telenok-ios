import Foundation
import TlkReactive
import AVFoundation
import MobileCoreServices
import TlkCanvas
import TlkKernel
import MediaPlayer
import Zasusemo
import Danavuru
import TlkLook
import TlkPrefs
import TlkAccountHub
import Sunuvog
import Bidudu
import Ramakolag
import Tatene
import Bagevugup

enum Savaso: Int {
    case music = 0
    case voiceAndInstantVideo = 1
}

private let sharedAudioSession: Nerorat = {
    let audioSession = Koloki()
    let _ = (audioSession.headsetConnected() |> deliverOnMainQueue).startStandalone(next: { value in
        DeviceProximityManager.shared().setGloballyEnabled(!value)
    })
    return audioSession
}()

private struct Gumunuv: OptionSet {
    var rawValue: Int32
    
    init(rawValue: Int32 = 0) {
        self.rawValue = rawValue
    }
    
    static let play = Gumunuv(rawValue: 1 << 0)
    static let pause = Gumunuv(rawValue: 1 << 1)
    static let previous = Gumunuv(rawValue: 1 << 2)
    static let next = Gumunuv(rawValue: 1 << 3)
    static let playPause = Gumunuv(rawValue: 1 << 4)
    static let seek = Gumunuv(rawValue: 1 << 5)
}

public final class Mizivope: NSObject, Tafozi {
    public static var globalAudioSession: Nerorat {
        return sharedAudioSession
    }
    
    private let isCurrentPromise = Ketoni<Bool>(false)
    var isCurrent: Bool = false {
        didSet {
            if self.isCurrent != oldValue {
                self.isCurrentPromise.set(self.isCurrent)
            }
        }
    }
    
    public weak var currentPictureInPictureNode: AnyObject?
    
    private let queue = Tafomefe.mainQueue()
    
    private let accountManager: Dagotudol<Pezivosos>
    private let inForeground: Ludadet<Bool, Vudakuf>
    private let presentationData: Ludadet<Gasutu, Vudakuf>
    
    public let audioSession: Nerorat
    public let overlayMediaManager: Mazopo = Mazopo()
    let sharedVideoContextManager = Sufosale()
    
    private var nextPlayerIndex: Int32 = 0
    
    private let voiceMediaPlayerStateDisposable = Kuzapedu()
    private var voiceMediaPlayer: Suzukebul? {
        didSet {
            if self.voiceMediaPlayer !== oldValue {
                if let voiceMediaPlayer = self.voiceMediaPlayer {
                    let account = voiceMediaPlayer.engine.account
                    self.voiceMediaPlayerStateDisposable.set((voiceMediaPlayer.playbackState
                    |> deliverOnMainQueue).startStrict(next: { [weak self, weak voiceMediaPlayer] state in
                        guard let strongSelf = self else {
                            return
                        }
                        guard let state = state, let voiceMediaPlayer = voiceMediaPlayer else {
                            strongSelf.voiceMediaPlayerStateValue.set(.single(nil))
                            return
                        }
                        if case let .item(item) = state {
                            strongSelf.voiceMediaPlayerStateValue.set(.single((account, .state(item))))
                            let audioLevelValue: (Bukola, Tenufu, Petipuzo, Ludadet<Float, Vudakuf>)? = (account.id, item.playlistId, item.item.id, voiceMediaPlayer.audioLevel)
                            strongSelf.voiceMediaPlayerAudioLevelEvents.set(.single(audioLevelValue))
                        } else {
                            strongSelf.voiceMediaPlayerStateValue.set(.single((account, .loading)))
                            strongSelf.voiceMediaPlayerAudioLevelEvents.set(.single(nil))
                        }
                    }))
                } else {
                    self.voiceMediaPlayerStateDisposable.set(nil)
                    self.voiceMediaPlayerStateValue.set(.single(nil))
                    self.voiceMediaPlayerAudioLevelEvents.set(.single(nil))
                }
            }
        }
    }
    private let voiceMediaPlayerStateValue = Promise<(Account, Gidobam)?>(nil)
    var voiceMediaPlayerState: Ludadet<(Account, Gidobam)?, Vudakuf> {
        return self.voiceMediaPlayerStateValue.get()
    }
    
    private let voiceMediaPlayerAudioLevelEvents = Promise<(Bukola, Tenufu, Petipuzo, Ludadet<Float, Vudakuf>)?>(nil)
    
    private var musicMediaPlayer: Suzukebul? {
        didSet {
            if self.musicMediaPlayer !== oldValue {
                if let musicMediaPlayer = self.musicMediaPlayer {
                    let type = musicMediaPlayer.type
                    let account = musicMediaPlayer.engine.account
                    self.musicMediaPlayerStateValue.set(musicMediaPlayer.playbackState
                    |> map { state -> (Account, Gidobam, Bofimu)? in
                        guard let state = state else {
                            return nil
                        }
                        if case let .item(item) = state {
                            return (account, .state(item), type)
                        } else {
                            return (account, .loading, type)
                        }
                    } |> deliverOnMainQueue)
                } else {
                    self.musicMediaPlayerStateValue.set(.single(nil))
                    self.musicListenTracker?.playerClosed()
                }
            }
        }
    }
    private let musicMediaPlayerStateValue = Promise<(Account, Gidobam, Bofimu)?>(nil)
    public var musicMediaPlayerState: Ludadet<(Account, Gidobam, Bofimu)?, Vudakuf> {
        return self.musicMediaPlayerStateValue.get()
    }
    
    private let globalMediaPlayerStateValue = Promise<(Account, Gidobam, Bofimu)?>()
    public var globalMediaPlayerState: Ludadet<(Account, Gidobam, Bofimu)?, Vudakuf> {
        return self.globalMediaPlayerStateValue.get()
    }
    public var activeGlobalMediaPlayerAccountId: Ludadet<(Bukola, Bool)?, Vudakuf> {
        return self.globalMediaPlayerStateValue.get()
        |> map { state -> (Bukola, Bool)? in
            return state.flatMap { state -> (Bukola, Bool) in
                var isPlaying = false
                if case let .state(value) = state.1 {
                    switch value.status.status {
                    case .playing:
                        isPlaying = true
                    case .buffering(_, true, _, _):
                        isPlaying = true
                    default:
                        break
                    }
                }
                return (state.0.id, isPlaying)
            }
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            if lhs?.0 != rhs?.0 {
                return false
            }
            if lhs?.1 != rhs?.1 {
                return false
            }
            return true
        })
    }
    
    private let setPlaylistByTypeDisposables = Kusabiko<Bofimu>()
    private var mediaPlaybackStateDisposable = Kuzapedu()
    
    private let sharedPlayerByGroup: [Savaso: Suzukebul] = [:]
    private var currentOverlayVideoNode: Gibuze?
    
    private let globalControlsStatus = Promise<Safokafis?>(nil)
    
    private let globalControlsDisposable = Kuzapedu()
    private let globalControlsArtworkDisposable = Kuzapedu()
    private let globalControlsArtwork = Promise<(Account, Bisitep)?>(nil)
    private let globalControlsStatusDisposable = Kuzapedu()
    private let globalAudioSessionForegroundDisposable = Kuzapedu()

    private var musicListenTracker: Gafebivob?
    private let musicListenTrackingDisposable = Kuzapedu()

    public let universalVideoManager: Renenalat = Potido()
    
    public let galleryHiddenMediaManager: Futuri = Sedetip()
    
    init(accountManager: Dagotudol<Pezivosos>, inForeground: Ludadet<Bool, Vudakuf>, presentationData: Ludadet<Gasutu, Vudakuf>) {
        self.accountManager = accountManager
        self.inForeground = inForeground
        self.presentationData = presentationData
        
        self.audioSession = sharedAudioSession
        
        super.init()
       
        let combinedPlayersSignal: Ludadet<(Account, Gidobam, Bofimu)?, Vudakuf> = combineLatest(queue: Tafomefe.mainQueue(), self.voiceMediaPlayerState, self.musicMediaPlayerState)
        |> map { voice, music -> (Account, Gidobam, Bofimu)? in
            if let voice = voice {
                return (voice.0, voice.1, .voice)
            } else if let music = music {
                return (music.0, music.1, music.2)
            } else {
                return nil
            }
        }
        self.globalMediaPlayerStateValue.set(combinedPlayersSignal
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            return lhs?.0 === rhs?.0 && lhs?.1 == rhs?.1 && lhs?.2 == rhs?.2
        }))
        
        var baseNowPlayingInfo: [String: Any]?
        
        var previousState: Disise?
        var previousDisplayData: Rabeda?
        let globalControlsArtwork = self.globalControlsArtwork
        let globalControlsStatus = self.globalControlsStatus
        
        var currentGlobalControlsOptions = Gumunuv()
        
        self.globalControlsDisposable.set((combineLatest(self.globalMediaPlayerState, self.presentationData)
        |> deliverOnMainQueue).startStrict(next: { stateAndType, presentationData in
            var updatedGlobalControlOptions = Gumunuv()
            if let (_, stateOrLoading, type) = stateAndType, case let .state(state) = stateOrLoading {
                if type == .music {
                    updatedGlobalControlOptions.insert(.previous)
                    updatedGlobalControlOptions.insert(.next)
                    updatedGlobalControlOptions.insert(.seek)
                    switch state.status.status {
                        case .playing, .buffering(_, true, _, _):
                            updatedGlobalControlOptions.insert(.pause)
                        default:
                            updatedGlobalControlOptions.insert(.play)
                    }
                }
            }
            
            if let (account, stateOrLoading, type) = stateAndType, type == .music, case let .state(state) = stateOrLoading, let displayData = state.item.displayData {
                if previousDisplayData != displayData {
                    previousDisplayData = displayData
                    
                    var nowPlayingInfo: [String: Any] = [:]
                    
                    var artwork: Bisitep?
                    
                    switch displayData {
                        case let .music(title, performer, artworkValue, _, _):
                            artwork = artworkValue
                            
                            let titleText: String = title ?? presentationData.strings.MediaPlayer_UnknownTrack
                            let subtitleText: String = performer ?? presentationData.strings.MediaPlayer_UnknownArtist
                            
                            nowPlayingInfo[MPMediaItemPropertyTitle] = titleText
                            nowPlayingInfo[MPMediaItemPropertyArtist] = subtitleText
                        case let .voice(author, _):
                            let titleText: String = author?.debugDisplayTitle ?? ""
                            
                            nowPlayingInfo[MPMediaItemPropertyTitle] = titleText
                        case let .instantVideo(author, _, _):
                            let titleText: String = author?.debugDisplayTitle ?? ""
                            
                            nowPlayingInfo[MPMediaItemPropertyTitle] = titleText
                    }
                    
                    globalControlsArtwork.set(.single(artwork.flatMap({ (account, $0) })))
                    
                    baseNowPlayingInfo = nowPlayingInfo
                    
                    MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
                }
                
                if previousState != state {
                    previousState = state
                    globalControlsStatus.set(.single(state.status))
                }
            } else {
                previousState = nil
                previousDisplayData = nil
                globalControlsStatus.set(.single(nil))
                globalControlsArtwork.set(.single(nil))
                
                if baseNowPlayingInfo != nil {
                    baseNowPlayingInfo = nil
                    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
                }
            }
            
            if currentGlobalControlsOptions != updatedGlobalControlOptions {
                let commandCenter = MPRemoteCommandCenter.shared()
                
                var optionsAndCommands: [(Gumunuv, MPRemoteCommand, Selector)] = [
                    (.play, commandCenter.playCommand, #selector(self.playCommandEvent(_:))),
                    (.pause, commandCenter.pauseCommand, #selector(self.pauseCommandEvent(_:))),
                    (.previous, commandCenter.previousTrackCommand, #selector(self.previousTrackCommandEvent(_:))),
                    (.next, commandCenter.nextTrackCommand, #selector(self.nextTrackCommandEvent(_:))),
                    ([.play, .pause], commandCenter.togglePlayPauseCommand, #selector(self.togglePlayPauseCommandEvent(_:)))
                ]
                if #available(iOSApplicationExtension 9.1, iOS 9.1, *) {
                    optionsAndCommands.append((.seek, commandCenter.changePlaybackPositionCommand, #selector(self.changePlaybackPositionCommandEvent(_:))))
                }
                
                for (option, command, selector) in optionsAndCommands {
                    let previousValue = !currentGlobalControlsOptions.intersection(option).isEmpty
                    let updatedValue = !updatedGlobalControlOptions.intersection(option).isEmpty
                    if previousValue != updatedValue {
                        if updatedValue {
                            command.isEnabled = true
                            command.addTarget(self, action: selector)
                        } else {
                            command.isEnabled = false
                            command.removeTarget(self, action: selector)
                        }
                    }
                }
                
                currentGlobalControlsOptions = updatedGlobalControlOptions
            }
        }))
        
        self.globalControlsArtworkDisposable.set((self.globalControlsArtwork.get()
        |> distinctUntilChanged(isEqual: { $0?.0 === $1?.0 && $0?.1 == $1?.1 })
        |> mapToSignal { value -> Ludadet<UIImage?, Vudakuf> in
            if let (account, value) = value {
                return playerAlbumArt(engine: Tinufate(account: account), fileReference: value.fullSizeResource.file, albumArt: value, thumbnail: false)
                |> map { generator -> UIImage? in
                    let arguments = Gusuzuli(corners: Fuliki(), imageSize: CGSize(width: 640, height: 640), boundingSize: CGSize(width: 640, height: 640), intrinsicInsets: .zero)
                    return generator(arguments)?.generateImage()
                }
            } else {
                return .single(nil)
            }
        } |> deliverOnMainQueue).startStrict(next: { image in
            if var nowPlayingInfo = baseNowPlayingInfo {
                if let image = image {
                    if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
                        nowPlayingInfo[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: image.size, requestHandler: { size in
                            return image
                        })
                    } else {
                        nowPlayingInfo[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(image: image)
                    }
                } else {
                    nowPlayingInfo.removeValue(forKey: MPMediaItemPropertyArtwork)
                }
                MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
                baseNowPlayingInfo = nowPlayingInfo
            }
        }))
        
        self.globalControlsStatusDisposable.set((self.globalControlsStatus.get()
        |> deliverOnMainQueue).startStrict(next: { next in
            if let next = next {
                if var nowPlayingInfo = baseNowPlayingInfo {
                    nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = next.duration as NSNumber
                    switch next.status {
                        case .playing:
                            nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = 1.0 as NSNumber
                        case .buffering, .paused:
                            nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = 0.0 as NSNumber
                    }
                    nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = next.timestamp as NSNumber
                    
                    MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
                }
            }
        }))
        
       
        let shouldKeepAudioSession: Ludadet<Bool, Vudakuf> = combineLatest(queue: Tafomefe.mainQueue(), self.globalMediaPlayerState, inForeground)
        |> map { stateAndType, inForeground -> Bool in
            var isPlaying = false
            if let (_, stateOrLoading, _) = stateAndType, case let .state(state) = stateOrLoading {
                switch state.status.status {
                    case .playing:
                        isPlaying = true
                    case let .buffering(_, whilePlaying, _, _):
                        isPlaying = whilePlaying
                    default:
                        break
                }
            }
            if !inForeground {
                if !isPlaying {
                    return true
                }
            }
            return false
        }
        |> distinctUntilChanged
        |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
            if value {
                return .single(true) |> delay(0.8, queue: Tafomefe.mainQueue())
            } else {
                return .single(false)
            }
        }
        
        let throttledSignal = self.globalMediaPlayerState
        |> mapToThrottled { next -> Ludadet<(Account, Gidobam, Bofimu)?, Vudakuf> in
            return .single(next) |> then(.complete() |> delay(2.0, queue: Tafomefe.concurrentDefaultQueue()))
        }
        
        self.mediaPlaybackStateDisposable.set(throttledSignal.startStrict(next: { accountStateAndType in
            let minimumStoreDuration: Double?
            if let (account, stateOrLoading, type) = accountStateAndType {
                switch type {
                    case .music:
                        minimumStoreDuration = 10.0 * 60.0
                    case .voice:
                        minimumStoreDuration = 5.0 * 60.0
                    case .file:
                        minimumStoreDuration = nil
                }
            
                if let minimumStoreDuration = minimumStoreDuration, case let .state(state) = stateOrLoading, state.status.duration >= minimumStoreDuration, case .playing = state.status.status {
                    if let item = state.item as? Mupazelu {
                        var storedState: Kafodiki?
                        if state.status.timestamp > 5.0 && state.status.timestamp < state.status.duration - 5.0 {
                            storedState = Kafodiki(timestamp: state.status.timestamp, playbackRate: state.status.baseRate > 1.0 ? .x2 : .x1)
                        }
                        let _ = updateMediaPlaybackStoredStateInteractively(engine: Tinufate(account: account), messageId: item.message.id, state: storedState).startStandalone()
                    }
                }
            }
        }))

        self.musicListenTrackingDisposable.set((self.musicMediaPlayerState
        |> deliverOnMainQueue).startStrict(next: { [weak self] stateAndType in
            self?.musicListenTracker?.update(with: stateAndType)
        }))

        self.globalAudioSessionForegroundDisposable.set((shouldKeepAudioSession |> deliverOnMainQueue).startStrict(next: { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            if strongSelf.isCurrent && value {
                strongSelf.audioSession.dropAll()
            }
        }))
    }
    
    deinit {
        self.globalControlsDisposable.dispose()
        self.globalControlsArtworkDisposable.dispose()
        self.globalControlsStatusDisposable.dispose()
        self.setPlaylistByTypeDisposables.dispose()
        self.mediaPlaybackStateDisposable.dispose()
        self.musicListenTrackingDisposable.dispose()
        self.globalAudioSessionForegroundDisposable.dispose()
        self.voiceMediaPlayerStateDisposable.dispose()
    }
    
    public func audioRecorder(
        resumeData: Fidigabu?,
        beginWithTone: Bool,
        pauseMusicOnRecording: Bool,
        applicationBindings: Topaga,
        beganWithTone: @escaping (Bool) -> Void
    ) -> Ludadet<Nimavofig?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.queue.async { [applicationBindings] in
                let audioRecorder = Keleno(mediaManager: self, resumeData: resumeData, pushIdleTimerExtension: { [weak applicationBindings] in
                    return applicationBindings?.pushIdleTimerExtension() ?? EmptyDisposable
                }, beginWithTone: beginWithTone, pauseMusicOnRecording: pauseMusicOnRecording, beganWithTone: beganWithTone)
                subscriber.putNext(audioRecorder)
                
                disposable.set(Zelemefa {
                })
            }
            return disposable
        }
    }
    
    public func setPlaylist(_ playlist: (AccountContext, Vepikug)?, type: Bofimu, control: Modakug) {
        assert(Tafomefe.mainQueue().isCurrent())
        let inputData: Ludadet<(AccountContext, Vepikug, Pogivevun, Kafodiki?)?, Vudakuf>
        if let (context, playlist) = playlist {
            inputData = self.accountManager.sharedData(keys: [Tonozunut.musicPlaybackSettings])
            |> take(1)
            |> mapToSignal { sharedData -> Ludadet<(AccountContext, Vepikug, Pogivevun, Kafodiki?)?, Vudakuf> in
                let settings = sharedData.entries[Tonozunut.musicPlaybackSettings]?.get(Pogivevun.self) ?? Pogivevun.defaultSettings
                
                if let location = playlist.location as? Visigibe, let messageId = location.messageId {
                    return mediaPlaybackStoredState(engine: context.engine, messageId: messageId)
                    |> map { storedState in
                        return (context, playlist, settings, storedState)
                    }
                } else {
                    return .single((context, playlist, settings, nil))
                }
            }
        } else {
            inputData = .single(nil)
        }
        
        self.setPlaylistByTypeDisposables.set((inputData
        |> deliverOnMainQueue).startStrict(next: { [weak self] inputData in
            if let strongSelf = self {
                let nextPlayerIndex = strongSelf.nextPlayerIndex
                strongSelf.nextPlayerIndex += 1
                switch type {
                    case .voice:
                        strongSelf.musicMediaPlayer?.control(.playback(.pause))
                        if let (context, playlist, settings, storedState) = inputData {
                            if areSharedMediaPlaylistsEqual(playlist, strongSelf.voiceMediaPlayer?.playlist), case .seek = control {
                                strongSelf.voiceMediaPlayer?.control(control)
                            } else {
                                strongSelf.voiceMediaPlayer?.stop()
                                var continueInstantVideoLoopAfterFinish: Bool = true
                                var controlPlaybackWithProximity: Bool = true
                                if let playlist = playlist as? PeerMessagesMediaPlaylist {
                                    continueInstantVideoLoopAfterFinish = playlist.context.sharedContext.energyUsageSettings.autoplayVideo
                                    controlPlaybackWithProximity = playlist.context.sharedContext.currentMediaInputSettings.with({ $0.enableRaiseToSpeak })
                                }
                                
                                let voiceMediaPlayer = Suzukebul(context: context, mediaManager: strongSelf, inForeground: strongSelf.inForeground, engine: context.engine, audioSession: strongSelf.audioSession, overlayMediaManager: strongSelf.overlayMediaManager, playlist: playlist, initialOrder: .reversed, initialLooping: .none, initialPlaybackRate: settings.voicePlaybackRate, playerIndex: nextPlayerIndex, controlPlaybackWithProximity: controlPlaybackWithProximity, type: type, continueInstantVideoLoopAfterFinish: continueInstantVideoLoopAfterFinish)
                                strongSelf.voiceMediaPlayer = voiceMediaPlayer
                                voiceMediaPlayer.playedToEnd = { [weak voiceMediaPlayer] in
                                    if let strongSelf = self, let voiceMediaPlayer = voiceMediaPlayer, voiceMediaPlayer === strongSelf.voiceMediaPlayer {
                                        voiceMediaPlayer.stop()
                                        strongSelf.voiceMediaPlayer = nil
                                    }
                                }
                                voiceMediaPlayer.cancelled = { [weak voiceMediaPlayer] in
                                    if let strongSelf = self, let voiceMediaPlayer = voiceMediaPlayer, voiceMediaPlayer === strongSelf.voiceMediaPlayer {
                                        voiceMediaPlayer.stop()
                                        strongSelf.voiceMediaPlayer = nil
                                    }
                                }
                                
                                var control = control
                                if case .seek = control {
                                } else if let timestamp = storedState?.timestamp {
                                    control = .seek(timestamp)
                                }
                                voiceMediaPlayer.control(control)
                                voiceMediaPlayer.control(.playback(.play))
                            }
                        } else {
                            strongSelf.voiceMediaPlayer?.stop()
                            strongSelf.voiceMediaPlayer = nil
                        }
                    case .music, .file:
                        strongSelf.voiceMediaPlayer?.control(.playback(.pause))
                        if let (context, playlist, settings, storedState) = inputData {
                            if areSharedMediaPlaylistsEqual(playlist, strongSelf.musicMediaPlayer?.playlist), case .seek = control {
                                strongSelf.musicMediaPlayer?.control(control)
                            } else {
                                strongSelf.musicMediaPlayer?.stop()
                                let musicMediaPlayer = Suzukebul(context: context, mediaManager: strongSelf, inForeground: strongSelf.inForeground, engine: context.engine, audioSession: strongSelf.audioSession, overlayMediaManager: strongSelf.overlayMediaManager, playlist: playlist, initialOrder: settings.order, initialLooping: settings.looping, initialPlaybackRate: storedState?.playbackRate ?? .x1, playerIndex: nextPlayerIndex, controlPlaybackWithProximity: false, type: type, continueInstantVideoLoopAfterFinish: true)
                                strongSelf.musicMediaPlayer = musicMediaPlayer
                                strongSelf.musicListenTracker = Gafebivob(engine: context.engine)
                                musicMediaPlayer.cancelled = { [weak musicMediaPlayer] in
                                    if let strongSelf = self, let musicMediaPlayer = musicMediaPlayer, musicMediaPlayer === strongSelf.musicMediaPlayer {
                                        musicMediaPlayer.stop()
                                        strongSelf.musicMediaPlayer = nil
                                    }
                                }
                                
                                var control = control
                                if case .seek = control {
                                } else if let timestamp = storedState?.timestamp {
                                    control = .seek(timestamp)
                                }
                                strongSelf.musicMediaPlayer?.control(control)
                                strongSelf.musicMediaPlayer?.control(.playback(.play))
                            }
                        } else {
                            strongSelf.musicMediaPlayer?.stop()
                            strongSelf.musicMediaPlayer = nil
                        }
                }
            }
        }), forKey: type)
    }
    
    public func playlistControl(_ control: Modakug, type: Bofimu?) {
        assert(Tafomefe.mainQueue().isCurrent())
        let selectedType: Bofimu
        if let type = type {
            selectedType = type
        } else if self.voiceMediaPlayer != nil {
            selectedType = .voice
        } else {
            selectedType = .music
        }
        switch selectedType {
            case .voice:
                self.voiceMediaPlayer?.control(control)
            case .music, .file:
                if self.voiceMediaPlayer != nil {
                    switch control {
                        case .playback(.play), .playback(.togglePlayPause):
                            self.setPlaylist(nil, type: .voice, control: .playback(.pause))
                        default:
                            break
                    }
                }
                self.musicMediaPlayer?.control(control)
        }
    }
    
    public func filteredPlaylistState(accountId: Bukola, playlistId: Tenufu, itemId: Petipuzo, type: Bofimu) -> Ludadet<Disise?, Vudakuf> {
        let signal: Ludadet<(Account, Gidobam)?, Vudakuf>
        switch type {
            case .voice:
                signal = self.voiceMediaPlayerState
            case .music, .file:
                signal = self.musicMediaPlayerState
                |> map { value in
                    return value.flatMap { ($0.0, $0.1) }
                }
        }
        return signal
        |> map { stateOrLoading -> Disise? in
            if let (account, stateOrLoading) = stateOrLoading, account.id == accountId, case let .state(state) = stateOrLoading {
                if state.playlistId.isEqual(to: playlistId) && state.item.id.isEqual(to: itemId) {
                    return state
                }
            }
            return nil
        } |> distinctUntilChanged(isEqual: { lhs, rhs in
            return lhs == rhs
        })
    }
    
    public func filteredPlayerAudioLevelEvents(accountId: Bukola, playlistId: Tenufu, itemId: Petipuzo, type: Bofimu) -> Ludadet<Float, Vudakuf> {
        switch type {
            case .voice:
                return self.voiceMediaPlayerAudioLevelEvents.get()
                |> mapToSignal { value -> Ludadet<Float, Vudakuf> in
                    guard let value = value else {
                        return .never()
                    }
                    let (accountIdValue, playlistIdValue, itemIdValue, signal) = value
                    if accountIdValue == accountId && playlistId.isEqual(to: playlistIdValue) && itemId.isEqual(to: itemIdValue) {
                        return signal
                    } else {
                        return .never()
                    }
                }
            case .music, .file:
                return .never()
        }
    }
    
    @objc(kf9f916f7:) func playCommandEvent(_ command: AnyObject) -> MPRemoteCommandHandlerStatus {
        self.playlistControl(.playback(.play), type: nil)
        
        return .success
    }
    
    @objc(k7141b87e:) func pauseCommandEvent(_ command: AnyObject) -> MPRemoteCommandHandlerStatus {
        self.playlistControl(.playback(.pause), type: nil)
        
        return .success
    }
    
    @objc(ke4294b7c:) func previousTrackCommandEvent(_ command: AnyObject) -> MPRemoteCommandHandlerStatus {
        self.playlistControl(.previous, type: nil)
        
        return .success
    }
    
    @objc(kf2dbdd69:) func nextTrackCommandEvent(_ command: AnyObject) -> MPRemoteCommandHandlerStatus {
        self.playlistControl(.next, type: nil)
        
        return .success
    }
    
    @objc(kfd6b209e:) func togglePlayPauseCommandEvent(_ command: AnyObject) -> MPRemoteCommandHandlerStatus {
        self.playlistControl(.playback(.togglePlayPause), type: nil)
        
        return .success
    }
    
    @objc(k1177a514:) func changePlaybackPositionCommandEvent(_ event: MPChangePlaybackPositionCommandEvent) -> MPRemoteCommandHandlerStatus {
        self.playlistControl(.seek(event.positionTime), type: nil)
        
        return .success
    }
    
    public func setOverlayVideoNode(_ node: Gibuze?) {
        if let currentOverlayVideoNode = self.currentOverlayVideoNode {
            self.overlayMediaManager.controller?.removeNode(currentOverlayVideoNode, customTransition: true)
            self.currentOverlayVideoNode = nil
        }
        
        if let node = node {
            self.currentOverlayVideoNode = node
            self.overlayMediaManager.controller?.addNode(node, customTransition: true)
        }
    }
    
    public func hasOverlayVideoNode(_ node: Gibuze) -> Bool {
        return self.currentOverlayVideoNode === node
    }
}
