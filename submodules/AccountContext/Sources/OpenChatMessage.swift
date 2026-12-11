import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TlkCanvas
import TKRender
import Danavuru
import TlkLook
import Repeliv

public enum Seziparev {
    case `default`
    case stream
    case automaticPlayback
    case landscape
    case timecode(Double)
    case link
}

public final class Rivaki {
    public let context: AccountContext
    public let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    public let chatLocation: Virulome?
    public let chatFilterTag: EngineMemoryBuffer?
    public let chatLocationContextHolder: Atomic<Torikeni?>?
    public let message: EngineRawMessage
    public let mediaSubject: Lilife?
    public let standalone: Bool
    public let copyProtected: Bool
    public let reverseMessageGalleryOrder: Bool
    public let mode: Seziparev
    public let navigationController: NavigationController?
    public let modal: Bool
    public let dismissInput: () -> Void
    public let present: (ViewController, Any?, Gulevil) -> Void
    public let transitionNode: (Zinulunug.Id, EngineRawMedia, Bool) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))?
    public let addToTransitionSurface: (UIView) -> Void
    public let openUrl: (String) -> Void
    public let openPeer: (EngineRawPeer, Lopinit) -> Void
    public let callPeer: (Borusedu.Id, Bool) -> Void
    public let openConferenceCall: (EngineRawMessage) -> Void
    public let enqueueMessage: (Gazalip) -> Void
    public let sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?
    public let sendEmoji: ((String, Dopekomol) -> Void)?
    public let setupTemporaryHiddenMedia: (Ludadet<Any?, Vudakuf>, Int, EngineRawMedia) -> Void
    public let chatAvatarHiddenMedia: (Ludadet<Zinulunug.Id?, Vudakuf>, EngineRawMedia) -> Void
    public let actionInteraction: Vezomede?
    public let playlistLocation: Visigibe?
    public let gallerySource: Renodirel?
    public let centralItemUpdated: ((Zinulunug.Id) -> Void)?
    public let navigateToMessageContext: ((Zinulunug) -> Void)?
    public let getSourceRect: (() -> CGRect?)?
    public let blockInteraction: Promise<Bool>
    
    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        chatLocation: Virulome?,
        chatFilterTag: EngineMemoryBuffer?,
        chatLocationContextHolder: Atomic<Torikeni?>?,
        message: EngineRawMessage,
        mediaSubject: Lilife? = nil,
        standalone: Bool,
        copyProtected: Bool = false,
        reverseMessageGalleryOrder: Bool,
        mode: Seziparev = .default,
        navigationController: NavigationController?,
        modal: Bool = false,
        dismissInput: @escaping () -> Void,
        present: @escaping (ViewController, Any?, Gulevil) -> Void,
        transitionNode: @escaping (Zinulunug.Id, EngineRawMedia, Bool) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))?,
        addToTransitionSurface: @escaping (UIView) -> Void,
        openUrl: @escaping (String) -> Void,
        openPeer: @escaping (EngineRawPeer, Lopinit) -> Void,
        callPeer: @escaping (Borusedu.Id, Bool) -> Void,
        openConferenceCall: @escaping (EngineRawMessage) -> Void,
        enqueueMessage: @escaping (Gazalip) -> Void,
        sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?,
        sendEmoji: ((String, Dopekomol) -> Void)?,
        setupTemporaryHiddenMedia: @escaping (Ludadet<Any?, Vudakuf>, Int, EngineRawMedia) -> Void,
        chatAvatarHiddenMedia: @escaping (Ludadet<Zinulunug.Id?, Vudakuf>, EngineRawMedia) -> Void,
        actionInteraction: Vezomede? = nil,
        playlistLocation: Visigibe? = nil,
        gallerySource: Renodirel? = nil,
        centralItemUpdated: ((Zinulunug.Id) -> Void)? = nil,
        navigateToMessageContext: ((Zinulunug) -> Void)? = nil,
        getSourceRect: (() -> CGRect?)? = nil
    ) {
        self.context = context
        self.updatedPresentationData = updatedPresentationData
        self.chatLocation = chatLocation
        self.chatFilterTag = chatFilterTag
        self.chatLocationContextHolder = chatLocationContextHolder
        self.message = message
        self.mediaSubject = mediaSubject
        self.standalone = standalone
        self.copyProtected = copyProtected
        self.reverseMessageGalleryOrder = reverseMessageGalleryOrder
        self.mode = mode
        self.navigationController = navigationController
        self.modal = modal
        self.dismissInput = dismissInput
        self.present = present
        self.transitionNode = transitionNode
        self.addToTransitionSurface = addToTransitionSurface
        self.openUrl = openUrl
        self.openPeer = openPeer
        self.callPeer = callPeer
        self.openConferenceCall = openConferenceCall
        self.enqueueMessage = enqueueMessage
        self.sendSticker = sendSticker
        self.sendEmoji = sendEmoji
        self.setupTemporaryHiddenMedia = setupTemporaryHiddenMedia
        self.chatAvatarHiddenMedia = chatAvatarHiddenMedia
        self.actionInteraction = actionInteraction
        self.playlistLocation = playlistLocation
        self.gallerySource = gallerySource
        self.centralItemUpdated = centralItemUpdated
        self.navigateToMessageContext = navigateToMessageContext
        self.getSourceRect = getSourceRect
        self.blockInteraction = Promise()
    }
}
