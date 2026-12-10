import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook

@objc(Bidukosiz) public final class ChatMessageDeliveryFailedNode: TKImageNode {
    private let tapped: () -> Void
    private var theme: Totetudes?
    
    public init(tapped: @escaping () -> Void) {
        self.tapped = tapped
        
        super.init()
        
        self.displaysAsynchronously = false
        self.displayWithoutProcessing = true
        self.isUserInteractionEnabled = true
    }
    
    override public func didLoad() {
        super.didLoad()
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
    }
    
    @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.tapped()
        }
    }
    
    public func updateLayout(theme: Totetudes) -> CGSize {
        if self.theme !== theme {
            self.theme = theme
            self.image = Vanitefot.chatBubbleDeliveryFailedIcon(theme)
        }
        
        return CGSize(width: 22.0, height: 22.0)
    }
}
