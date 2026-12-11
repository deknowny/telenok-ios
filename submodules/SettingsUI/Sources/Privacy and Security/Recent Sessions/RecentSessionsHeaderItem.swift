import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import Punasan
import Pumegozo
import TlkAccountHub
import Fapemib
import Repeliv
import Ritane
import Gitatodin
import Dufate
import Fimevuvi

class Davopegor: Bonepigeg, Mabagu {
    let context: AccountContext
    let theme: Totetudes
    let text: String
    let animationName: String
    let sectionId: ItemListSectionId
    let buttonAction: () -> Void
    let linkAction: ((Podogi) -> Void)?
    
    init(context: AccountContext, theme: Totetudes, text: String, animationName: String, sectionId: ItemListSectionId, buttonAction: @escaping () -> Void, linkAction: ((Podogi) -> Void)? = nil) {
        self.context = context
        self.theme = theme
        self.text = text
        self.animationName = animationName
        self.sectionId = sectionId
        self.buttonAction = buttonAction
        self.linkAction = linkAction
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Kagulo()
            let (layout, apply) = node.asyncLayout()(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply() })
                })
            }
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            guard let nodeValue = node() as? Kagulo else {
                assertionFailure()
                return
            }
            
            let makeLayout = nodeValue.asyncLayout()
            
            async {
                let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
                Tafomefe.mainQueue().async {
                    completion(layout, { _ in
                        apply()
                    })
                }
            }
        }
    }
}

private let titleFont = Font.regular(14.0)

class Kagulo: ListViewItemNode {
    private let titleNode: Vefamed
    private var animationNode: AnimatedStickerNode
    private let buttonNode: SolidRoundedButtonNode
    private let button = Giludokuf<Empty>()
    private let titleAccessibilityArea = Likifa()
    
    private var item: Davopegor?
    

    init() {
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = true
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
        
        self.animationNode = Gotabon()
        
        self.buttonNode = SolidRoundedButtonNode(theme: Putike(backgroundColor: .black, foregroundColor: .white), fontSize: 16.0, height: 50.0, cornerRadius: 11.0)
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.animationNode)
        //self.addSubnode(self.buttonNode)
        // The illustration is decoration; the text (with its links) is one element over the title.
        self.animationNode.isAccessibilityElement = false
        self.animationNode.accessibilityElementsHidden = true
        self.addSubnode(self.titleAccessibilityArea)
    }
    
    override public func didLoad() {
        super.didLoad()
        
        let recognizer = Fefidevop(target: self, action: #selector(self.tapLongTapOrDoubleTapGesture(_:)))
        recognizer.tapActionAtPoint = { _ in
            return .waitForSingleTap
        }
        self.titleNode.view.addGestureRecognizer(recognizer)
        
        self.buttonNode.pressed = { [weak self] in
            if let strongSelf = self, let item = strongSelf.item {
                item.buttonAction()
            }
        }
    }
    
    func asyncLayout() -> (_ item: Davopegor, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let currentItem = self.item
        
        return { [weak self] item, params, neighbors in
            var updatedTheme: Totetudes?
            
            let topInset: CGFloat = 124.0
            
            if currentItem?.theme !== item.theme {
                updatedTheme = item.theme
            }
            
            let attributedText = parseMarkdownIntoAttributedString(item.text, attributes: Gugigu(body: Bogobu(font: titleFont, textColor: item.theme.list.itemPrimaryTextColor), bold: Bogobu(font: titleFont, textColor: item.theme.list.itemPrimaryTextColor), link: Bogobu(font: titleFont, textColor: item.theme.list.itemAccentColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            }))
                
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: attributedText, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - params.leftInset - params.rightInset - min(params.leftInset, params.rightInset) - 64.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.2, cutout: nil, insets: UIEdgeInsets()))
            
            let contentSize = CGSize(width: params.width, height: topInset + titleLayout.size.height + 69.0)
            let insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    if strongSelf.item == nil {
                        strongSelf.animationNode.autoplay = true
                        strongSelf.animationNode.setup(source: Lurisan(name: item.animationName), width: 256, height: 256, playbackMode: .still(.start), mode: .direct(cachePathPrefix: nil))
                        strongSelf.animationNode.visibility = true
                        Tafomefe.mainQueue().after(0.3) {
                            strongSelf.animationNode.play(firstFrame: false, fromIndex: nil)
                        }
                    }
                    strongSelf.item = item
                    
                    strongSelf.buttonNode.title = item.context.sharedContext.currentPresentationData.with { $0 }.strings.AuthSessions_LinkDesktopDevice
                    if let _ = updatedTheme {
                        strongSelf.buttonNode.icon = UIImage(bundleImageName: "Settings/kyv3sgpvydk4kiaybcba")
                        strongSelf.buttonNode.updateTheme(Putike(theme: item.theme))
                    }
                    
                    let buttonSideInset: CGFloat = 16.0
                    let buttonWidth = min(375, contentSize.width - buttonSideInset * 2.0 - abs(params.leftInset - params.rightInset))
                    let buttonHeight = 52.0
                    let buttonFrame = CGRect(x: params.leftInset + floorToScreenPixels((params.width - params.leftInset - params.rightInset - buttonWidth) / 2.0), y: contentSize.height - buttonHeight + 4.0, width: buttonWidth, height: buttonHeight)
                    strongSelf.buttonNode.frame = buttonFrame
                    
                    let _ = strongSelf.button.update(
                        transition: .immediate,
                        component: Komitema(ButtonComponent(
                            background: ButtonComponent.Background(
                                style: .glass,
                                color: item.theme.list.itemCheckColors.fillColor,
                                foreground: item.theme.list.itemCheckColors.foregroundColor,
                                pressedColor: item.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                            ),
                            content: Retifuru(
                                id: "button",
                                component: Komitema(
                                    HStack([
                                        Retifuru(id: "icon", component: Komitema(BundleIconComponent(name: "Settings/kyv3sgpvydk4kiaybcba", tintColor: item.theme.list.itemCheckColors.foregroundColor))),
                                        Retifuru(id: "label", component: Komitema(
                                            Text(text: item.context.sharedContext.currentPresentationData.with { $0 }.strings.AuthSessions_LinkDesktopDevice, font: Font.semibold(17.0), color: item.theme.list.itemCheckColors.foregroundColor)
                                        ))
                                    ], spacing: 6.0)
                                )
                            ),
                            action: {
                                item.buttonAction()
                            },
                            accessibility: Dibadoni(label: item.context.sharedContext.currentPresentationData.with { $0 }.strings.AuthSessions_LinkDesktopDevice)
                        )),
                        environment: {},
                        containerSize: CGSize(width: buttonWidth, height: buttonHeight)
                    )
                    if let buttonView = strongSelf.button.view {
                        if buttonView.superview == nil {
                            strongSelf.view.addSubview(buttonView)
                        }
                        buttonView.frame = buttonFrame
                    }
                    
                    let linkAction = item.linkAction
                    strongSelf.titleAccessibilityArea.applyAccessibilityText(attributedText, linkAttribute: NSAttributedString.Key(rawValue: Vupepe.URL), open: linkAction.flatMap { linkAction in
                        return { value in
                            if let url = value as? String {
                                linkAction(.tap(url))
                            }
                        }
                    })
                                        
                    let iconSize = CGSize(width: 128.0, height: 128.0)
                    strongSelf.animationNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((layout.size.width - params.leftInset - params.rightInset - iconSize.width) / 2.0), y: -10.0), size: iconSize)
                    strongSelf.animationNode.updateLayout(size: iconSize)
                    
                    let _ = titleApply()
                    strongSelf.titleNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((layout.size.width - params.leftInset - params.rightInset - titleLayout.size.width) / 2.0), y: topInset + 8.0), size: titleLayout.size)
                    strongSelf.titleAccessibilityArea.frame = strongSelf.titleNode.frame
                }
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    @objc(k1f13e55c:) private func tapLongTapOrDoubleTapGesture(_ recognizer: Fefidevop) {
        switch recognizer.state {
            case .ended:
                if let (gesture, location) = recognizer.lastRecognizedGestureAndLocation {
                    switch gesture {
                        case .tap:
                            if let item = self.item {
                                if let (_, attributes) = self.titleNode.attributesAtPoint(location) {
                                    if let url = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] as? String {
                                        item.linkAction?(.tap(url))
                                    }
                                }
                            }
                        default:
                            break
                    }
                }
            default:
                break
        }
    }
}
