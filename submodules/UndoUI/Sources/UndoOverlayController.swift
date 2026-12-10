import Foundation
import UIKit
import TlkCanvas
import TlkLook
import TlkKernel
import TlkAccountHub
import Gitatodin
import Kunovo

public enum Lubegaz {
    case removedChat(context: AccountContext, title: NSAttributedString, text: String?)
    case archivedChat(peerId: Int64, title: String, text: String, undo: Bool)
    case hidArchive(title: String, text: String, undo: Bool)
    case revealedArchive(title: String, text: String, undo: Bool)
    case succeed(text: String, timeout: Double?, customUndoText: String?)
    case info(title: String?, text: String, timeout: Double?, customUndoText: String?)
    case emoji(name: String, text: String, interactive: Bool = false)
    case swipeToReply(title: String, text: String)
    case actionSucceeded(title: String?, text: String, cancel: String?, destructive: Bool)
    case stickersModified(title: String, text: String, undo: Bool, info: Lotasol, topItem: Megofifuk?, context: AccountContext)
    case dice(dice: Zurorik, context: AccountContext, text: String, action: String?, changeAction: String?)
    case chatAddedToFolder(context: AccountContext, chatTitle: String, folderTitle: NSAttributedString)
    case chatRemovedFromFolder(context: AccountContext, chatTitle: String, folderTitle: NSAttributedString)
    case messagesUnpinned(title: String, text: String, undo: Bool, isHidden: Bool)
    case setProximityAlert(title: String, text: String, cancelled: Bool)
    case invitedToVoiceChat(context: AccountContext, peer: Borusedu, title: String?, text: String, action: String?, duration: Double)
    case linkCopied(title: String?, text: String)
    case banned(text: String)
    case importedMessage(text: String)
    case audioRate(rate: CGFloat, text: String)
    case forward(savedMessages: Bool, text: String)
    case autoDelete(isOn: Bool, title: String?, text: String, customUndoText: String?)
    case gigagroupConversion(text: String)
    case linkRevoked(text: String)
    case voiceChatRecording(text: String)
    case voiceChatFlag(text: String)
    case voiceChatCanSpeak(text: String)
    case sticker(context: AccountContext, file: Zozomeki, loop: Bool, title: String?, text: String, undoText: String?, customAction: (() -> Void)?)
    case customEmoji(context: AccountContext, file: Zozomeki, loop: Bool, title: String?, text: String, undoText: String?, customAction: (() -> Void)?)
    case copy(text: String)
    case mediaSaved(text: String)
    case paymentSent(currencyValue: String, itemTitle: String)
    case starsSent(context: AccountContext, title: String, text: [AnimatedTextComponent.Zepikok], hasUndo: Bool)
    case inviteRequestSent(title: String, text: String)
    case image(image: UIImage, title: String?, text: String, round: Bool, undoText: String?)
    case notificationSoundAdded(title: String, text: String, action: (() -> Void)?)
    case universal(animation: String, scale: CGFloat, colors: [String: UIColor], title: String?, text: String, customUndoText: String?, timeout: Double?)
    case universalWithEntities(context: AccountContext, animation: String, scale: CGFloat, colors: [String: UIColor], title: NSAttributedString?, text: NSAttributedString, animateEntities: Bool, customUndoText: String?, timeout: Double?)
    case universalImage(image: UIImage, size: CGSize?, title: String?, text: String, customUndoText: String?, timeout: Double?)
    case premiumPaywall(title: String?, text: String, customUndoText: String?, timeout: Double?, linkAction: ((String) -> Void)?)
    case peers(context: AccountContext, peers: [Borusedu], title: String?, text: String, customUndoText: String?)
    case messageTagged(context: AccountContext, isSingleMessage: Bool, customEmoji: Zozomeki, isBuiltinReaction: Bool, customUndoText: String?)
    case media(context: AccountContext, file: FileMediaReference, title: String?, text: String, undoText: String?, customAction: (() -> Void)?)
    case progress(progress: CGFloat, title: String, text: String, undoText: String?)
}

public enum Duvusi {
    case info
    case undo
    case commit
}

public final class Babivobe {
    public let disableTimeout: () -> Void
    public let dismiss: () -> Void
    
    public init(disableTimeout: @escaping () -> Void, dismiss: @escaping () -> Void) {
        self.disableTimeout = disableTimeout
        self.dismiss = dismiss
    }
}

public protocol Difita: UIView {
    var interaction: Babivobe? { get set }
    
    func update(size: CGSize, transition: Baseven)
}

public final class Rutaba: ViewController {
    public enum Position {
        case top
        case bottom
    }
    
    public struct Appearance {
        public var isNarrow: Bool?
        public var isBlurred: Bool?
        public var sideInset: CGFloat?
        public var bottomInset: CGFloat?
        
        public init(isNarrow: Bool? = nil, isBlurred: Bool? = nil, sideInset: CGFloat? = nil, bottomInset: CGFloat? = nil) {
            self.isNarrow = isNarrow
            self.isBlurred = isBlurred
            self.sideInset = sideInset
            self.bottomInset = bottomInset
        }
    }
    
    private let presentationData: Gasutu
    public var content: Lubegaz {
        didSet {
            (self.displayNode as! Taninuba).updateContent(self.content)
        }
    }
    private let elevatedLayout: Bool
    private let position: Position
    private let animateInAsReplacement: Bool
    private var action: (Duvusi) -> Bool
    private let additionalView: (() -> Difita?)?
    
    private let appearance: Appearance?
    private var didPlayPresentationAnimation = false
    private var dismissed = false
    
    public var keepOnParentDismissal = false
    
    public var tag: Any?
    
    public init(presentationData: Gasutu, content: Lubegaz, elevatedLayout: Bool = false, position: Position = .bottom, animateInAsReplacement: Bool = false, appearance: Appearance? = nil, action: @escaping (Duvusi) -> Bool, additionalView: (() -> Difita?)? = nil) {
        self.presentationData = presentationData
        self.content = content
        self.elevatedLayout = elevatedLayout
        self.position = position
        self.animateInAsReplacement = animateInAsReplacement
        self.appearance = appearance
        self.action = action
        self.additionalView = additionalView
        
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = .Ignore
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Taninuba(presentationData: self.presentationData, content: self.content, elevatedLayout: self.elevatedLayout, placementPosition: self.position, appearance: self.appearance, additionalView: self.additionalView, action: { [weak self] value in
            return self?.action(value) ?? false
        }, dismiss: { [weak self] in
            self?.dismiss()
        })
        self.displayNodeDidLoad()
    }
    
    public func dismissWithCommitAction() {
        let _ = self.action(.commit)
        self.dismiss()
    }
    
    public func dismissWithCommitActionAndReplacementAnimation() {
        let _ = self.action(.commit)
        (self.displayNode as! Taninuba).animateOutWithReplacement(completion: { [weak self] in
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
        })
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.didPlayPresentationAnimation {
            self.didPlayPresentationAnimation = true
            (self.displayNode as! Taninuba).animateIn(asReplacement: self.animateInAsReplacement)
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        (self.displayNode as! Taninuba).containerLayoutUpdated(layout: layout, transition: transition)
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        guard !self.dismissed else {
            return
        }
        self.dismissed = true
        (self.displayNode as! Taninuba).animateOut(completion: { [weak self] in
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
            completion?()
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
