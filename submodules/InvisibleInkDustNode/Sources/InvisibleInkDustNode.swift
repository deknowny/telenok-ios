import Foundation
import UIKit
import UIKit.UIGestureRecognizerSubclass
import TlkReactive
import TKRender
import TlkCanvas
import AppBundle

struct Fofiso : RandomNumberGenerator {
    init(seed: Int) { srand48(seed) }
    func next() -> UInt64 { return UInt64(drand48() * Double(UInt64.max)) }
}

func generateMaskImage(size originalSize: CGSize, position: CGPoint, inverse: Bool) -> UIImage? {
    var size = originalSize
    var position = position
    var scale: CGFloat = 1.0
    if max(size.width, size.height) > 640.0 {
        size = size.aspectFitted(CGSize(width: 640.0, height: 640.0))
        scale = size.width / originalSize.width
        position = CGPoint(x: position.x * scale, y: position.y * scale)
    }
    return generateImage(size, rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
                
        
        let startAlpha: CGFloat = inverse ? 0.0 : 1.0
        let endAlpha: CGFloat = inverse ? 1.0 : 0.0
        
        var locations: [CGFloat] = [0.0, 0.7, 0.95, 1.0]
        let colors: [CGColor] = [UIColor(rgb: 0xffffff, alpha: startAlpha).cgColor, UIColor(rgb: 0xffffff, alpha: startAlpha).cgColor, UIColor(rgb: 0xffffff, alpha: endAlpha).cgColor, UIColor(rgb: 0xffffff, alpha: endAlpha).cgColor]
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
        
        let center = position
        context.drawRadialGradient(gradient, startCenter: center, startRadius: 0.0, endCenter: center, endRadius: min(10.0, min(size.width, size.height) * 0.4) * scale, options: .drawsAfterEndLocation)
    })
}

public class Misodasa: UIView {
    private var currentParams: (size: CGSize, color: UIColor, textColor: UIColor, rects: [CGRect], wordRects: [CGRect])?
    private var animColor: CGColor?
    private let enableAnimations: Bool
    
    private weak var textNode: TKDisplayNode?
    private let textMaskNode: TKDisplayNode
    private let textSpotNode: TKImageNode
    
    private var emitterNode: TKDisplayNode
    private var emitter: CAEmitterCell?
    private var emitterLayer: CAEmitterLayer?
    private let emitterMaskNode: TKDisplayNode
    private let emitterSpotNode: TKImageNode
    private let emitterMaskFillNode: TKDisplayNode
    
    private var staticNode: TKImageNode?
    private var staticParams: (size: CGSize, color: UIColor, rects: [CGRect])?
        
    public var isRevealed = false
    private var isExploding = false
    
    public init(textNode: TKDisplayNode?, enableAnimations: Bool) {
        self.textNode = textNode
        self.enableAnimations = enableAnimations
        
        self.emitterNode = TKDisplayNode()
        self.emitterNode.isUserInteractionEnabled = false
        self.emitterNode.clipsToBounds = true
        
        self.textMaskNode = TKDisplayNode()
        self.textMaskNode.isUserInteractionEnabled = false
        self.textSpotNode = TKImageNode()
        self.textSpotNode.contentMode = .scaleToFill
        self.textSpotNode.isUserInteractionEnabled = false
        
        self.emitterMaskNode = TKDisplayNode()
        self.emitterSpotNode = TKImageNode()
        self.emitterSpotNode.contentMode = .scaleToFill
        self.emitterSpotNode.isUserInteractionEnabled = false
        
        self.emitterMaskFillNode = TKDisplayNode()
        self.emitterMaskFillNode.backgroundColor = .white
        self.emitterMaskFillNode.isUserInteractionEnabled = false
        
        super.init(frame: .zero)
        
        self.addSubnode(self.emitterNode)
        
        self.textMaskNode.addSubnode(self.textSpotNode)
        self.emitterMaskNode.addSubnode(self.emitterSpotNode)
        self.emitterMaskNode.addSubnode(self.emitterMaskFillNode)
        
        self.didLoad()
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    private func didLoad() {
        if self.enableAnimations {
            let emitter = CAEmitterCell()
            emitter.contents = UIImage(bundleImageName: "Components/kdsyzfuhls27qj3bwu")?.cgImage
            emitter.contentsScale = 1.8
            emitter.emissionRange = .pi * 2.0
            emitter.lifetime = 1.0
            emitter.scale = 0.5
            emitter.velocityRange = 20.0
            emitter.name = "dustCell"
            emitter.alphaRange = 1.0
            emitter.setValue("point", forKey: "particleType")
            emitter.setValue(3.0, forKey: "mass")
            emitter.setValue(2.0, forKey: "massRange")
            self.emitter = emitter
            
            let fingerAttractor = CAEmitterCell.createEmitterBehavior(type: "simpleAttractor")
            fingerAttractor.setValue("fingerAttractor", forKey: "name")
            
            let alphaBehavior = CAEmitterCell.createEmitterBehavior(type: "valueOverLife")
            alphaBehavior.setValue("color.alpha", forKey: "keyPath")
            alphaBehavior.setValue([0.0, 0.0, 1.0, 0.0, -1.0], forKey: "values")
            alphaBehavior.setValue(true, forKey: "additive")
            
            let behaviors = [fingerAttractor, alphaBehavior]
            
            let emitterLayer = CAEmitterLayer()
            emitterLayer.masksToBounds = true
            emitterLayer.allowsGroupOpacity = true
            emitterLayer.lifetime = 1
            emitterLayer.emitterCells = [emitter]
            emitterLayer.emitterPosition = CGPoint(x: 0, y: 0)
            emitterLayer.seed = arc4random()
            emitterLayer.emitterSize = CGSize(width: 1, height: 1)
            emitterLayer.emitterShape = CAEmitterLayerEmitterShape(rawValue: "rectangles")
            emitterLayer.setValue(behaviors, forKey: "emitterBehaviors")
            
            emitterLayer.setValue(4.0, forKeyPath: tlkLit("3lmrb3l45rgua74zh55bfonpybfmll774pijbshy44fp7pn3ar55m6uvt2o6cjs277xa"))
            emitterLayer.setValue(false, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            
            self.emitterLayer = emitterLayer
            
            self.emitterNode.layer.addSublayer(emitterLayer)
        } else {
            let staticNode = TKImageNode()
            self.staticNode = staticNode
            self.addSubnode(staticNode)
        }
        
        self.updateEmitter()
        
        self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tap(_:))))
    }
    
    public func update(revealed: Bool, animated: Bool = true) {
        guard self.isRevealed != revealed, let textNode = self.textNode else {
            return
        }
        
        self.isRevealed = revealed
        
        if revealed {
            let transition: Baseven = animated ? .animated(duration: 0.3, curve: .linear) : .immediate
            transition.updateAlpha(layer: self.layer, alpha: 0.0)
            transition.updateAlpha(node: textNode, alpha: 1.0)
        } else {
            let transition: Baseven = animated ? .animated(duration: 0.4, curve: .linear) : .immediate
            transition.updateAlpha(layer: self.layer, alpha: 1.0)
            transition.updateAlpha(node: textNode, alpha: 0.0)
            
            if self.isExploding {
                self.isExploding = false
                self.emitterLayer?.setValue(false, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            }
        }
    }
    
    @objc private func tap(_ gestureRecognizer: UITapGestureRecognizer) {
        guard let (_, _, textColor, _, _) = self.currentParams, let textNode = self.textNode, !self.isRevealed else {
            return
        }
        
        self.isRevealed = true
        
        if self.enableAnimations {
            self.isExploding = true
            
            let position = gestureRecognizer.location(in: self)
            self.emitterLayer?.setValue(true, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            self.emitterLayer?.setValue(position, forKeyPath: tlkLit("fkxllogdg2ba3f2cp3jq5c66mksz3vx3jrybbdxxguu3ez6kvqcju5xohyvaqsssoe"))
            
            let maskSize = self.emitterNode.frame.size
            Tafomefe.concurrentDefaultQueue().async {
                let textMaskImage = generateMaskImage(size: maskSize, position: position, inverse: false)
                let emitterMaskImage = generateMaskImage(size: maskSize, position: position, inverse: true)
                
                Tafomefe.mainQueue().async {
                    self.textSpotNode.image = textMaskImage
                    self.emitterSpotNode.image = emitterMaskImage
                }
            }
            
            Tafomefe.mainQueue().after(0.1 * UIView.animationDurationFactor()) { [weak self] in
                guard let self else {
                    return
                }

                textNode.alpha = 1.0
                
                textNode.view.mask = self.textMaskNode.view
                self.textSpotNode.frame = CGRect(x: 0.0, y: 0.0, width: self.emitterMaskNode.frame.width * 3.0, height: self.emitterMaskNode.frame.height * 3.0)
                
                let xFactor = (position.x / self.emitterNode.frame.width - 0.5) * 2.0
                let yFactor = (position.y / self.emitterNode.frame.height - 0.5) * 2.0
                let maxFactor = max(abs(xFactor), abs(yFactor))
                
                var scaleAddition = maxFactor * 4.0
                var durationAddition = -maxFactor * 0.2
                if self.emitterNode.frame.height > 0.0, self.emitterNode.frame.width / self.emitterNode.frame.height < 0.7 {
                    scaleAddition *= 5.0
                    durationAddition *= 2.0
                }
                
                self.textSpotNode.layer.anchorPoint = CGPoint(x: position.x / self.emitterMaskNode.frame.width, y: position.y / self.emitterMaskNode.frame.height)
                self.textSpotNode.position = position
                self.textSpotNode.layer.animateScale(from: 0.3333, to: 10.5 + scaleAddition, duration: 0.55 + durationAddition, removeOnCompletion: false, completion: { _ in
                    textNode.view.mask = nil
                })
                self.textSpotNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
                
                self.emitterNode.view.mask = self.emitterMaskNode.view
                self.emitterSpotNode.frame = CGRect(x: 0.0, y: 0.0, width: self.emitterMaskNode.frame.width * 3.0, height: self.emitterMaskNode.frame.height * 3.0)
                
                self.emitterSpotNode.layer.anchorPoint = CGPoint(x: position.x / self.emitterMaskNode.frame.width, y: position.y / self.emitterMaskNode.frame.height)
                self.emitterSpotNode.position = position
                self.emitterSpotNode.layer.animateScale(from: 0.3333, to: 10.5 + scaleAddition, duration: 0.55 + durationAddition, removeOnCompletion: false, completion: { [weak self] _ in
                    self?.alpha = 0.0
                    self?.emitterNode.view.mask = nil
                    
                    self?.emitter?.color = textColor.cgColor
                })
                self.emitterMaskFillNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
            }
            
            Tafomefe.mainQueue().after(0.8 * UIView.animationDurationFactor()) {
                self.isExploding = false
                self.emitterLayer?.setValue(false, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
                self.textSpotNode.layer.removeAllAnimations()
                
                self.emitterSpotNode.layer.removeAllAnimations()
                self.emitterMaskFillNode.layer.removeAllAnimations()
            }
        } else {
            textNode.alpha = 1.0
            textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
            
            self.staticNode?.alpha = 0.0
            self.staticNode?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25)
        }
    }
    
    private func updateEmitter() {
        guard let (size, color, _, lineRects, wordRects) = self.currentParams else {
            return
        }
        
        if self.enableAnimations {
            self.emitter?.color = self.animColor ?? color.cgColor
            self.emitterLayer?.setValue(wordRects, forKey: "emitterRects")
            self.emitterLayer?.frame = CGRect(origin: CGPoint(), size: size)
            
            let radius = max(size.width, size.height)
            self.emitterLayer?.setValue(max(size.width, size.height), forKeyPath: tlkLit("f6pdma6zqbuhuswktvwnz4qrthuzs4xd4fvedeg7z4adneep2rgk3mpguocbh7y"))
            self.emitterLayer?.setValue(radius * -0.5, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spqdpwteqg6zm"))
            
            var square: Float = 0.0
            for rect in wordRects {
                square += Float(rect.width * rect.height)
            }
            
            Tafomefe.mainQueue().async {
                self.emitter?.birthRate = min(100000, square * 0.35)
            }
        } else {
            if let staticParams = self.staticParams, staticParams.size == size && staticParams.color == color && staticParams.rects == lineRects && self.staticNode?.image != nil {
                return
            }
            self.staticParams = (size, color, lineRects)

            var combinedRect: CGRect?
            var combinedRects: [CGRect] = []
            for rect in lineRects {
                if let currentRect = combinedRect {
                    if abs(currentRect.minY - rect.minY) < 1.0 && abs(currentRect.maxY - rect.maxY) < 1.0 {
                        combinedRect = currentRect.union(rect)
                    } else {
                        combinedRects.append(currentRect.insetBy(dx: 0.0, dy: -1.0 + UIScreenPixel))
                        combinedRect = rect
                    }
                } else {
                    combinedRect = rect
                }
            }
            if let combinedRect {
                combinedRects.append(combinedRect.insetBy(dx: 0.0, dy: -1.0))
            }
            
            Tafomefe.concurrentDefaultQueue().async {
                var generator = Fofiso(seed: 1)
                let image = generateImage(size, rotatedContext: { size, context in
                    let bounds = CGRect(origin: .zero, size: size)
                    context.clear(bounds)
                    
                    context.setFillColor(color.cgColor)
                    for rect in combinedRects {
                        if rect.width > 10.0 {
                            let rate = Int(rect.width * rect.height * 0.25)
                            for _ in 0 ..< rate {
                                let location = CGPoint(x: .random(in: rect.minX ..< rect.maxX, using: &generator), y: .random(in: rect.minY ..< rect.maxY, using: &generator))
                                context.fillEllipse(in: CGRect(origin: location, size: CGSize(width: 1.0, height: 1.0)))
                            }
                        }
                    }
                })
                Tafomefe.mainQueue().async {
                    self.staticNode?.image = image
                }
            }
            self.staticNode?.frame = CGRect(origin: CGPoint(), size: size)
        }
    }
    
    public func update(size: CGSize, color: UIColor, textColor: UIColor, rects: [CGRect], wordRects: [CGRect]) {
        self.currentParams = (size, color, textColor, rects, wordRects)
                
        let bounds = CGRect(origin: CGPoint(), size: size)
        self.emitterNode.frame = bounds
        self.emitterMaskNode.frame = bounds
        self.emitterMaskFillNode.frame = bounds
        self.textMaskNode.frame = CGRect(origin: CGPoint(x: 3.0, y: 3.0), size: size)
        
        self.staticNode?.frame = bounds
        
        self.updateEmitter()
    }
    
    public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if let (_, _, _, rects, _) = self.currentParams, !self.isRevealed {
            for rect in rects {
                if rect.contains(point) {
                    return true
                }
            }
            return false
        } else {
            return false
        }
    }
}

@objc(Zaziva) public class InvisibleInkDustNode: TKDisplayNode {
    private var currentParams: (size: CGSize, color: UIColor, textColor: UIColor, rects: [CGRect], wordRects: [CGRect])?
    private var animColor: CGColor?
    private let enableAnimations: Bool
    
    public weak var textNode: TKDisplayNode?
    private let textMaskNode: TKDisplayNode
    private let textSpotNode: TKImageNode
    
    private var emitterNode: TKDisplayNode
    private var emitter: CAEmitterCell?
    private var emitterLayer: CAEmitterLayer?
    private let emitterMaskNode: TKDisplayNode
    private let emitterSpotNode: TKImageNode
    private let emitterMaskFillNode: TKDisplayNode
    
    private var staticNode: TKImageNode?
    private var staticParams: (size: CGSize, color: UIColor, rects: [CGRect])?
        
    public var isRevealed = false
    private var isExploding = false
    
    public init(textNode: TKDisplayNode?, enableAnimations: Bool) {
        self.textNode = textNode
        self.enableAnimations = enableAnimations
        
        self.emitterNode = TKDisplayNode()
        self.emitterNode.isUserInteractionEnabled = false
        self.emitterNode.clipsToBounds = true
        
        self.textMaskNode = TKDisplayNode()
        self.textMaskNode.isUserInteractionEnabled = false
        self.textSpotNode = TKImageNode()
        self.textSpotNode.contentMode = .scaleToFill
        self.textSpotNode.isUserInteractionEnabled = false
        
        self.emitterMaskNode = TKDisplayNode()
        self.emitterSpotNode = TKImageNode()
        self.emitterSpotNode.contentMode = .scaleToFill
        self.emitterSpotNode.isUserInteractionEnabled = false
        
        self.emitterMaskFillNode = TKDisplayNode()
        self.emitterMaskFillNode.backgroundColor = .white
        self.emitterMaskFillNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.addSubnode(self.emitterNode)
        
        self.textMaskNode.addSubnode(self.textSpotNode)
        self.emitterMaskNode.addSubnode(self.emitterSpotNode)
        self.emitterMaskNode.addSubnode(self.emitterMaskFillNode)
    }
    
    public override func didLoad() {
        super.didLoad()
        
        if self.enableAnimations {
            let emitter = CAEmitterCell()
            emitter.contents = UIImage(bundleImageName: "Components/kdsyzfuhls27qj3bwu")?.cgImage
            emitter.contentsScale = 1.8
            emitter.emissionRange = .pi * 2.0
            emitter.lifetime = 1.0
            emitter.scale = 0.5
            emitter.velocityRange = 20.0
            emitter.name = "dustCell"
            emitter.alphaRange = 1.0
            emitter.setValue("point", forKey: "particleType")
            emitter.setValue(3.0, forKey: "mass")
            emitter.setValue(2.0, forKey: "massRange")
            self.emitter = emitter
            
            let fingerAttractor = CAEmitterCell.createEmitterBehavior(type: "simpleAttractor")
            fingerAttractor.setValue("fingerAttractor", forKey: "name")
            
            let alphaBehavior = CAEmitterCell.createEmitterBehavior(type: "valueOverLife")
            alphaBehavior.setValue("color.alpha", forKey: "keyPath")
            alphaBehavior.setValue([0.0, 0.0, 1.0, 0.0, -1.0], forKey: "values")
            alphaBehavior.setValue(true, forKey: "additive")
            
            let behaviors = [fingerAttractor, alphaBehavior]
            
            let emitterLayer = CAEmitterLayer()
            emitterLayer.masksToBounds = true
            emitterLayer.allowsGroupOpacity = true
            emitterLayer.lifetime = 1
            emitterLayer.emitterCells = [emitter]
            emitterLayer.emitterPosition = CGPoint(x: 0, y: 0)
            emitterLayer.seed = arc4random()
            emitterLayer.emitterSize = CGSize(width: 1, height: 1)
            emitterLayer.emitterShape = CAEmitterLayerEmitterShape(rawValue: "rectangles")
            emitterLayer.setValue(behaviors, forKey: "emitterBehaviors")
            
            emitterLayer.setValue(4.0, forKeyPath: tlkLit("3lmrb3l45rgua74zh55bfonpybfmll774pijbshy44fp7pn3ar55m6uvt2o6cjs277xa"))
            emitterLayer.setValue(false, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            
            self.emitterLayer = emitterLayer
            
            self.emitterNode.layer.addSublayer(emitterLayer)
        } else {
            let staticNode = TKImageNode()
            self.staticNode = staticNode
            self.addSubnode(staticNode)
        }
        
        self.updateEmitter()
        
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tap(_:))))
    }
    
    public func update(revealed: Bool, animated: Bool = true) {
        guard self.isRevealed != revealed else {
            return
        }
        
        self.isRevealed = revealed
        
        if revealed {
            let transition: Baseven = animated ? .animated(duration: 0.3, curve: .linear) : .immediate
            transition.updateAlpha(node: self, alpha: 0.0)
            if let textNode = self.textNode {
                transition.updateAlpha(node: textNode, alpha: 1.0)
            }
        } else {
            let transition: Baseven = animated ? .animated(duration: 0.4, curve: .linear) : .immediate
            transition.updateAlpha(node: self, alpha: 1.0)
            if let textNode = self.textNode {
                transition.updateAlpha(node: textNode, alpha: 0.0)
            }
            
            if self.isExploding {
                self.isExploding = false
                self.emitterLayer?.setValue(false, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            }
        }
    }
    
    public func revealAtLocation(_ location: CGPoint) {
        guard let (_, _, textColor, _, _) = self.currentParams, !self.isRevealed else {
            return
        }
        
        self.isRevealed = true
        
        if self.enableAnimations {
            self.isExploding = true
            
            self.emitterLayer?.setValue(true, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            self.emitterLayer?.setValue(location, forKeyPath: tlkLit("fkxllogdg2ba3f2cp3jq5c66mksz3vx3jrybbdxxguu3ez6kvqcju5xohyvaqsssoe"))
            
            let maskSize = self.emitterNode.frame.size
            Tafomefe.concurrentDefaultQueue().async {
                let textMaskImage = generateMaskImage(size: maskSize, position: location, inverse: false)
                let emitterMaskImage = generateMaskImage(size: maskSize, position: location, inverse: true)
                
                Tafomefe.mainQueue().async {
                    self.textSpotNode.image = textMaskImage
                    self.emitterSpotNode.image = emitterMaskImage
                }
            }
            
            Tafomefe.mainQueue().after(0.1 * UIView.animationDurationFactor()) { [weak self] in
                guard let self else {
                    return
                }
                
                if let textNode = self.textNode {
                    textNode.alpha = 1.0
                    textNode.view.mask = self.textMaskNode.view
                }
                self.textSpotNode.frame = CGRect(x: 0.0, y: 0.0, width: self.emitterMaskNode.frame.width * 3.0, height: self.emitterMaskNode.frame.height * 3.0)
                
                let xFactor = (location.x / self.emitterNode.frame.width - 0.5) * 2.0
                let yFactor = (location.y / self.emitterNode.frame.height - 0.5) * 2.0
                let maxFactor = max(abs(xFactor), abs(yFactor))
                
                var scaleAddition = maxFactor * 4.0
                var durationAddition = -maxFactor * 0.2
                if self.emitterNode.frame.height > 0.0, self.emitterNode.frame.width / self.emitterNode.frame.height < 0.7 {
                    scaleAddition *= 5.0
                    durationAddition *= 2.0
                }
                
                self.textSpotNode.layer.anchorPoint = CGPoint(x: location.x / self.emitterMaskNode.frame.width, y: location.y / self.emitterMaskNode.frame.height)
                self.textSpotNode.position = location
                self.textSpotNode.layer.animateScale(from: 0.3333, to: 10.5 + scaleAddition, duration: 0.55 + durationAddition, removeOnCompletion: false, completion: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    if let textNode = self.textNode {
                        textNode.view.mask = nil
                    }
                })
                self.textSpotNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
                
                self.emitterNode.view.mask = self.emitterMaskNode.view
                self.emitterSpotNode.frame = CGRect(x: 0.0, y: 0.0, width: self.emitterMaskNode.frame.width * 3.0, height: self.emitterMaskNode.frame.height * 3.0)
                
                self.emitterSpotNode.layer.anchorPoint = CGPoint(x: location.x / self.emitterMaskNode.frame.width, y: location.y / self.emitterMaskNode.frame.height)
                self.emitterSpotNode.position = location
                self.emitterSpotNode.layer.animateScale(from: 0.3333, to: 10.5 + scaleAddition, duration: 0.55 + durationAddition, removeOnCompletion: false, completion: { [weak self] _ in
                    self?.alpha = 0.0
                    self?.emitterNode.view.mask = nil
                    
                    self?.emitter?.color = textColor.cgColor
                })
                self.emitterMaskFillNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
            }
            
            Tafomefe.mainQueue().after(0.8 * UIView.animationDurationFactor()) {
                self.isExploding = false
                self.emitterLayer?.setValue(false, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
                self.textSpotNode.layer.removeAllAnimations()
                
                self.emitterSpotNode.layer.removeAllAnimations()
                self.emitterMaskFillNode.layer.removeAllAnimations()
            }
        } else {
            if let textNode = self.textNode {
                textNode.alpha = 1.0
                textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
            }
            
            self.staticNode?.alpha = 0.0
            self.staticNode?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25)
        }
    }
    
    public func revealWithoutMaskAtLocation(_ location: CGPoint) {
        guard !self.isRevealed else {
            return
        }
        
        self.isRevealed = true
        
        if self.enableAnimations {
            self.isExploding = true
            
            self.emitterLayer?.setValue(true, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            self.emitterLayer?.setValue(location, forKeyPath: tlkLit("fkxllogdg2ba3f2cp3jq5c66mksz3vx3jrybbdxxguu3ez6kvqcju5xohyvaqsssoe"))
            
            Tafomefe.mainQueue().after(0.8 * UIView.animationDurationFactor()) {
                self.isExploding = false
                self.emitterLayer?.setValue(false, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spq3axhdqa6bo"))
            }
        } else {
            self.staticNode?.alpha = 0.0
            self.staticNode?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25)
        }
    }
    
    @objc private func tap(_ gestureRecognizer: UITapGestureRecognizer) {
        let location = gestureRecognizer.location(in: self.view)
        self.revealAtLocation(location)
    }
    
    private func updateEmitter() {
        guard let (size, color, _, lineRects, wordRects) = self.currentParams else {
            return
        }
        
        if self.enableAnimations {
            self.emitter?.color = self.animColor ?? color.cgColor
            self.emitterLayer?.setValue(wordRects, forKey: "emitterRects")
            self.emitterLayer?.frame = CGRect(origin: CGPoint(), size: size)
            
            let radius = max(size.width, size.height)
            self.emitterLayer?.setValue(max(size.width, size.height), forKeyPath: tlkLit("f6pdma6zqbuhuswktvwnz4qrthuzs4xd4fvedeg7z4adneep2rgk3mpguocbh7y"))
            self.emitterLayer?.setValue(radius * -0.5, forKeyPath: tlkLit("s2uho7lttz6qi2yzxaqrncqm2o4hh3zn7auackqov2ts4uprnm3spqdpwteqg6zm"))
            
            var square: Float = 0.0
            for rect in wordRects {
                square += Float(rect.width * rect.height)
            }
            
            Tafomefe.mainQueue().async {
                self.emitter?.birthRate = min(100000, square * 0.35)
            }
        } else {
            if let staticParams = self.staticParams, staticParams.size == size && staticParams.color == color && staticParams.rects == lineRects && self.staticNode?.image != nil {
                return
            }
            self.staticParams = (size, color, lineRects)

            var combinedRect: CGRect?
            var combinedRects: [CGRect] = []
            for rect in lineRects {
                if let currentRect = combinedRect {
                    if abs(currentRect.minY - rect.minY) < 1.0 && abs(currentRect.maxY - rect.maxY) < 1.0 {
                        combinedRect = currentRect.union(rect)
                    } else {
                        combinedRects.append(currentRect.insetBy(dx: 0.0, dy: -1.0 + UIScreenPixel))
                        combinedRect = rect
                    }
                } else {
                    combinedRect = rect
                }
            }
            if let combinedRect {
                combinedRects.append(combinedRect.insetBy(dx: 0.0, dy: -1.0))
            }
            
            Tafomefe.concurrentDefaultQueue().async {
                var generator = Fofiso(seed: 1)
                let image = generateImage(size, rotatedContext: { size, context in
                    let bounds = CGRect(origin: .zero, size: size)
                    context.clear(bounds)
                    
                    context.setFillColor(color.cgColor)
                    for rect in combinedRects {
                        if rect.width > 10.0 {
                            let rate = Int(rect.width * rect.height * 0.25)
                            for _ in 0 ..< rate {
                                let location = CGPoint(x: .random(in: rect.minX ..< rect.maxX, using: &generator), y: .random(in: rect.minY ..< rect.maxY, using: &generator))
                                context.fillEllipse(in: CGRect(origin: location, size: CGSize(width: 1.0, height: 1.0)))
                            }
                        }
                    }
                })
                Tafomefe.mainQueue().async {
                    self.staticNode?.image = image
                }
            }
            self.staticNode?.frame = CGRect(origin: CGPoint(), size: size)
        }
    }
    
    public func update(size: CGSize, color: UIColor, textColor: UIColor, rects: [CGRect], wordRects: [CGRect]) {
        self.currentParams = (size, color, textColor, rects, wordRects)
                
        let bounds = CGRect(origin: CGPoint(), size: size)
        self.emitterNode.frame = bounds
        self.emitterMaskNode.frame = bounds
        self.emitterMaskFillNode.frame = bounds
        self.textMaskNode.frame = CGRect(origin: CGPoint(x: 3.0, y: 3.0), size: size)
        
        self.staticNode?.frame = bounds
        
        if self.isNodeLoaded {
            self.updateEmitter()
        }
    }
    
    public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if let (_, _, _, rects, _) = self.currentParams, !self.isRevealed {
            for rect in rects {
                if rect.contains(point) {
                    return true
                }
            }
            return false
        } else {
            return false
        }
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
