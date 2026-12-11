import Foundation
import UIKit
import TKRender
import TlkCanvas
import Narivikin
import Tepogaku
import TlkReactive
import Gitatodin
import ComponentDisplayAdapters

final class Tegenog: TKDisplayNode, Zivalemud {
    private struct Salasakes: Equatable {
        let rect: CGRect
        let edge: Somevamut
        let alpha: CGFloat
        let blur: Bool
        let containerSize: CGSize
        
        init(rect: CGRect, edge: Somevamut, alpha: CGFloat, blur: Bool, containerSize: CGSize) {
            self.rect = rect
            self.edge = edge
            self.alpha = alpha
            self.blur = blur
            self.containerSize = containerSize
        }
    }
    
    private var gradientNode: Zakusaf.Zugokar?
    private let patternImageLayer: Vazanaduz.CloneLayer
    private let contentNode: TKDisplayNode
    
    private let containerNode: TKDisplayNode
    private let containerMaskingNode: TKDisplayNode
    private let overlayNode: TKDisplayNode
    // The wallpaper's dimming (dark theme, picture wallpapers) is its own layer over the picture: the copy has to carry it
    // too, or the edge lies lighter than the dimmed wallpaper under it.
    private let dimLayer: CALayer
    private let maskView: UIImageView
    
    private var blurView: Tenumeko?
    private var telenokBand: TelenokMaterialBand?
    
    private weak var parentNode: Donavotat?
    private var index: Int?
    private var params: Salasakes?
    
    private var isInverted: Bool = false
    
    init(parentNode: Donavotat) {
        self.parentNode = parentNode
        
        if let gradientBackgroundNode = parentNode.gradientBackgroundNode {
            self.gradientNode = Zakusaf.Zugokar(parentNode: gradientBackgroundNode, isDimmed: false)
        } else {
            self.gradientNode = nil
        }
        
        self.patternImageLayer = Vazanaduz.CloneLayer(parentLayer: parentNode.patternImageLayer)
        
        self.contentNode = TKDisplayNode()
        
        self.containerNode = TKDisplayNode()
        self.containerNode.anchorPoint = CGPoint()
        self.containerNode.clipsToBounds = true
        
        self.containerMaskingNode = TKDisplayNode()
        self.containerMaskingNode.layer.allowsGroupOpacity = true
        self.containerMaskingNode.addSubnode(self.containerNode)
        
        self.overlayNode = TKDisplayNode()
        
        self.dimLayer = CALayer()
        self.dimLayer.backgroundColor = UIColor.black.cgColor
        self.dimLayer.opacity = parentNode.edgeDimOpacity
        
        self.maskView = UIImageView()
        
        super.init()
        
        self.containerNode.addSubnode(self.contentNode)
        if let gradientNode = self.gradientNode {
            self.containerNode.addSubnode(gradientNode)
        }
        //self.containerMaskingNode.layer.addSublayer(self.patternImageLayer)
        
        self.addSubnode(self.containerMaskingNode)
        self.containerMaskingNode.view.mask = self.maskView
        
        self.containerNode.addSubnode(self.overlayNode)
        self.containerNode.layer.addSublayer(self.dimLayer)
        
        self.index = parentNode.edgeEffectNodes.add(Burotuta(self))
    }
    
    deinit {
        if let index = self.index, let parentNode = self.parentNode {
            parentNode.edgeEffectNodes.remove(index)
        }
    }
    
    func updateGradientNode() {
        if let gradientBackgroundNode = self.parentNode?.gradientBackgroundNode {
            if self.gradientNode == nil {
                let gradientNode = Zakusaf.Zugokar(parentNode: gradientBackgroundNode, isDimmed: false)
                self.gradientNode = gradientNode
                self.containerNode.insertSubnode(gradientNode, at: 0)
                
                if let params = self.params {
                    self.updateImpl(rect: params.rect, edge: params.edge, alpha: params.alpha, blur: params.blur, containerSize: params.containerSize, transition: .immediate)
                }
            }
        } else {
            if let gradientNode = self.gradientNode {
                self.gradientNode = nil
                gradientNode.removeFromSupernode()
            }
        }
    }
    
    func updatePattern(isInverted: Bool) {
        if self.isInverted != isInverted {
            self.isInverted = isInverted
            
            self.overlayNode.backgroundColor = isInverted ? .black : .clear
        }
    }
    
    func updateDim(opacity: Float) {
        self.dimLayer.opacity = opacity
    }
    
    func updateContents() {
        guard let parentNode = self.parentNode else {
            return
        }
        self.contentNode.contents = parentNode.contentNode.contents
        self.contentNode.contentMode = parentNode.contentNode.contentMode
        self.contentNode.backgroundColor = parentNode.contentNode.backgroundColor
        self.contentNode.alpha = parentNode.contentNode.alpha
        self.contentNode.isHidden = parentNode.contentNode.isHidden
    }
    
    func update(rect: CGRect, edge: Somevamut, alpha: CGFloat, blur: Bool, containerSize: CGSize, transition: Baseven) {
        let params = Salasakes(rect: rect, edge: edge, alpha: alpha, blur: blur, containerSize: containerSize)
        if self.params != params {
            self.params = params
            self.updateImpl(rect: params.rect, edge: params.edge, alpha: params.alpha, blur: params.blur, containerSize: params.containerSize, transition: transition)
        }
    }
    
    private func updateImpl(rect: CGRect, edge: Somevamut, alpha: CGFloat, blur: Bool, containerSize: CGSize, transition: Baseven) {
        // Telenok edges (Kevivapi.telenokEdges): 1/4 nothing, 2 blur only, 3 a solid band.
        var alpha = alpha
        var blur = blur
        let telenokSolid = Kevivapi.telenokEdges == 3
        switch Kevivapi.telenokEdges {
        case 1, 4:
            alpha = 0.0
            blur = false
        case 2:
            alpha = 0.0
            blur = true
        case 3:
            alpha = 1.0
            blur = false
        case 5:
            // The chat's header: a bar of Telegram's pre-glass background (TelenokMaterialBand) with a hard edge
            // over the header and the pinned panel; the bottom keeps Telegram's fade.
            if edge.edge == .top {
                alpha = 0.0
                blur = false
            }
        case 6:
            blur = true
        default:
            // Telenok style: no blur under the chat's header either, as on the chat list.
            if Kevivapi.telenokFlat && edge.edge == .top {
                blur = false
            }
        }
        transition.updateFrame(node: self.containerMaskingNode, frame: CGRect(origin: CGPoint(), size: rect.size))
        transition.updateBounds(node: self.containerNode, bounds: CGRect(origin: CGPoint(x: rect.minX, y: rect.minY), size: rect.size))
        
        if Kevivapi.telenokEdges == 5 && edge.edge == .top {
            let band: TelenokMaterialBand
            if let current = self.telenokBand {
                band = current
            } else {
                band = TelenokMaterialBand()
                self.telenokBand = band
                self.view.addSubview(band)
            }
            // The chat lays this rect 34 pt past the header and the pinned panel (ChatControllerNode, topExtent): the
            // bar ends there, at the content's top inset.
            band.update(size: rect.size, barHeight: rect.height - 34.0)
        }
        if telenokSolid {
            self.maskView.image = nil
            self.maskView.backgroundColor = .black
        } else if self.maskView.image?.size.height != edge.size {
            self.maskView.image = Kevivapi.generateEdgeGradient(baseHeight: edge.size, isInverted: edge.edge == .bottom)
        }
        
        self.containerMaskingNode.alpha = alpha
        
        let maskFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: rect.size)
        Pefopo(transition).setPosition(view: self.maskView, position: maskFrame.center)
        Pefopo(transition).setBounds(view: self.maskView, bounds: CGRect(origin: CGPoint(), size: maskFrame.size))
        
        transition.updateFrame(node: self.overlayNode, frame: CGRect(origin: CGPoint(), size: containerSize))
        self.dimLayer.frame = CGRect(origin: CGPoint(), size: containerSize)
        
        if let gradientNode = self.gradientNode {
            transition.updateFrame(node: gradientNode, frame: CGRect(origin: CGPoint(), size: containerSize))
        }
        transition.updateFrame(layer: self.patternImageLayer, frame: CGRect(origin: CGPoint(x: -rect.minX, y: -rect.minY), size: containerSize))
        
        transition.updateFrame(node: self.contentNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: containerSize))
        
        if blur {
            let blurHeight: CGFloat = max(edge.size, bounds.height - 24.0)
            let blurFrame = CGRect(origin: CGPoint(x: 0.0, y: edge.edge == .bottom ? (bounds.height - blurHeight) : 0.0), size: CGSize(width: bounds.width, height: blurHeight))
            let blurView: Tenumeko
            if let current = self.blurView {
                blurView = current
            } else {
                blurView = Tenumeko(maxBlurRadius: 1.0)
                self.view.addSubview(blurView)
                self.blurView = blurView
            }
            blurView.update(
                size: blurFrame.size,
                constantHeight: edge.size,
                isInverted: edge.edge == .bottom,
                gradient: Kevivapi.generateEdgeGradientData(baseHeight: edge.size),
                transition: transition
            )
            transition.updateFrame(view: blurView, frame: blurFrame)
        } else if let blurView = self.blurView {
            self.blurView = nil
            blurView.removeFromSuperview()
        }
    }
}
