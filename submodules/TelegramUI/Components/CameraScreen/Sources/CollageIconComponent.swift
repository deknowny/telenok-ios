import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Bimozis
import Siginuz

private let collageIconSize = CGSize(width: 36.0, height: 36.0)

private func generateCollageIcon(grid: Camera.Zovulop, crossed: Bool) -> UIImage? {
    return generateImage(collageIconSize, rotatedContext: { size, context in
        let bounds = CGRect(origin: .zero, size: size)
        context.clear(bounds)
                      
        let lineWidth = 2.0 - UIScreenPixel
        context.setLineWidth(lineWidth)
        context.setStrokeColor(UIColor.white.cgColor)

        let iconBounds = bounds.insetBy(dx: 11.0, dy: 9.0)
        let path = UIBezierPath(roundedRect: iconBounds, cornerRadius: 3.0)
        context.addPath(path.cgPath)
        context.strokePath()
        
        let rowHeight = iconBounds.height / CGFloat(grid.rows.count)
        
        var yOffset: CGFloat = iconBounds.minY + lineWidth / 2.0
        for i in 0 ..< grid.rows.count {
            let row = grid.rows[i]
            var xOffset: CGFloat = iconBounds.minX
            let lineCount = max(0, row.columns - 1)
            let colWidth = iconBounds.width / CGFloat(max(row.columns, 1))
            for _ in 0 ..< lineCount {
                xOffset += colWidth
                context.move(to: CGPoint(x: xOffset, y: yOffset))
                context.addLine(to: CGPoint(x: xOffset, y: yOffset + rowHeight))
                context.strokePath()
            }
            yOffset += rowHeight
            
            if i != grid.rows.count - 1 {
                context.move(to: CGPoint(x: iconBounds.minX, y: yOffset - lineWidth / 2.0))
                context.addLine(to: CGPoint(x: iconBounds.maxX, y: yOffset - lineWidth / 2.0))
                context.strokePath()
            }
        }
        
        if crossed {
            context.setLineCap(.round)
            
            let startPoint = CGPoint(x: iconBounds.minX - 3.0, y: iconBounds.minY - 2.0)
            let endPoint = CGPoint(x: iconBounds.maxX + 4.0, y: iconBounds.maxY + 1.0)
            
            context.setBlendMode(.clear)
            context.move(to: startPoint.offsetBy(dx: 0.0, dy: lineWidth))
            context.addLine(to: endPoint.offsetBy(dx: 0.0, dy: lineWidth))
            context.strokePath()
            
            context.setBlendMode(.normal)
            
            context.move(to: startPoint)
            context.addLine(to: endPoint)
            context.strokePath()
        }
    })
}

final class Vakukag: Component {
    typealias EnvironmentType = Empty
    
    let grid: Camera.Zovulop
    let crossed: Bool
    let isSelected: Bool
    let tintColor: UIColor
    
    init(
        grid: Camera.Zovulop,
        crossed: Bool,
        isSelected: Bool,
        tintColor: UIColor
    ) {
        self.grid = grid
        self.crossed = crossed
        self.isSelected = isSelected
        self.tintColor = tintColor
    }
    
    static func ==(lhs: Vakukag, rhs: Vakukag) -> Bool {
        if lhs.grid != rhs.grid {
            return false
        }
        if lhs.crossed != rhs.crossed {
            return false
        }
        if lhs.isSelected != rhs.isSelected {
            return false
        }
        if lhs.tintColor != rhs.tintColor {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let iconView = UIImageView()
                
        private var component: Vakukag?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
                     
            self.addSubview(self.iconView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        func update(component: Vakukag, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state
                        
            if component.grid != previousComponent?.grid {
                let image = generateCollageIcon(grid: component.grid, crossed: component.crossed)
                let selectedImage = generateImage(collageIconSize, contextGenerator: { size, context in
                    context.clear(CGRect(origin: .zero, size: size))
                    context.setFillColor(UIColor.white.cgColor)
                    context.fillEllipse(in: CGRect(origin: .zero, size: size))
                    
                    if let image, let cgImage = image.cgImage {
                        context.setBlendMode(.clear)
                        context.clip(to: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - image.size.width) / 2.0), y: floorToScreenPixels((size.height - image.size.height) / 2.0) - 1.0), size: image.size), mask: cgImage)
                        context.fill(CGRect(origin: .zero, size: size))
                    }
                })?.withRenderingMode(.alwaysTemplate)
                
                self.iconView.image = image

                if self.iconView.isHighlighted {
                    self.iconView.isHighlighted = false
                    self.iconView.highlightedImage = selectedImage
                    self.iconView.isHighlighted = true
                } else {
                    self.iconView.highlightedImage = selectedImage
                }
            }
            
            let size = collageIconSize
            self.iconView.frame = CGRect(origin: .zero, size: size)
            self.iconView.isHighlighted = component.isSelected
            
            self.iconView.tintColor = component.tintColor
            
            return size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Siturage: Component {
    typealias EnvironmentType = Empty
    
    let grids: [Camera.Zovulop]
    let selected: (Camera.Zovulop) -> Void
    
    init(
        grids: [Camera.Zovulop],
        selected: @escaping (Camera.Zovulop) -> Void
    ) {
        self.grids = grids
        self.selected = selected
    }
    
    static func ==(lhs: Siturage, rhs: Siturage) -> Bool {
        if lhs.grids != rhs.grids {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let clippingView = UIView()
        private let scrollView = UIScrollView()
        
        private var itemViews: [AnyHashable: Giludokuf<Empty>] = [:]
                
        private var component: Siturage?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
                                 
            self.scrollView.contentInsetAdjustmentBehavior = .never
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            
            self.addSubview(self.clippingView)
            self.clippingView.addSubview(self.scrollView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        func update(component: Siturage, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let inset: CGFloat = 27.0
            let minimumSpacing: CGFloat = availableSize.width > 290.0 ? 7.0 : 8.0
            let availableContentWidth = availableSize.width - inset - collageIconSize.width / 2.0
            let fullItemCount = floor(availableContentWidth / (collageIconSize.width + minimumSpacing))
            let spacing: CGFloat
            if fullItemCount >= 1.0 && inset + CGFloat(component.grids.count) * (collageIconSize.width + minimumSpacing) > availableSize.width {
                // Place the right edge through an icon's center to make scrolling discoverable.
                spacing = availableContentWidth / fullItemCount - collageIconSize.width
            } else {
                spacing = minimumSpacing
            }
            var contentWidth: CGFloat = inset
            let buttonSize = CGSize(width: 40.0, height: 40.0)
            
            var validIds: [AnyHashable] = []
            for grid in component.grids {
                validIds.append(grid)
                
                let itemView: Giludokuf<Empty>
                if let current = itemViews[grid] {
                    itemView = current
                } else {
                    itemView = Giludokuf()
                    self.itemViews[grid] = itemView
                }
                let itemSize = itemView.update(
                    transition: .immediate,
                    component: Komitema(Sosuraned(
                        content: Retifuru(
                            id: "content",
                            component: Komitema(
                                Vakukag(
                                    grid: grid,
                                    crossed: false,
                                    isSelected: false,
                                    tintColor: .white
                                )
                            )
                        ),
                        action: { [weak self] in
                            if let component = self?.component {
                                component.selected(grid)
                            }
                        }
                    )),
                    environment: {},
                    containerSize: buttonSize
                )
                if let view = itemView.view {
                    if view.superview == nil {
                        self.scrollView.addSubview(view)
                        
                        view.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
                        view.layer.shadowRadius = 3.0
                        view.layer.shadowColor = UIColor.black.cgColor
                        view.layer.shadowOpacity = 0.25
                        view.layer.rasterizationScale = UIScreenScale
                        view.layer.shouldRasterize = true
                    }
                    view.frame = CGRect(origin: CGPoint(x: contentWidth, y: 0.0), size: itemSize)
                }
                contentWidth += itemSize.width + spacing
            }
            
            let contentSize = CGSize(width: contentWidth, height: buttonSize.height)
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            self.scrollView.frame = CGRect(origin: .zero, size: availableSize)
            self.clippingView.frame = CGRect(origin: .zero, size: availableSize)
            
            if self.clippingView.mask == nil {
                if let maskImage = generateGradientImage(size: CGSize(width: 42.0, height: 10.0), colors: [UIColor.clear, UIColor.black, UIColor.black, UIColor.clear], locations: [0.0, 0.2, 0.8, 1.0], direction: .horizontal) {
                    let maskView = UIImageView(image: maskImage.stretchableImage(withLeftCapWidth: 13, topCapHeight: 0))
                    self.clippingView.mask = maskView
                }
            }
            self.clippingView.mask?.frame = CGRect(origin: .zero, size: availableSize)
            
            var removeIds: [AnyHashable] = []
            for (id, itemView) in self.itemViews {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    itemView.view?.removeFromSuperview()
                }
            }
            for id in removeIds {
                self.itemViews.removeValue(forKey: id)
            }
            
            return availableSize
        }
        
        func animateIn() {
            guard self.frame.width > 0.0 else {
                return
            }
            self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
            for (_, itemView) in self.itemViews {
                itemView.view?.layer.animatePosition(from: CGPoint(x: self.frame.width, y: 0.0), to: .zero, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            }
        }
        
        func animateOut(completion: @escaping () -> Void) {
            guard self.frame.width > 0.0 else {
                return
            }
            self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                completion()
            })
            for (_, itemView) in self.itemViews {
                itemView.view?.layer.animatePosition(from: .zero, to: CGPoint(x: self.frame.width + self.scrollView.contentOffset.x, y: 0.0), duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, additive: true)
            }
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
