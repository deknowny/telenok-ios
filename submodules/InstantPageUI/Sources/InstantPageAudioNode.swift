import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TKRender
import TlkCanvas
import TlkLook
import Danavuru
import TlkAccountHub
import Remeze

private func generatePlayButton(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 48.0, height: 48.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(color.cgColor)
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(1.65)
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b34bdae70f13a)
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b1a0653bc3d39)
    })
}

private func generatePauseButton(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 48.0, height: 48.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(color.cgColor)
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(1.65)
        
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b34bdae70f13a)
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bdb998e31dd7d)
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b5c17dbad4f4a)
    })
}

private func titleString(media: Mevadami, theme: Rizekuzoz, strings: PresentationStrings) -> NSAttributedString {
    let string = NSMutableAttributedString()
    if case let .file(file) = media.media {
        loop: for attribute in file.attributes {
            if case let .Audio(isVoice, _, title, performer, _) = attribute, !isVoice {
                let titleText: String = title ?? strings.MediaPlayer_UnknownTrack
                let subtitleText: String = performer ?? strings.MediaPlayer_UnknownArtist
                
                let titleString = NSAttributedString(string: titleText, font: Font.semibold(17.0), textColor: theme.textCategories.paragraph.color)
                let subtitleString = NSAttributedString(string: " — \(subtitleText)", font: Font.regular(17.0), textColor: theme.textCategories.paragraph.color)
                
                string.append(titleString)
                string.append(subtitleString)
                
                break loop
            }
        }
    }
    return string
}

final class Puzalizo: TKDisplayNode, Bivifusa {
    private let context: AccountContext
    let media: Mevadami
    private let openMedia: (Mevadami) -> Void
    private var strings: PresentationStrings
    private var theme: Rizekuzoz
    
    private let playlistType: Bofimu
    
    private var playImage: UIImage
    private var pauseImage: UIImage
    
    private let buttonView: UIView
    private let statusNode: RadialStatusNode
    private let titleNode: TKTextNode
    private let scrubbingNode: Mumufan
    private var playbackStatusDisposable: Zinetu?
    private var playerStatusDisposable: Zinetu?
    
    private var isPlaying: Bool = false
    private var playbackState: Disise?
    
    init(context: AccountContext, strings: PresentationStrings, theme: Rizekuzoz, webPage: Lirodo, media: Mevadami, playlistId: Muvisukof, openMedia: @escaping (Mevadami) -> Void) {
        self.context = context
        self.strings = strings
        self.theme = theme
        self.media = media
        self.openMedia = openMedia
        
        self.playImage = generatePlayButton(color: theme.textCategories.paragraph.color)!
        self.pauseImage = generatePauseButton(color: theme.textCategories.paragraph.color)!
        
        self.buttonView = UIView()
        self.statusNode = RadialStatusNode(backgroundNodeColor: .clear)
        self.titleNode = TKTextNode()
        self.titleNode.maximumNumberOfLines = 1
        
        var backgroundAlpha: CGFloat = 0.1
        var brightness: CGFloat = 0.0
        theme.textCategories.paragraph.color.getHue(nil, saturation: nil, brightness: &brightness, alpha: nil)
        if brightness > 0.5 {
            backgroundAlpha = 0.4
        }
        self.scrubbingNode = Mumufan(content: .standard(lineHeight: 3.0, lineCap: .round, scrubberHandle: .line, backgroundColor: theme.textCategories.paragraph.color.withAlphaComponent(backgroundAlpha), foregroundColor: theme.textCategories.paragraph.color, bufferingColor: theme.textCategories.paragraph.color.withAlphaComponent(0.5), chapters: []))
        
        let playlistType: Bofimu
        if case let .file(file) = self.media.media {
            playlistType = file.isVoice ? .voice : .music
        } else {
            playlistType = .music
        }
        self.playlistType = playlistType
        
        super.init()
        
        self.titleNode.attributedText = titleString(media: media, theme: theme, strings: strings)
        
        self.addSubnode(self.statusNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.scrubbingNode)

        self.statusNode.transitionToState(Sesipido.customIcon(self.playImage), animated: false, completion: {})
        
        self.scrubbingNode.seek = { [weak self] timestamp in
            if let strongSelf = self {
                if let _ = strongSelf.playbackState {
                    strongSelf.context.sharedContext.mediaManager.playlistControl(.seek(timestamp), type: strongSelf.playlistType)
                }
            }
        }
        
        /*if let applicationContext = account.applicationContext as? TelegramApplicationContext, let (playlistId, itemId) = instantPageAudioPlaylistAndItemIds(webpage: webpage, media: self.media) {
            let playbackStatus: Ludadet<Satekofu?, Vudakuf> = applicationContext.mediaManager.filteredPlaylistPlayerStateAndStatus(playlistId: playlistId, itemId: itemId)
                |> mapToSignal { status -> Ludadet<Satekofu?, Vudakuf> in
                    if let status = status, let playbackStatus = status.status {
                        return playbackStatus
                            |> map { playbackStatus -> Satekofu? in
                                return playbackStatus.status
                            }
                            |> distinctUntilChanged(isEqual: { lhs, rhs in
                                return lhs == rhs
                            })
                    } else {
                        return .single(nil)
                    }
                }*/
            /*self.playbackStatusDisposable = (playbackStatus |> deliverOnMainQueue).start(next: { [weak self] status in
                if let strongSelf = self {
                    var isPlaying = false
                    if let status = status {
                        switch status {
                            case .paused:
                                break
                            case let .buffering(_, whilePlaying):
                                isPlaying = whilePlaying
                            case .playing:
                                isPlaying = true
                        }
                    }
                    if strongSelf.isPlaying != isPlaying {
                        strongSelf.isPlaying = isPlaying
                        if isPlaying {
                            strongSelf.statusNode.transitionToState(Sesipido.customIcon(strongSelf.pauseImage), animated: false, completion: {})
                        } else {
                            strongSelf.statusNode.transitionToState(Sesipido.customIcon(strongSelf.playImage), animated: false, completion: {})
                        }
                    }
                }
            })*/
        
        self.scrubbingNode.status = context.sharedContext.mediaManager.filteredPlaylistState(accountId: context.account.id, playlistId: playlistId, itemId: Subove(index: self.media.index), type: self.playlistType)
        |> map { playbackState -> Safokafis in
            return playbackState?.status ?? Safokafis(generationTimestamp: 0.0, duration: 0.0, dimensions: CGSize(), timestamp: 0.0, baseRate: 1.0, seekId: 0, status: .paused, soundEnabled: true)
        }
            
        self.playerStatusDisposable = (context.sharedContext.mediaManager.filteredPlaylistState(accountId: context.account.id, playlistId: playlistId, itemId: Subove(index: self.media.index), type: playlistType)
        |> deliverOnMainQueue).start(next: { [weak self] playbackState in
            guard let strongSelf = self else {
                return
            }
            strongSelf.playbackState = playbackState
            let isPlaying: Bool
            if let status = playbackState?.status {
                if case .playing = status.status {
                    isPlaying = true
                } else {
                    isPlaying = false
                }
            } else {
                isPlaying = false
            }
            if strongSelf.isPlaying != isPlaying {
                strongSelf.isPlaying = isPlaying
                if isPlaying {
                    strongSelf.statusNode.transitionToState(Sesipido.customIcon(strongSelf.pauseImage), animated: false, completion: {})
                } else {
                    strongSelf.statusNode.transitionToState(Sesipido.customIcon(strongSelf.playImage), animated: false, completion: {})
                }
            }
        })
    }
    
    deinit {
        self.playerStatusDisposable?.dispose()
    }

    override func didLoad() {
        super.didLoad()
        // The play/pause tap target is a plain view + UITapGestureRecognizer, NOT an ASControl
        // button. An ASControl's `.touchUpInside` is cancelled by the chat ListView's gesture
        // system (the control highlights on touch-down, but the action never fires), so an
        // embedded audio control in a rich-message bubble could never start playback. A gesture
        // recognizer coordinates with the list's gestures and fires reliably — matching the V2
        // image node, the details-title hit view, and the regular file/music message. The plain
        // view sits above `statusNode` and is positioned over the icon in `layout()`. (Works in
        // V1's full-page Instant View too; gesture recognizers fire inside its scroll view.)
        self.view.addSubview(self.buttonView)
        self.buttonView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.buttonPressed)))
    }

    func update(strings: PresentationStrings, theme: Rizekuzoz) {
        if self.strings !== strings || self.theme !== theme {
            let themeUpdated = self.theme !== theme
            self.strings = strings
            self.theme = theme
            
            if themeUpdated {
                self.playImage = generatePlayButton(color: theme.textCategories.paragraph.color)!
                self.pauseImage = generatePauseButton(color: theme.textCategories.paragraph.color)!
                
                self.titleNode.attributedText = titleString(media: self.media, theme: theme, strings: strings)
                
                var brightness: CGFloat = 0.0
                theme.textCategories.paragraph.color.getHue(nil, saturation: nil, brightness: &brightness, alpha: nil)
                
                self.setNeedsLayout()
            }
        }
    }
    
    func transitionNode(media: Mevadami) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }
    
    func updateHiddenMedia(media: Mevadami?) {
    }
    
    func updateIsVisible(_ isVisible: Bool) {
    }
    
    func updateLayout(size: CGSize, transition: Baseven) {
    }
    
    @objc func buttonPressed() {
        if let _ = self.playbackState {
            self.context.sharedContext.mediaManager.playlistControl(.playback(.togglePlayPause), type: self.playlistType)
        } else {
            self.openMedia(self.media)
        }
    }
    
    override func layout() {
        super.layout()
        
        let size = self.bounds.size
        
        let insets = UIEdgeInsets(top: 18.0, left: 17.0, bottom: 18.0, right: 17.0)
        let leftInset: CGFloat = 46.0 + 10.0
        let rightInset: CGFloat = 0.0
        
        let maxTitleWidth = max(1.0, size.width - insets.left - leftInset - rightInset - insets.right)
        let titleSize = self.titleNode.measure(CGSize(width: maxTitleWidth, height: size.height))
        self.titleNode.frame = CGRect(origin: CGPoint(x: insets.left + leftInset, y: 2.0), size: titleSize)
        
        self.buttonView.frame = CGRect(origin: CGPoint(x: insets.left, y: 0.0), size: CGSize(width: 48.0, height: 48.0))
        self.statusNode.frame = CGRect(origin: CGPoint(x: insets.left, y: 0.0), size: CGSize(width: 48.0, height: 48.0))
        
        var topOffset: CGFloat = 0.0
        if self.titleNode.attributedText == nil || self.titleNode.attributedText!.length == 0 {
            topOffset = -10.0
        }
        
        let leftScrubberInset: CGFloat = insets.left + 46.0 + 10.0
        let rightScrubberInset: CGFloat = insets.right
        self.scrubbingNode.frame = CGRect(origin: CGPoint(x: leftScrubberInset, y: 26.0 + topOffset), size: CGSize(width: size.width - leftScrubberInset - rightScrubberInset, height: 15.0))
    }
}

