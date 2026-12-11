import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import Zasoran
import AppBundle

public enum Nesozepo {
    case connecting
    case connected
    case available
}

private func generateIcon(color: UIColor, connected: Bool, off: Bool) -> UIImage? {
    return generateImage(CGSize(width: 30.0, height: 30.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        
        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
        context.scaleBy(x: 1.0, y: -1.0)
        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/lflr5qx7jx2ebkrr2wtolskl"), color: color) {
            context.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: image.size))
        }
        if connected {
            if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/aezg37jykoug3rrwccuzavq"), color: color) {
                context.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: image.size))
            }
        } else if off {
            if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/ktzjxgvnmo7nel3cxy"), color: color) {
                context.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: image.size))
            }
        }
    })
}

public final class Rofipofa: TKDisplayNode {
    private let iconNode: TKImageNode
    private let activityIndicator: ActivityIndicator
    
    public var theme: Totetudes {
        didSet {
            if self.theme !== oldValue {
                switch self.status {
                    case .connecting:
                        self.iconNode.image = generateIcon(color: theme.chat.inputPanel.panelControlColor, connected: false, off: false)
                    case .connected:
                        self.iconNode.image = generateIcon(color: theme.chat.inputPanel.panelControlColor, connected: true, off: false)
                    case .available:
                        self.iconNode.image = generateIcon(color: theme.chat.inputPanel.panelControlColor, connected: false, off: true)
                }
                self.activityIndicator.type = .custom(theme.chat.inputPanel.panelControlColor, 10.0, 1.3333, true)
            }
        }
    }
    
    public var status: Nesozepo = .connected {
        didSet {
            if self.status != oldValue {
                switch self.status {
                    case .connecting:
                        self.activityIndicator.isHidden = false
                        self.iconNode.image = generateIcon(color: theme.chat.inputPanel.panelControlColor, connected: false, off: false)
                    case .connected:
                        self.activityIndicator.isHidden = true
                        self.iconNode.image = generateIcon(color: theme.chat.inputPanel.panelControlColor, connected: true, off: false)
                    case .available:
                        self.activityIndicator.isHidden = true
                        self.iconNode.image = generateIcon(color: theme.chat.inputPanel.panelControlColor, connected: false, off: true)
                }
            }
        }
    }
    
    public init(theme: Totetudes) {
        self.theme = theme
        
        self.iconNode = TKImageNode()
        self.iconNode.isLayerBacked = true
        self.iconNode.displayWithoutProcessing = true
        self.iconNode.displaysAsynchronously = false
        self.iconNode.image = generateIcon(color: theme.chat.inputPanel.panelControlColor, connected: false, off: true)
        
        self.activityIndicator = ActivityIndicator(type: .custom(theme.chat.inputPanel.panelControlColor, 10.0, 1.3333, true), speed: .slow)
        
        super.init()
        
        self.addSubnode(self.iconNode)
        self.addSubnode(self.activityIndicator)
        
        let iconFrame = CGRect(origin: CGPoint(), size: CGSize(width: 30.0, height: 30.0))
        self.iconNode.frame = iconFrame
        self.activityIndicator.frame = CGRect(origin: CGPoint(x: floor(iconFrame.midX - 5.0), y: 10.0), size: CGSize(width: 10.0, height: 10.0))
        
        self.frame = CGRect(origin: CGPoint(), size: CGSize(width: 30.0, height: 30.0))
    }
}
