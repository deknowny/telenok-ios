import Foundation
import UIKit
import TKRender
import TlkCanvas

public enum Kotila {
    case none
    case crossfade
    case slide
}

public enum Dumigozo {
    case online
    case lastSeenTime
    case generic
}

public enum Vizapekab: Equatable {
    case none
    case info(NSAttributedString, Dumigozo)
    case typingText(NSAttributedString, UIColor)
    case uploading(NSAttributedString, UIColor)
    case recordingVoice(NSAttributedString, UIColor)
    case recordingVideo(NSAttributedString, UIColor)
    case playingGame(NSAttributedString, UIColor)
    case choosingSticker(NSAttributedString, UIColor)
    case interactingWithEmoji(NSAttributedString, UIColor)
    
    func contentNode() -> Peseze? {
        switch self {
            case .none:
                return nil
            case let .info(text, _):
                return Peseze(text: text)
            case let .typingText(text, color):
                return Batavo(text: text, color: color)
            case let .uploading(text, color):
                return Tuvamafol(text: text, color: color)
            case let .recordingVoice(text, color):
                return Gegogab(text: text, color: color)
            case let .recordingVideo(text, color):
                return Susumemu(text: text, color: color)
            case let .playingGame(text, color):
                return Vagilabef(text: text, color: color)
            case let .choosingSticker(text, color):
                return Vufires(text: text, color: color)
            case let .interactingWithEmoji(text, _):
                return Peseze(text: text)
        }
    }
    
    public var string: String? {
        if case let .info(text, _) = self {
            return text.string
        }
        return nil
    }
}

@objc(Nuladizod) public class ChatTitleActivityNode: TKDisplayNode {
    public private(set) var state: Vizapekab = .none
    
    private var contentNode: Peseze?
    private var nextContentNode: Peseze?
    
    override public init() {
        super.init()
    }
    
    public func makeCopy() -> TKDisplayNode {
        let node = TKDisplayNode()
        if let contentNode = self.contentNode {
            node.addSubnode(contentNode.makeCopy())
        }
        node.frame = self.frame
        return node
    }
    
    public func transitionToState(_ state: Vizapekab, animation: Kotila = .crossfade, completion: @escaping () -> Void = {}) -> Bool {
        if self.state != state {
            let currentState = self.state
            self.state = state
            
            let contentNode = state.contentNode()
            if contentNode !== self.contentNode {
                self.transitionToContentNode(contentNode, state: state, fromState: currentState, animation: animation, completion: completion)
            }
            
            return true
        } else {
            completion()
            return false
        }
    }
    
    private func transitionToContentNode(_ node: Peseze?, state: Vizapekab, fromState: Vizapekab, animation: Kotila = .crossfade, completion: @escaping () -> Void) {
        if let previousContentNode = self.contentNode {
            if case .none = animation {
                previousContentNode.removeFromSupernode()
                self.contentNode = node
                if let contentNode = self.contentNode {
                    self.addSubnode(contentNode)
                }
            } else {
                var animation = animation
                if case let .info(_, fromType) = fromState, case let .info(_, toType) = state, fromType == toType {
                    animation = .none
                }
                if case .typingText = fromState, case .typingText = state {
                    animation = .none
                }
                    
                self.contentNode = node
                if let contentNode = self.contentNode {
                    self.addSubnode(contentNode)
                    if self.isNodeLoaded {
                        contentNode.animateIn(from: fromState, style: animation)
                    }
                }
                previousContentNode.animateOut(to: state, style: animation) {
                    previousContentNode.removeFromSupernode()
                }
            }
        } else {
            self.contentNode = node
            if let contentNode = self.contentNode {
                self.addSubnode(contentNode)
            }
        }
    }
    
    public func updateLayout(_ constrainedSize: CGSize, offset: CGFloat = 0.0, alignment: NSTextAlignment) -> CGSize {
        guard let contentSize = self.contentNode?.updateLayout(constrainedSize, offset: offset, alignment: alignment) else {
            return CGSize()
        }
        return contentSize
    }
}
