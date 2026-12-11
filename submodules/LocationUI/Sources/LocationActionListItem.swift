import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import Panasutu
import AppBundle
import Pekerena
import Zezepati

public enum Golazuzun: Equatable {
    case location
    case liveLocation
    case stopLiveLocation
    case extendLiveLocation
    case venue(Lidafutev)
    
    public static func ==(lhs: Golazuzun, rhs: Golazuzun) -> Bool {
        switch lhs {
            case .location:
                if case .location = rhs {
                    return true
                } else {
                    return false
                }
            case .liveLocation:
                if case .liveLocation = rhs {
                    return true
                } else {
                    return false
                }
            case .stopLiveLocation:
                if case .stopLiveLocation = rhs {
                    return true
                } else {
                    return false
                }
            case .extendLiveLocation:
                if case .extendLiveLocation = rhs {
                    return true
                } else {
                    return false
                }
            case let .venue(lhsVenue):
                if case let .venue(rhsVenue) = rhs, lhsVenue.venue?.id == rhsVenue.venue?.id {
                    return true
                } else {
                    return false
                }
        }
    }
}

private func generateLocationIcon(theme: Totetudes) -> UIImage {
    return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(theme.chat.inputPanel.actionControlFillColor.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        
        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
        context.scaleBy(x: 1.0, y: -1.0)
        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: "Location/hg4rad26u4pe6ydnyru7xno274"), color: theme.chat.inputPanel.actionControlForegroundColor) {
            context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0)), size: image.size))
        }
    })!
}

private enum Fubumipu {
    case start
    case stop
    case extend
}
private func generateLiveLocationIcon(theme: Totetudes, type: Fubumipu) -> UIImage {
    return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
        let imageName: String
        let color: UIColor
        switch type {
        case .start:
            imageName = "Location/btplc3p3xpialy4vyxd4szt4q33giokx"
            color = UIColor(rgb: 0x6cc138)
        case .stop:
            imageName = "Location/hg4rad26u4pe6ydnyru7xno274"
            color = UIColor(rgb: 0xff6464)
        case .extend:
            imageName = "Location/hg4rad26u4pe6ydnyru7xno274"
            color = UIColor(rgb: 0x6cc138)
        }
        
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        
        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
        context.scaleBy(x: 1.0, y: -1.0)
        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: imageName), color: theme.chat.inputPanel.actionControlForegroundColor) {
            context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0)), size: image.size))
            
            if case .extend = type {
                context.setStrokeColor(theme.chat.inputPanel.actionControlForegroundColor.cgColor)
                context.setLineWidth(2.0 - UIScreenPixel)
                context.setLineCap(.round)
                
                let length: CGFloat = 6.0 + UIScreenPixel
                context.move(to: CGPoint(x: 8.0 + 0.0, y: image.size.height / 2.0))
                context.addLine(to: CGPoint(x: 8.0 + length, y: image.size.height / 2.0))
                context.strokePath()
                
                context.move(to: CGPoint(x: 8.0 + length / 2.0, y: image.size.height / 2.0 - length / 2.0))
                context.addLine(to: CGPoint(x: 8.0 + length / 2.0, y: image.size.height / 2.0 + length / 2.0))
                context.strokePath()
            } else if case .stop = type {
                context.setStrokeColor(color.cgColor)
                context.setLineWidth(5.0)

                context.move(to: CGPoint(x: 10.0, y: size.height - 10.0))
                context.addLine(to: CGPoint(x: size.width - 10.0, y: 10.0))
                context.strokePath()
                
                context.setStrokeColor(theme.chat.inputPanel.actionControlForegroundColor.cgColor)
                context.setLineWidth(2.0 - UIScreenPixel)
                context.setLineCap(.round)
                
                context.move(to: CGPoint(x: 12.0, y: size.height - 12.0))
                context.addLine(to: CGPoint(x: size.width - 12.0, y: 12.0))
                context.strokePath()
            }
        }
    })!
}

final class Pavarapo: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala(Midagolas(headerId: nil, headerFamily: .locationAction))
    }

    let presentationData: Vuretefa
    let engine: Tinufate
    let title: String
    let subtitle: String
    let icon: Golazuzun
    let isOpaque: Bool
    let beginTimeAndTimeout: (Double, Double)?
    let action: () -> Void
    let highlighted: (Bool) -> Void
    
    public init(presentationData: Vuretefa, engine: Tinufate, title: String, subtitle: String, icon: Golazuzun, isOpaque: Bool = true, beginTimeAndTimeout: (Double, Double)?, action: @escaping () -> Void, highlighted: @escaping (Bool) -> Void = { _ in }) {
        self.presentationData = presentationData
        self.engine = engine
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.isOpaque = isOpaque
        self.beginTimeAndTimeout = beginTimeAndTimeout
        self.action = action
        self.highlighted = highlighted
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Pefuki()
            let makeLayout = node.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(self, params, [Vozidisom.locationAction, .locationLive].contains(neighbors.next?.base(Gebizof.self)?.headerFamily))
            node.contentSize = nodeLayout.contentSize
            node.insets = nodeLayout.insets
            
            completion(node, nodeApply)
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Pefuki {
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params, [Vozidisom.locationAction, .locationLive].contains(neighbors.next?.base(Gebizof.self)?.headerFamily))
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { info in
                            apply().1(info)
                        })
                    }
                }
            }
        }
    }
    
    public var selectable: Bool {
        return true
    }
    
    public func selected(listView: ListView) {
        listView.clearHighlightAnimated(false)
        self.action()
    }
}

final class Pefuki: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let separatorNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private var titleNode: Vefamed?
    private var subtitleNode: Vefamed?
    private let iconNode: TKImageNode
    private let venueIconNode: Napesuz
    private var timerNode: Lakuki?
    private var wavesNode: Tebuloz?
    
    private var item: Pavarapo?
    private var layoutParams: Zivokos?
    
    required init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.isLayerBacked = true
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.clipsToBounds = true
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.iconNode = TKImageNode()
        self.iconNode.displaysAsynchronously = false
        self.iconNode.displayWithoutProcessing = true
        
        self.venueIconNode = Napesuz()
        
        super.init(layerBacked: false, rotated: false, seeThrough: false)
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.separatorNode)
        self.addSubnode(self.iconNode)
        self.addSubnode(self.venueIconNode)
    }
    
    func liveLocationContextSourceView(extend: Bool) -> UIView? {
        guard let icon = self.item?.icon else {
            return nil
        }
        
        switch icon {
        case .liveLocation:
            return extend ? nil : self.view
        case .extendLiveLocation:
            return extend ? self.view : nil
        default:
            return nil
        }
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        if let item = self.item {
            let makeLayout = self.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(item, params, neighbors.next?.base(Gebizof.self)?.headerFamily == .locationAction)
            self.contentSize = nodeLayout.contentSize
            self.insets = nodeLayout.insets
            let _ = nodeApply()
        }
    }
    
    override func setHighlighted(_ highlighted: Bool, at point: CGPoint, animated: Bool) {
        super.setHighlighted(highlighted, at: point, animated: animated)
        
        self.item?.highlighted(highlighted)
        
        if highlighted {
            self.highlightedBackgroundNode.alpha = 1.0
            if self.highlightedBackgroundNode.supernode == nil {
                self.insertSubnode(self.highlightedBackgroundNode, aboveSubnode: self.separatorNode)
            }
        } else {
            if self.highlightedBackgroundNode.supernode != nil {
                if animated {
                    self.highlightedBackgroundNode.layer.animateAlpha(from: self.highlightedBackgroundNode.alpha, to: 0.0, duration: 0.4, completion: { [weak self] completed in
                        if let strongSelf = self {
                            if completed {
                                strongSelf.highlightedBackgroundNode.removeFromSupernode()
                            }
                        }
                    })
                    self.highlightedBackgroundNode.alpha = 0.0
                } else {
                    self.highlightedBackgroundNode.removeFromSupernode()
                }
            }
        }
    }
    
    func asyncLayout() -> (_ item: Pavarapo, _ params: Zivokos, _ hasSeparator: Bool) -> (Puzaduba, () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) {
        let currentItem = self.item
        
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        let iconLayout = self.venueIconNode.asyncLayout()
        
        return { [weak self] item, params, hasSeparator in
            let leftInset: CGFloat = (item.isOpaque ? 65.0 : 72.0 ) + params.leftInset
            let rightInset: CGFloat = params.rightInset
            let verticalInset: CGFloat = 8.0
            let iconSize: CGFloat = 40.0
            
            let titleFont = Font.semibold(item.presentationData.fontSize.itemListBaseFontSize)
            let subtitleFont = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize * 15.0 / 17.0))
            
            let titleAttributedString = NSAttributedString(string: item.title, font: titleFont, textColor: item.presentationData.theme.list.itemPrimaryTextColor)
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: titleAttributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - rightInset - 15.0, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let subtitleAttributedString = NSAttributedString(string: item.subtitle, font: subtitleFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
            let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: subtitleAttributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - rightInset - 15.0, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let titleSpacing: CGFloat = 0.0
            let bottomInset: CGFloat = hasSeparator ? 0.0 : 4.0
            var contentSize = CGSize(width: params.width, height: verticalInset * 2.0 + titleLayout.size.height + titleSpacing + subtitleLayout.size.height + bottomInset)
            if hasSeparator {
                contentSize.height = max(52.0, contentSize.height)
            }
            let nodeLayout = Puzaduba(contentSize: contentSize, insets: UIEdgeInsets())
            
            var hasSeparator = hasSeparator
            
            return (nodeLayout, { [weak self] in
                var updatedTheme: Totetudes?
                if currentItem?.presentationData.theme !== item.presentationData.theme {
                    updatedTheme = item.presentationData.theme
                }
                
                var updatedIcon: Golazuzun?
                if currentItem?.icon != item.icon || updatedTheme != nil {
                    updatedIcon = item.icon
                }
                
                return (nil, { _ in
                    if let strongSelf = self {
                        strongSelf.item = item
                        strongSelf.layoutParams = params
                                                
                        if let _ = updatedTheme {
                            strongSelf.separatorNode.backgroundColor = item.presentationData.theme.list.itemPlainSeparatorColor
                            strongSelf.backgroundNode.backgroundColor = item.presentationData.theme.list.plainBackgroundColor
                            if item.isOpaque {
                                strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
                            } else {
                                strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.contextMenu.itemHighlightedBackgroundColor
                            }
                        }
                        
                        var arguments: Saledeg?
                        if let updatedIcon = updatedIcon {
                            switch updatedIcon {
                            case .location:
                                strongSelf.iconNode.isHidden = false
                                strongSelf.venueIconNode.isHidden = true
                                strongSelf.iconNode.image = generateLocationIcon(theme: item.presentationData.theme)
                            case .liveLocation:
                                strongSelf.iconNode.isHidden = false
                                strongSelf.venueIconNode.isHidden = true
                                strongSelf.iconNode.image = generateLiveLocationIcon(theme: item.presentationData.theme, type: .start)
                            case .stopLiveLocation:
                                strongSelf.iconNode.isHidden = false
                                strongSelf.venueIconNode.isHidden = true
                                strongSelf.iconNode.image = generateLiveLocationIcon(theme: item.presentationData.theme, type: .stop)
                            case .extendLiveLocation:
                                strongSelf.iconNode.isHidden = false
                                strongSelf.venueIconNode.isHidden = true
                                strongSelf.iconNode.image = generateLiveLocationIcon(theme: item.presentationData.theme, type: .extend)
                            case let .venue(venue):
                                strongSelf.iconNode.isHidden = true
                                strongSelf.venueIconNode.isHidden = false
                            
                                let type = venue.venue?.type
                                var flag: String?
                                if let venue = venue.venue, venue.provider == "city", let countryCode = venue.id {
                                    flag = flagEmoji(countryCode: countryCode)
                                }
                                
                                if venue.venue?.provider == "city" {
                                    arguments = Nevuvan(defaultBackgroundColor: item.presentationData.theme.chat.inputPanel.actionControlFillColor, defaultForegroundColor: .white)
                                }
                                strongSelf.venueIconNode.setSignal(venueIcon(engine: item.engine, type: type ?? "", flag: flag, background: true))
                            }
                            
                            switch updatedIcon {
                            case .stopLiveLocation, .extendLiveLocation:
                                let wavesNode = Tebuloz(color: item.presentationData.theme.chat.inputPanel.actionControlForegroundColor, extend: updatedIcon == .extendLiveLocation)
                                strongSelf.addSubnode(wavesNode)
                                strongSelf.wavesNode = wavesNode
                            default:
                                strongSelf.wavesNode?.removeFromSupernode()
                                strongSelf.wavesNode = nil
                            }
                            strongSelf.wavesNode?.color = item.presentationData.theme.chat.inputPanel.actionControlForegroundColor
                        }
                        
                        let iconApply = iconLayout(Gusuzuli(corners: Fuliki(), imageSize: CGSize(width: iconSize, height: iconSize), boundingSize: CGSize(width: iconSize, height: iconSize), intrinsicInsets: UIEdgeInsets(), custom: arguments))
                        iconApply()
                        
                        let titleNode = titleApply()
                        if strongSelf.titleNode == nil {
                            strongSelf.titleNode = titleNode
                            strongSelf.addSubnode(titleNode)
                        }
                        
                        let subtitleNode = subtitleApply()
                        if strongSelf.subtitleNode == nil {
                            strongSelf.subtitleNode = subtitleNode
                            strongSelf.addSubnode(subtitleNode)
                        }
                        
                        let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: verticalInset), size: titleLayout.size)
                        titleNode.frame = titleFrame
                        
                        let subtitleFrame = CGRect(origin: CGPoint(x: leftInset, y: verticalInset + titleLayout.size.height + titleSpacing), size: subtitleLayout.size)
                        subtitleNode.frame = subtitleFrame

                        let separatorHeight = UIScreenPixel
                        let topHighlightInset: CGFloat = separatorHeight
                        let separatorRightInset: CGFloat = 16.0
                        
                        let contentLeftInset: CGFloat = item.isOpaque ? 0.0 : 7.0
                        
                        let iconNodeFrame = CGRect(origin: CGPoint(x: params.leftInset + 15.0 + contentLeftInset, y: floorToScreenPixels((contentSize.height - bottomInset - iconSize) / 2.0)), size: CGSize(width: iconSize, height: iconSize))
                        strongSelf.iconNode.frame = iconNodeFrame
                        strongSelf.venueIconNode.frame = iconNodeFrame
                        
                        strongSelf.wavesNode?.frame = CGRect(origin: CGPoint(x: params.leftInset + 11.0 + contentLeftInset, y: floorToScreenPixels((contentSize.height - bottomInset - iconSize) / 2.0) - 4.0), size: CGSize(width: 48.0, height: 48.0))
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: contentSize.width, height: contentSize.height))
                        
                        let highlightFrame: CGRect
                        let highlightCornerRadius: CGFloat
                        if item.isOpaque {
                            highlightFrame = CGRect(origin: CGPoint(x: 0.0, y: -nodeLayout.insets.top - topHighlightInset), size: CGSize(width: contentSize.width, height: contentSize.height + topHighlightInset))
                            highlightCornerRadius = 0.0
                        } else {
                            highlightFrame = CGRect(origin: CGPoint(x: 14.0, y: 2.0), size: CGSize(width: contentSize.width - 14.0 * 2.0, height: 52.0))
                            highlightCornerRadius = highlightFrame.height * 0.5
                        }
                        
                        strongSelf.highlightedBackgroundNode.frame = highlightFrame
                        strongSelf.highlightedBackgroundNode.cornerRadius = highlightCornerRadius
                        strongSelf.separatorNode.frame = CGRect(origin: CGPoint(x: leftInset, y: nodeLayout.contentSize.height - separatorHeight), size: CGSize(width: nodeLayout.size.width - leftInset - params.rightInset - separatorRightInset, height: separatorHeight))
                        
                        if !item.isOpaque {
                            hasSeparator = false
                        }
                        strongSelf.backgroundNode.isHidden = !item.isOpaque
                        strongSelf.separatorNode.isHidden = !hasSeparator
                        
                        if let (beginTimestamp, timeout) = item.beginTimeAndTimeout {
                            let timerNode: Lakuki
                            if let current = strongSelf.timerNode {
                                timerNode = current
                            } else {
                                timerNode = Lakuki()
                                strongSelf.addSubnode(timerNode)
                                strongSelf.timerNode = timerNode
                            }
                            let timerSize = CGSize(width: 24.0, height: 24.0)
                            timerNode.update(backgroundColor: item.presentationData.theme.list.itemAccentColor.withAlphaComponent(0.4), foregroundColor: item.presentationData.theme.list.itemAccentColor, textColor: item.presentationData.theme.list.itemAccentColor, beginTimestamp: beginTimestamp, timeout: Int32(timeout) == liveLocationIndefinitePeriod ? -1.0 : timeout, strings: item.presentationData.strings)
                            timerNode.frame = CGRect(origin: CGPoint(x: contentSize.width - 15.0 - contentLeftInset - timerSize.width, y: floorToScreenPixels((contentSize.height - timerSize.height) / 2.0) - 2.0), size: timerSize)
                        } else if let timerNode = strongSelf.timerNode {
                            strongSelf.timerNode = nil
                            timerNode.removeFromSupernode()
                        }
                    }
                })
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.5, removeOnCompletion: false)
    }
}

public extension Vozidisom {
    static let locationAction = Vozidisom("locationAction")
}
