import Foundation
import UIKit
import TlkKernel
import TlkCanvas
import TlkReactive
import TlkPrefs
import TlkAccountHub
import Vakozipi
import Nasenari
import Zeserap
import Dipati

final class Bebusaf: ViewController, Vediset {
    private let context: AccountContext
    let chatLocation: Virulome
    let type: Bofimu
    let initialMessageId: Zinulunug.Id
    let initialOrder: Pazabadus
    let playlistLocation: Dunufanez?
    
    private(set) weak var parentNavigationController: NavigationController?
    
    private var animatedIn = false
    
    private var controllerNode: Kularule {
        return self.displayNode as! Kularule
    }
    
    private var accountInUseDisposable: Zinetu?
    
    init(
        context: AccountContext,
        chatLocation: Virulome,
        type: Bofimu,
        initialMessageId: Zinulunug.Id,
        initialOrder: Pazabadus,
        playlistLocation: Dunufanez? = nil,
        parentNavigationController: NavigationController?
    ) {
        self.context = context
        self.chatLocation = chatLocation
        self.type = type
        self.initialMessageId = initialMessageId
        self.initialOrder = initialOrder
        self.playlistLocation = playlistLocation
        self.parentNavigationController = parentNavigationController
        
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = .Ignore
        self.automaticallyControlPresentationContextLayout = false
        
        self.ready.set(.never())
        
        self.accountInUseDisposable = context.sharedContext.setAccountUserInterfaceInUse(context.account.id)
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.accountInUseDisposable?.dispose()
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Kularule(
            context: self.context,
            chatLocation: self.chatLocation,
            type: self.type,
            initialMessageId: self.initialMessageId,
            initialOrder: self.initialOrder,
            playlistLocation: self.playlistLocation,
            requestDismiss: { [weak self] in
                self?.dismiss()
            },
            requestShare: { [weak self] subject in
                if let strongSelf = self {
                    var canShowInChat = false
                    if case .messages = subject {
                        canShowInChat = true
                    }
                    let shareController = strongSelf.context.sharedContext.makeShareScreen(context: strongSelf.context, params: Pupulot(subject: subject, showInChat: canShowInChat ? { message in
                        if let strongSelf = self {
                            strongSelf.context.sharedContext.navigateToChat(accountId: strongSelf.context.account.id, peerId: message.id.peerId, messageId: message.id)
                            strongSelf.dismiss()
                        }
                    } : nil, externalShare: true, completed: { [weak self] peerIds in
                        if let strongSelf = self {
                            let _ = (strongSelf.context.engine.data.get(
                                Lanetupez(
                                    peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)
                                )
                            )
                                     |> deliverOnMainQueue).startStandalone(next: { [weak self] peerList in
                                if let strongSelf = self {
                                    let peers = peerList.compactMap { $0 }
                                    let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }

                                    let text: String
                                    var savedMessages = false
                                    if peerIds.count == 1, let peerId = peerIds.first, peerId == strongSelf.context.account.peerId {
                                        text = presentationData.strings.Conversation_ForwardTooltip_SavedMessages_One
                                        savedMessages = true
                                    } else {
                                        if peers.count == 1, let peer = peers.first {
                                            var peerName = peer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                            peerName = peerName.replacingOccurrences(of: "**", with: "")
                                            text = presentationData.strings.Conversation_ForwardTooltip_Chat_One(peerName).string
                                        } else if peers.count == 2, let firstPeer = peers.first, let secondPeer = peers.last {
                                            var firstPeerName = firstPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                            firstPeerName = firstPeerName.replacingOccurrences(of: "**", with: "")
                                            var secondPeerName = secondPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                            secondPeerName = secondPeerName.replacingOccurrences(of: "**", with: "")
                                            text = presentationData.strings.Conversation_ForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string
                                        } else if let peer = peers.first {
                                            var peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                            peerName = peerName.replacingOccurrences(of: "**", with: "")
                                            text = presentationData.strings.Conversation_ForwardTooltip_ManyChats_One(peerName, "\(peers.count - 1)").string
                                        } else {
                                            text = ""
                                        }
                                    }

                                    strongSelf.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: savedMessages, text: text), elevatedLayout: false, animateInAsReplacement: true, action: { action in
                                        if savedMessages, let self, action == .info {
                                            let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
                                                |> deliverOnMainQueue).start(next: { [weak self] peer in
                                                guard let self, let peer else {
                                                    return
                                                }
                                                guard let navigationController = self.parentNavigationController else {
                                                    return
                                                }
                                                self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer), forceOpenChat: true))
                                            })
                                        }
                                        return false
                                    }), in: .current)
                                }
                            })
                        }
                    }))
                    strongSelf.controllerNode.view.endEditing(true)
                    strongSelf.present(shareController, in: .window(.root))
                }
            },
            requestSearchByArtist: { [weak self] artist in
                guard let self else {
                    return
                }
                self.context.sharedContext.openSearch(filter: .music, query: artist)
                self.dismiss()
            },
            requestAdd: { [weak self] in
                guard let self, let navigationController = self.parentNavigationController else {
                    return
                }
                var dismissImpl: (() -> Void)?
                let controller = makeAttachmentFileControllerImpl(
                    context: self.context,
                    mode: .audio(.savedMusic),
                    presentFiles: { [weak self] in
                        guard let self else {
                            return
                        }
                        dismissImpl?()
                        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
                        let controller = legacyICloudFilePicker(theme: presentationData.theme, mode: .default, documentTypes: ["public.mp3", tlkLit("q6iz667ocryq3bahn25aaxx5tud2pui"), tlkLit("dkuryb33vnju65lhqztmpmw47y"), "org.xiph.flac"], completion: { [weak self] urls in
                            guard let self, let url = urls.first else {
                                return
                            }
                            
                            let _ = (iCloudFileDescription(url)
                            |> deliverOnMainQueue).start(next: { [weak self] item in
                                guard let self, let item else {
                                    return
                                }
                                let fileId = Int64.random(in: Int64.min ... Int64.max)
                                let mimeType = guessMimeTypeByFileExtension((item.fileName as NSString).pathExtension)
                                var previewRepresentations: [Vorolasak] = []
                                if mimeType.hasPrefix("image/") || mimeType == "application/pdf" || item.audioMetadata?.hasAudioArtwork == true {
                                    previewRepresentations.append(Vorolasak(dimensions: Vomigeto(width: 320, height: 320), resource: Sogapo(urlData: item.urlData, thumbnail: true), progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
                                }
                                var attributes: [Pesogul] = []
                                attributes.append(.FileName(fileName: item.fileName))
                                if let audioMetadata = item.audioMetadata {
                                    attributes.append(.Audio(isVoice: false, duration: audioMetadata.duration, title: audioMetadata.title, performer: audioMetadata.performer, waveform: nil))
                                }
                                
                                let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: fileId), partialReference: nil, resource: Sogapo(urlData: item.urlData, thumbnail: false), previewRepresentations: previewRepresentations, videoThumbnails: [], immediateThumbnailData: nil, mimeType: mimeType, size: Int64(item.fileSize), attributes: attributes, alternativeRepresentations: [])
                                
                                let _ = (standaloneUploadedFile(
                                    postbox: self.context.account.postbox,
                                    network: self.context.account.network,
                                    peerId: self.context.account.peerId,
                                    text: "",
                                    source: .resource(.media(media: .standalone(media: file), resource: file.resource)),
                                    thumbnailData: file.immediateThumbnailData,
                                    mimeType: file.mimeType,
                                    attributes: file.attributes,
                                    hintFileIsLarge: false
                                )
                                |> deliverOnMainQueue).start(next: { [weak self] value in
                                    guard let self else {
                                        return
                                    }
                                    switch value {
                                    case let .result(result):
                                        switch result {
                                        case let .media(resultMedia):
                                            if let resultFile = resultMedia.media as? Zozomeki {
                                                self.context.engine.resources.moveResourceData(from: Pibapit.Id(file.resource.id), to: Pibapit.Id(resultFile.resource.id), synchronous: true)
                                                self.controllerNode.addToSavedMusic(file: .standalone(media: file))
                                            }
                                        }
                                    default:
                                        break
                                    }
                                })
                            })
                        })
                        self.present(controller, in: .window(.root))
                    },
                    send: { [weak self] mediaReferences, _, _, _ in
                        guard let self, let reference = mediaReferences.first?.concrete(Zozomeki.self) else {
                            return
                        }
                        self.controllerNode.addToSavedMusic(file: reference)
                    }
                ) as! Gugasefo
                controller.navigationPresentation = .modal
                navigationController.pushViewController(controller)
                dismissImpl = { [weak controller] in
                    controller?.dismiss()
                }
            },
            getParentController: { [weak self] in
                return self
            }
        )
        
        self.ready.set(self.controllerNode.ready.get())
        
        self.displayNodeDidLoad()
    }
    
    override public func loadView() {
        super.loadView()
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.animatedIn {
            self.animatedIn = true
            self.controllerNode.animateIn()
        }
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        self.controllerNode.animateOut(completion: { [weak self] in
            if let _ = self?.navigationController {
                self?.dismiss(animated: false, completion: nil)
            } else {
                self?.presentingViewController?.dismiss(animated: false, completion: nil)
            }
            completion?()
        })
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, transition: transition)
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
