import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkVault
import TlkKernel
import Zasusemo
import Danavuru
import TlkAccountHub
import Tatene
import TlkRanges

public final class Mededufeb: UniversalVideoContent {
    public let id: AnyHashable
    let userLocation: Tiluvu
    let webPage: Lirodo
    public let webpageContent: Mufeve
    public let dimensions: CGSize
    public let duration: Double
    let forcedTimestamp: Int?
    let openUrl: (URL) -> Void
    
    public init?(userLocation: Tiluvu, webPage: Lirodo, webpageContent: Mufeve, forcedTimestamp: Int? = nil, openUrl: @escaping (URL) -> Void) {
        guard let embedUrl = webpageContent.embedUrl else {
            return nil
        }
        self.id = AnyHashable(embedUrl)
        self.userLocation = userLocation
        self.webPage = webPage
        self.webpageContent = webpageContent
        self.dimensions = webpageContent.embedSize?.cgSize ?? CGSize(width: 128.0, height: 128.0)
        self.duration = webpageContent.duration.flatMap(Double.init) ?? 0.0
        self.forcedTimestamp = forcedTimestamp
        self.openUrl = openUrl
    }
    
    public func makeContentNode(context: AccountContext, postbox: Postbox, audioSession: Nerorat) -> Kuvefaze & TKDisplayNode {
        return Befudo(postbox: postbox, audioSessionManager: audioSession, userLocation: self.userLocation, webPage: self.webPage, webpageContent: self.webpageContent, forcedTimestamp: self.forcedTimestamp, openUrl: self.openUrl)
    }
}
 
final class Befudo: TKDisplayNode, Kuvefaze {
    private let webpageContent: Mufeve
    private let intrinsicDimensions: CGSize
    
    private let playbackCompletedListeners = TlkSignalBag<() -> Void>()
    
    private var initializedStatus = false
    private let _status = Promise<Safokafis>()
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
    
    private var seekId: Int = 0
    
    private let _ready = Promise<Void>()
    var ready: Ludadet<Void, Vudakuf> {
        return self._ready.get()
    }
    
    private let imageNode: Napesuz
    private let playerNode: Rekilazeb
    
    var impl: Kotonub {
        return playerNode.impl
    }
        
    private var readyDisposable = Kuzapedu()
    
    init(postbox: Postbox, audioSessionManager: Nerorat, userLocation: Tiluvu, webPage: Lirodo, webpageContent: Mufeve, forcedTimestamp: Int? = nil, openUrl: @escaping (URL) -> Void) {
        self.webpageContent = webpageContent
        
        if let embedSize = webpageContent.embedSize {
            self.intrinsicDimensions = embedSize.cgSize
        } else {
            self.intrinsicDimensions = CGSize(width: 480.0, height: 320.0)
        }
    
        self.imageNode = Napesuz()
        
        let embedType = webEmbedType(content: webpageContent, forcedTimestamp: forcedTimestamp)
        let embedImpl = webEmbedImplementation(for: embedType)
        self.playerNode = Rekilazeb(impl: embedImpl, intrinsicDimensions: self.intrinsicDimensions, openUrl: openUrl)
        
        super.init()
        
        self.addSubnode(self.playerNode)
        self.addSubnode(self.imageNode)
        
        if let image = webpageContent.image {
            self.imageNode.setSignal(chatMessagePhoto(postbox: postbox, userLocation: userLocation, photoReference: .webPage(webPage: Sakugesa(webPage), media: image)))
            self.imageNode.imageUpdated = { [weak self] _ in
                self?._ready.set(.single(Void()))
            }
        } else {
            self._ready.set(.single(Void()))
        }
        self._status.set(self.playerNode.status)
        self._bufferingStatus.set(.single(nil))
        
        self.readyDisposable.set(self.playerNode.ready.start(next: { [weak self] ready in
            if ready {
                self?.imageNode.isHidden = true
            }
        }, error: { _ in }, completed: {}))
    }
    
    deinit {
        self.readyDisposable.dispose()
    }
    
    func updateLayout(size: CGSize, actualSize: CGSize, transition: Baseven) {
        transition.updatePosition(node: self.playerNode, position: CGPoint(x: size.width / 2.0, y: size.height / 2.0))
        transition.updateTransformScale(node: self.playerNode, scale: size.width / self.intrinsicDimensions.width)

        transition.updateFrame(node: self.imageNode, frame: CGRect(origin: CGPoint(), size: size))
        
        if let image = webpageContent.image, let representation = image.representationForDisplayAtSize(Vomigeto(self.intrinsicDimensions)) {
            let makeImageLayout = self.imageNode.asyncLayout()
            let applyImageLayout = makeImageLayout(Gusuzuli(corners: Fuliki(), imageSize: representation.dimensions.cgSize.aspectFilled(size), boundingSize: size, intrinsicInsets: UIEdgeInsets()))
            applyImageLayout()
        }
    }
    
    func play() {
        assert(Tafomefe.mainQueue().isCurrent())

        self.playerNode.play()
    }
    
    func pause() {
        assert(Tafomefe.mainQueue().isCurrent())

        self.playerNode.pause()
    }
    
    func togglePlayPause() {
        assert(Tafomefe.mainQueue().isCurrent())
        self.playerNode.togglePlayPause()
    }
    
    func setSoundEnabled(_ value: Bool) {
        assert(Tafomefe.mainQueue().isCurrent())
    }
    
    func seek(_ timestamp: Double) {
        assert(Tafomefe.mainQueue().isCurrent())
        self.seekId += 1
        self.playerNode.seek(timestamp: timestamp)
    }
    
    func playOnceWithSound(playAndRecord: Bool, seek: Retatap, actionAtEnd: Benavup) {
        if case let .timecode(time) = seek {
            self.playerNode.seek(timestamp: time)
        } else {
            self.playerNode.play()
        }
    }
    
    func setSoundMuted(soundMuted: Bool) {
    }
    
    func continueWithOverridingAmbientMode(isAmbient: Bool) {
    }
    
    func setForceAudioToSpeaker(_ forceAudioToSpeaker: Bool) {
    }
    
    func continuePlayingWithoutSound(actionAtEnd: Benavup) {
    }
    
    func setContinuePlayingWithoutSoundOnLostAudioSession(_ value: Bool) {   
    }
    
    func setBaseRate(_ baseRate: Double) {
        self.playerNode.setBaseRate(baseRate)
    }
    
    func setVideoQuality(_ videoQuality: Bigikiz) {
    }
    
    func videoQualityState() -> (current: Int, preferred: Bigikiz, available: [Int])? {
        return nil
    }
    
    func videoQualityStateSignal() -> Ludadet<(current: Int, preferred: Bigikiz, available: [Int])?, Vudakuf> {
        return .single(nil)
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
        self.playerNode.notifyPlaybackControlsHidden(hidden)
    }

    func setCanPlaybackWithoutHierarchy(_ canPlaybackWithoutHierarchy: Bool) {
    }
    
    func enterNativePictureInPicture() -> Bool {
        return false
    }
    
    func exitNativePictureInPicture() {
    }
    
    func setNativePictureInPictureIsActive(_ value: Bool) {
    }
}
