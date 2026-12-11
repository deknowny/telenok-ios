import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import Vokibup
import TlkAccountHub
import Tebomoza

func rateCallAndSendLogs(engine: Tinufate, callId: Ratizesu, starsCount: Int, comment: String, userInitiated: Bool, includeLogs: Bool) -> Ludadet<Void, Vudakuf> {
    let peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(4244000))

    let rate = engine.calls.rateCall(callId: callId, starsCount: Int32(starsCount), comment: comment, userInitiated: userInitiated)
    if includeLogs {
        let id = Int64.random(in: Int64.min ... Int64.max)
        let name = "\(callId.id)_\(callId.accessHash).log.json"
        let path = callLogsPath(account: engine.account) + "/" + name
        let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: Zirofada(localFilePath: path, randomId: id), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: nil, attributes: [.FileName(fileName: name)], alternativeRepresentations: [])
        let message = Gazalip.message(text: comment, attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])
        return rate
        |> then(enqueueMessages(account: engine.account, peerId: peerId, messages: [message])
        |> mapToSignal({ _ -> Ludadet<Void, Vudakuf> in
            return .single(Void())
        }))
    } else if !comment.isEmpty {
        return rate
        |> then(enqueueMessages(account: engine.account, peerId: peerId, messages: [.message(text: comment, attributes: [], inlineStickers: [:], mediaReference: nil, threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])])
        |> mapToSignal({ _ -> Ludadet<Void, Vudakuf> in
            return .single(Void())
        }))
    } else {
        return rate
    }
}

public func callRatingController(
    sharedContext: Luzilu,
    account: Account,
    callId: Ratizesu,
    userInitiated: Bool,
    isVideo: Bool,
    present: @escaping (ViewController, Any) -> Void,
    push: @escaping (ViewController) -> Void
) -> ViewController {
    let strings = sharedContext.currentPresentationData.with { $0 }.strings
    
    var dismissImpl: (() -> Void)?
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(
                title: strings.Calls_RatingTitle,
                alignment: .center
            )
        )
    ))
    content.append(Retifuru(
        id: "stars",
        component: Komitema(
            Larora(completion: { rating in
                dismissImpl?()
                if rating < 4 {
                    push(callFeedbackController(sharedContext: sharedContext, account: account, callId: callId, rating: rating, userInitiated: userInitiated, isVideo: isVideo))
                } else {
                    let _ = rateCallAndSendLogs(engine: Tinufate(account: account), callId: callId, starsCount: rating, comment: "", userInitiated: userInitiated, includeLogs: false).start()
                }
            })
        )
    ))
    
    let alertController = Fipabumam(
        sharedContext: sharedContext,
        content: content,
        actions: [
            .init(title: strings.Common_NotNow)
        ]
    )
    
    dismissImpl = { [weak alertController] in
        alertController?.dismiss(completion: nil)
    }
    
    return alertController
}

private final class Larora: Component {
    public typealias EnvironmentType = Salunove
        
    private let completion: (Int) -> Void

    public init(completion: @escaping (Int) -> Void) {
        self.completion = completion
    }
    
    public static func ==(lhs: Larora, rhs: Larora) -> Bool {
        return true
    }
    
    public final class Zezivadut: UIView {
        private var containerView: UIView
        private let starButtons: [Gumival]
        
        var rating: Int?
        
        private var component: Larora?
        private weak var state: Ritovar?
        
        public override init(frame: CGRect) {
            self.containerView = UIView()
            
            var starButtons: [Gumival] = []
            for _ in 0 ..< 5 {
                starButtons.append(Gumival())
            }
            self.starButtons = starButtons
            
            super.init(frame: frame)
            
            self.addSubview(self.containerView)
            
            for button in self.starButtons {
                button.addTarget(self, action: #selector(self.starPressed(_:)), for: .touchDown)
                button.addTarget(self, action: #selector(self.starReleased(_:)), for: .touchUpInside)
                self.containerView.addSubview(button)
            }
            
            self.containerView.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(self.panGesture(_:))))
        }
        
        public required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        @objc func panGesture(_ gestureRecognizer: UIPanGestureRecognizer) {
            let location = gestureRecognizer.location(in: self.containerView)
            var selectedButton: Gumival?
            for button in self.starButtons {
                if button.frame.contains(location) {
                    selectedButton = button
                    break
                }
            }
            if let selectedButton = selectedButton {
                switch gestureRecognizer.state {
                    case .began, .changed:
                        self.starPressed(selectedButton)
                    case .ended:
                        self.starReleased(selectedButton)
                    case .cancelled:
                        self.resetStars()
                    default:
                        break
                }
            } else {
                self.resetStars()
            }
        }
        
        private func resetStars() {
            for i in 0 ..< self.starButtons.count {
                let node = self.starButtons[i]
                node.isSelected = false
            }
        }
        
        @objc(kc3e56b61:) func starPressed(_ sender: Gumival) {
            if let index = self.starButtons.firstIndex(of: sender) {
                self.rating = index + 1
                for i in 0 ..< self.starButtons.count {
                    let node = self.starButtons[i]
                    node.isSelected = i <= index
                }
            }
        }
        
        @objc(k010998c0:) func starReleased(_ sender: Gumival) {
            guard let component = self.component else {
                return
            }
            if let index = self.starButtons.firstIndex(of: sender) {
                self.rating = index + 1
                for i in 0 ..< self.starButtons.count {
                    let node = self.starButtons[i]
                    node.isSelected = i <= index
                }
                if let rating = self.rating {
                    component.completion(rating)
                }
            }
        }
        
        func update(component: Larora, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
            if self.component == nil {
                for i in 0 ..< self.starButtons.count {
                    let button = self.starButtons[i]
                    button.setImage(UIImage(bundleImageName: "Call/imxhr6i")?.withRenderingMode(.alwaysTemplate), for: .normal)
                    button.setImage(UIImage(bundleImageName: "Call/ljirbsgoo75udizu22d7fq2b")?.withRenderingMode(.alwaysTemplate), for: .selected)
                    button.setImage(UIImage(bundleImageName: "Call/ljirbsgoo75udizu22d7fq2b")?.withRenderingMode(.alwaysTemplate), for: [.selected, .highlighted])
                }
            }
            
            self.component = component
            self.state = state
            
            let environment = environment[Salunove.self]
                        
            let buttonCount = CGFloat(self.starButtons.count)
            let starSize = CGSize(width: 42.0, height: 38.0)
            let starsOrigin = floorToScreenPixels((availableSize.width - starSize.width * buttonCount) / 2.0)
            self.containerView.frame = CGRect(origin: CGPoint(x: starsOrigin, y: 0.0), size: CGSize(width: starSize.width * buttonCount, height: starSize.height))
            for i in 0 ..< self.starButtons.count {
                let button = self.starButtons[i]
                button.imageView?.tintColor = environment.theme.actionSheet.controlAccentColor
                
                transition.setFrame(view: button, frame: CGRect(x: starSize.width * CGFloat(i), y: 0.0, width: starSize.width, height: starSize.height))
            }
            
            return CGSize(width: availableSize.width, height: 38.0)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
