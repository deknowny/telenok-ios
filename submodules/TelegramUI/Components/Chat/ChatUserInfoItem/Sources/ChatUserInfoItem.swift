import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Repeliv
import Gasulopuk
import Tatene
import TlkAccountHub
import Vivuzo
import Rebesosov
import Pinoriden
import Vedizope
import Zezepati
import Bezolov
import Gisogizes

public final class ChatUserInfoItem: Bonepigeg {
    fileprivate let peer: Borusedu
    fileprivate let verification: Kemafisuk?
    fileprivate let registrationDate: String?
    fileprivate let phoneCountry: String?
    fileprivate let groupsInCommonCount: Int32
    fileprivate let controllerInteraction: ChatControllerInteraction
    fileprivate let presentationData: Suponat
    fileprivate let context: AccountContext

    // Decodes to nil on the chat side, which is the same branch a missing neighbor takes.
    public var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    public init(
        peer: Borusedu,
        verification: Kemafisuk?,
        registrationDate: String?,
        phoneCountry: String?,
        groupsInCommonCount: Int32,
        controllerInteraction: ChatControllerInteraction,
        presentationData: Suponat,
        context: AccountContext
    ) {
        self.peer = peer
        self.verification = verification
        self.registrationDate = registrationDate
        self.phoneCountry = phoneCountry
        self.groupsInCommonCount = groupsInCommonCount
        self.controllerInteraction = controllerInteraction
        self.presentationData = presentationData
        self.context = context
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        let configure = {
            let node = Daletoso()
            
            let nodeLayout = node.asyncLayout()
            let (layout, apply) = nodeLayout(self, params)
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply(.None) })
                })
            }
        }
        if Thread.isMainThread {
            async {
                configure()
            }
        } else {
            configure()
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Daletoso {
                let nodeLayout = nodeValue.asyncLayout()
                
                async {
                    let (layout, apply) = nodeLayout(self, params)
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply(animation)
                        })
                    }
                }
            }
        }
    }
}

public final class Daletoso: ListViewItemNode, TKGestureRecognizerDelegate {
    public var controllerInteraction: ChatControllerInteraction?
    
    public let offsetContainer: TKDisplayNode

    /// The vertical offset the LIST last asked this node to hold, via `updateTrailingItemSpace`.
    ///
    /// Remembered because the layout apply below rewrites `offsetContainer.frame` — it is the only
    /// place the container's SIZE is set — and would otherwise discard the offset on every re-layout.
    /// The list does re-issue the value at the end of the same pass, so the discard is invisible while
    /// that re-issue is immediate; on a pass whose transition is animated it is not, and the block
    /// springs from the discarded zero back to the position it never actually left. Holding the value
    /// here means nothing needs restoring: an unchanged offset re-applies as a no-op
    /// (`CALayer.animateFrame` returns early on `from == to`), while a genuine change still travels on
    /// the pass transition.
    private var trailingItemSpaceOffset: CGFloat = 0.0

    public let titleNode: Vefamed
    public let subtitleNode: Vefamed
    
    private let registrationDateTitleTextNode: Vefamed
    private let registrationDateValueTextNode: Vefamed
    private var registrationDateText: String?
    
    private let phoneCountryTitleTextNode: Vefamed
    private let phoneCountryValueTextNode: Vefamed
    private var phoneCountryText: String?
    private let phoneCountryFlagAnimations = Lusapot()
    
    private let groupsTitleTextNode: Vefamed
    private let groupsValueTextNode: Vefamed
    private let groupsButtonNode: Zesobaz
    private let groupsAvatarsNode: MergedAvatarsNode
    private let groupsArrowNode: TKImageNode
    
    private var groupsInCommonContext: Fazelobil?
    private var groupsInCommonDisposable: Zinetu?
    private var groupsInCommon: [Borusedu] = []
    
    private let disclaimerTextNode: TextNodeWithEntities
    
    private var theme: Gitafonu?
    
    private var wallpaperBackgroundNode: WallpaperBackgroundNode?
    private var backgroundContent: Tepetagan?
    
    private var absolutePosition: (CGRect, CGSize)?
    
    private var item: ChatUserInfoItem?
    
    public init() {
        self.offsetContainer = TKDisplayNode()
        
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.displaysAsynchronously = false
        
        self.subtitleNode = Vefamed()
        self.subtitleNode.isUserInteractionEnabled = false
        self.subtitleNode.displaysAsynchronously = false
        
        self.registrationDateTitleTextNode = Vefamed()
        self.registrationDateTitleTextNode.isUserInteractionEnabled = false
        self.registrationDateTitleTextNode.displaysAsynchronously = false
        self.registrationDateValueTextNode = Vefamed()
        self.registrationDateValueTextNode.isUserInteractionEnabled = false
        self.registrationDateValueTextNode.displaysAsynchronously = false
        
        self.phoneCountryTitleTextNode = Vefamed()
        self.phoneCountryTitleTextNode.isUserInteractionEnabled = false
        self.phoneCountryTitleTextNode.displaysAsynchronously = false
        self.phoneCountryValueTextNode = Vefamed()
        self.phoneCountryValueTextNode.isUserInteractionEnabled = false
        self.phoneCountryValueTextNode.displaysAsynchronously = false
        
        self.groupsTitleTextNode = Vefamed()
        self.groupsTitleTextNode.isUserInteractionEnabled = false
        self.groupsTitleTextNode.displaysAsynchronously = false
        self.groupsValueTextNode = Vefamed()
        self.groupsValueTextNode.isUserInteractionEnabled = false
        self.groupsValueTextNode.displaysAsynchronously = false
        
        self.groupsAvatarsNode = MergedAvatarsNode()
        
        self.groupsArrowNode = TKImageNode()
        self.groupsArrowNode.displaysAsynchronously = false
        
        self.groupsButtonNode = Zesobaz()
        
        self.disclaimerTextNode = TextNodeWithEntities()
        self.disclaimerTextNode.textNode.isUserInteractionEnabled = false
        self.disclaimerTextNode.textNode.displaysAsynchronously = false
        
        super.init(layerBacked: false, rotated: true)
        
        self.transform = CATransform3DMakeRotation(CGFloat.pi, 0.0, 0.0, 1.0)
        
        self.addSubnode(self.offsetContainer)
        self.offsetContainer.addSubnode(self.titleNode)
        self.offsetContainer.addSubnode(self.subtitleNode)
        self.offsetContainer.addSubnode(self.disclaimerTextNode.textNode)
        self.offsetContainer.addSubnode(self.groupsAvatarsNode)
        self.offsetContainer.addSubnode(self.groupsArrowNode)
        self.offsetContainer.addSubnode(self.groupsButtonNode)
        self.wantsTrailingItemSpaceUpdates = true
        
        self.groupsButtonNode.highligthedChanged = { [weak self] highlighted in
            if let self {
                if highlighted {
                    self.groupsValueTextNode.layer.removeAnimation(forKey: "opacity")
                    self.groupsValueTextNode.alpha = 0.4
                    
                    self.groupsAvatarsNode.layer.removeAnimation(forKey: "opacity")
                    self.groupsAvatarsNode.alpha = 0.4
                    
                    self.groupsArrowNode.layer.removeAnimation(forKey: "opacity")
                    self.groupsArrowNode.alpha = 0.4
                } else {
                    self.groupsValueTextNode.alpha = 1.0
                    self.groupsValueTextNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    
                    self.groupsAvatarsNode.alpha = 1.0
                    self.groupsAvatarsNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    
                    self.groupsArrowNode.alpha = 1.0
                    self.groupsArrowNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
        self.groupsButtonNode.addTarget(self, action: #selector(self.groupsPressed), forControlEvents: .touchUpInside)
    }
                
    override public func didLoad() {
        super.didLoad()
        
        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:)))
        tapRecognizer.delegate = self.wrappedGestureRecognizerDelegate
        self.offsetContainer.view.addGestureRecognizer(tapRecognizer)
    }
    
    public override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer.view === self.offsetContainer.view {
            let location = gestureRecognizer.location(in: self.offsetContainer.view)
            if let backgroundContent = self.backgroundContent, backgroundContent.frame.contains(location) {
                return true
            }
            return false
        }
        return true
    }
    
    @objc private func tapGesture(_ gestureRecognizer: UITapGestureRecognizer) {
        guard let item = self.item else {
            return
        }
        item.controllerInteraction.openPeer(item.peer, .info(nil), nil, .default)
    }
    
    override public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        super.updateAbsoluteRect(rect, within: containerSize)
        
        self.absolutePosition = (rect, containerSize)
    }
    
    @objc(k5c156089) private func groupsPressed() {
        guard let item = self.item else {
            return
        }
        item.controllerInteraction.openPeer(item.peer, .info(Lopinit.Tomelokup(switchToGroupsInCommon: true)), nil, .default)
    }
    
    public func asyncLayout() -> (_ item: ChatUserInfoItem, _ width: Zivokos) -> (Puzaduba, (Zinidemif) -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        let makeRegistrationDateTitleLayout = Vefamed.asyncLayout(self.registrationDateTitleTextNode)
        let makeRegistrationDateValueLayout = Vefamed.asyncLayout(self.registrationDateValueTextNode)
        let makePhoneCountryTitleLayout = Vefamed.asyncLayout(self.phoneCountryTitleTextNode)
        let makePhoneCountryValueLayout = Vefamed.asyncLayout(self.phoneCountryValueTextNode)
        let makeGroupsTitleLayout = Vefamed.asyncLayout(self.groupsTitleTextNode)
        let makeGroupsValueLayout = Vefamed.asyncLayout(self.groupsValueTextNode)
        let makeDisclaimerLayout = TextNodeWithEntities.asyncLayout(self.disclaimerTextNode)

        let currentItem = self.item
        let currentRegistrationDateText = self.registrationDateText
        let currentPhoneCountryText = self.phoneCountryText
        
        return { [weak self] item, params in
            let themeUpdated = item.presentationData.theme !== currentItem?.presentationData.theme
                            
            var backgroundSize = CGSize(width: 240.0, height: 0.0)
            
            let verticalItemInset: CGFloat = 10.0
            let horizontalInset: CGFloat = 10.0 + params.leftInset
            let horizontalContentInset: CGFloat = 16.0
            let verticalInset: CGFloat = 17.0
            let verticalSpacing: CGFloat = 6.0
            let paragraphSpacing: CGFloat = 3.0
            let attributeSpacing: CGFloat = 10.0
            
            let primaryTextColor = serviceMessageColorComponents(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper).primaryText
            let subtitleColor = primaryTextColor.withAlphaComponent(item.presentationData.theme.theme.overallDarkAppearance ? 0.7 : 0.8)
            
            backgroundSize.height += verticalInset
            
            let constrainedWidth = params.width - (horizontalInset + horizontalContentInset) * 2.0
           
            let infoConstrainedSize = CGSize(width: floor(constrainedWidth * 0.7), height: CGFloat.greatestFiniteMagnitude)
            
            var maxTitleWidth: CGFloat = 0.0
            var maxValueWidth: CGFloat = 0.0
            
            var phoneCountryText: String?
            let phoneCountryTitleLayoutAndApply: (Tupeseti, () -> Vefamed)?
            let phoneCountryValueLayoutAndApply: (Tupeseti, () -> Vefamed)?
            if let phoneCountry = item.phoneCountry {
                if let currentPhoneCountryText {
                    phoneCountryText = currentPhoneCountryText
                } else {
                    var countryName = ""
                    let countriesConfiguration = item.context.currentCountriesConfiguration.with { $0 }
                    if phoneCountry == "FT" {
                        countryName = item.presentationData.strings.Chat_NonContactUser_AnonymousNumber
                    } else if let country = countriesConfiguration.countries.first(where: { $0.id == phoneCountry }) {
                        countryName = country.localizedName ?? country.name
                    } else if phoneCountry == "TS" {
                        countryName = "Test"
                    }
                    phoneCountryText = countryName
                }
                phoneCountryTitleLayoutAndApply = makePhoneCountryTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Chat_NonContactUser_PhoneNumber, font: Font.regular(13.0), textColor: subtitleColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: infoConstrainedSize, alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                phoneCountryValueLayoutAndApply = makePhoneCountryValueLayout(Lovapupid(attributedString: countryFlagAndNameAttributedString(countryId: phoneCountry, name: phoneCountryText ?? "", font: Font.semibold(13.0), textColor: primaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: infoConstrainedSize, alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                backgroundSize.height += verticalSpacing
                backgroundSize.height += phoneCountryValueLayoutAndApply?.0.size.height ?? 0
                
                maxTitleWidth = max(maxTitleWidth, (phoneCountryTitleLayoutAndApply?.0.size.width ?? 0))
                maxValueWidth = max(maxValueWidth, (phoneCountryValueLayoutAndApply?.0.size.width ?? 0))
            } else {
                phoneCountryTitleLayoutAndApply = nil
                phoneCountryValueLayoutAndApply = nil
            }
            
            var registrationDateText: String?
            let registrationDateTitleLayoutAndApply: (Tupeseti, () -> Vefamed)?
            let registrationDateValueLayoutAndApply: (Tupeseti, () -> Vefamed)?
            if let registrationDate = item.registrationDate {
                if let currentRegistrationDateText {
                    registrationDateText = currentRegistrationDateText
                } else {
                    let components = registrationDate.components(separatedBy: ".")
                    if components.count == 2, let first = Int32(components[0]), let second = Int32(components[1]) {
                        let month = first - 1
                        let year = second - 1900
                        registrationDateText = stringForMonth(strings: item.presentationData.strings, month: month, ofYear: year)
                    } else {
                        registrationDateText = ""
                    }
                }
                registrationDateTitleLayoutAndApply = makeRegistrationDateTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Chat_NonContactUser_Registration, font: Font.regular(13.0), textColor: subtitleColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: infoConstrainedSize, alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                registrationDateValueLayoutAndApply = makeRegistrationDateValueLayout(Lovapupid(attributedString: NSAttributedString(string: registrationDateText ?? "", font: Font.semibold(13.0), textColor: primaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: infoConstrainedSize, alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                backgroundSize.height += verticalSpacing
                backgroundSize.height += registrationDateValueLayoutAndApply?.0.size.height ?? 0
                
                maxTitleWidth = max(maxTitleWidth, (registrationDateTitleLayoutAndApply?.0.size.width ?? 0))
                maxValueWidth = max(maxValueWidth, (registrationDateValueLayoutAndApply?.0.size.width ?? 0))
            } else {
                registrationDateTitleLayoutAndApply = nil
                registrationDateValueLayoutAndApply = nil
            }
            
            let avatarImageSize: CGFloat = 18.0
            let avatarSpacing: CGFloat = 9.0
            let avatarBorder: CGFloat = 1.0
                        
            let groupsValueText: NSMutableAttributedString
            let groupsInCommonCount = item.groupsInCommonCount
            var estimatedValueOffset: CGFloat = 0.0
            if groupsInCommonCount > 0 {
                groupsValueText = NSMutableAttributedString(string: item.presentationData.strings.Chat_NonContactUser_GroupsCount(groupsInCommonCount), font: Font.semibold(13.0), textColor: primaryTextColor)
                estimatedValueOffset = avatarImageSize + CGFloat(min(2, max(0, item.groupsInCommonCount - 1))) * avatarSpacing + 4.0 + 10.0
            } else {
                groupsValueText = NSMutableAttributedString(string: "", font: Font.semibold(13.0), textColor: primaryTextColor)
            }
                
            let groupsTitleLayoutAndApply: (Tupeseti, () -> Vefamed)?
            let groupsValueLayoutAndApply: (Tupeseti, () -> Vefamed)?
            if !groupsValueText.string.isEmpty {
                groupsTitleLayoutAndApply = makeGroupsTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Chat_NonContactUser_Groups, font: Font.regular(13.0), textColor: subtitleColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: infoConstrainedSize, alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                groupsValueLayoutAndApply = makeGroupsValueLayout(Lovapupid(attributedString: groupsValueText, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: infoConstrainedSize, alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                backgroundSize.height += verticalSpacing
                backgroundSize.height += groupsValueLayoutAndApply?.0.size.height ?? 0.0
                
                maxTitleWidth = max(maxTitleWidth, groupsTitleLayoutAndApply?.0.size.width ?? 0)
                maxValueWidth = max(maxValueWidth, (groupsValueLayoutAndApply?.0.size.width ?? 0) + estimatedValueOffset)
            } else {
                groupsTitleLayoutAndApply = nil
                groupsValueLayoutAndApply = nil
            }
            
            let titleConstrainedWidth = maxTitleWidth + attributeSpacing + maxValueWidth
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.peer.displayTitle(strings: item.presentationData.strings, displayOrder: item.presentationData.nameDisplayOrder), font: Font.semibold(15.0), textColor: primaryTextColor), backgroundColor: nil, maximumNumberOfLines: 3, truncationType: .end, constrainedSize: CGSize(width: titleConstrainedWidth, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            backgroundSize.height += titleLayout.size.height
            backgroundSize.height += verticalSpacing
            
            let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Chat_NonContactUser_Subtitle, font: Font.regular(13.0), textColor: subtitleColor), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: titleConstrainedWidth, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            backgroundSize.height += subtitleLayout.size.height
            backgroundSize.height += verticalSpacing + paragraphSpacing

            backgroundSize.width = horizontalContentInset * 2.0 + maxTitleWidth + attributeSpacing + maxValueWidth
            
            let disclaimerText: NSMutableAttributedString
            if let verification = item.verification {
                let textFont = Font.regular(13.0)
                let iconPrefix = " #  "
                let iconPrefixLength = (iconPrefix as NSString).length
                let descriptionEntities = verification.descriptionEntities.map { entity in
                    return Vafumelu(
                        range: (entity.range.lowerBound + iconPrefixLength) ..< (entity.range.upperBound + iconPrefixLength),
                        type: entity.type
                    )
                }
                disclaimerText = NSMutableAttributedString(attributedString: stringWithAppliedEntities(
                    iconPrefix + verification.description,
                    entities: descriptionEntities,
                    baseColor: subtitleColor,
                    linkColor: subtitleColor,
                    baseFont: textFont,
                    linkFont: textFont,
                    boldFont: Font.semibold(13.0),
                    italicFont: Font.italic(13.0),
                    boldItalicFont: Font.semiboldItalic(13.0),
                    fixedFont: Font.monospace(13.0),
                    blockQuoteFont: textFont,
                    message: nil,
                    paragraphAlignment: .center
                ))
                if let range = disclaimerText.string.range(of: "#") {
                    disclaimerText.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: verification.iconFileId, file: nil), range: NSRange(range, in: disclaimerText.string))
                    disclaimerText.addAttribute(.foregroundColor, value: subtitleColor, range: NSRange(range, in: disclaimerText.string))
                    disclaimerText.addAttribute(.baselineOffset, value: 2.0, range: NSRange(range, in: disclaimerText.string))
                }
            } else {
                disclaimerText = NSMutableAttributedString(string: " #   \(item.presentationData.strings.Chat_NonContactUser_Disclaimer)", font: Font.regular(13.0), textColor: subtitleColor)
                if let range = disclaimerText.string.range(of: "#") {
                    disclaimerText.addAttribute(.attachment, value: Vanitefot.chatUserInfoWarningIcon(item.presentationData.theme.theme)!, range: NSRange(range, in: disclaimerText.string))
                    disclaimerText.addAttribute(.foregroundColor, value: subtitleColor, range: NSRange(range, in: disclaimerText.string))
                    disclaimerText.addAttribute(.baselineOffset, value: 2.0, range: NSRange(range, in: disclaimerText.string))
                }
            }
            
            let (disclaimerLayout, disclaimerApply) = makeDisclaimerLayout(Lovapupid(attributedString: disclaimerText, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: backgroundSize.width - horizontalContentInset * 2.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            backgroundSize.height += verticalSpacing * 2.0 + paragraphSpacing
            backgroundSize.height += disclaimerLayout.size.height
            
            backgroundSize.height += verticalInset
         
            let backgroundFrame = CGRect(origin: CGPoint(x: floor((params.width - backgroundSize.width) / 2.0), y: verticalItemInset + 4.0), size: backgroundSize)

            let itemLayout = Puzaduba(contentSize: CGSize(width: params.width, height: backgroundSize.height + verticalItemInset * 2.0), insets: UIEdgeInsets())
            return (itemLayout, { _ in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.theme = item.presentationData.theme
                    
                    if themeUpdated {
                        strongSelf.groupsArrowNode.image = generateTintedImage(image: UIImage(bundleImageName: "Contact List/fkxnkecyj4pghfv45joce"), color: primaryTextColor)
                    }
                                        
                    if item.groupsInCommonCount > 0 {
                        if strongSelf.groupsInCommonContext == nil {
                            let groupsInCommonContext = Fazelobil(account: item.context.account, peerId: item.peer.id)
                            strongSelf.groupsInCommonContext = groupsInCommonContext
                            strongSelf.groupsInCommonDisposable = (groupsInCommonContext.state
                            |> deliverOnMainQueue).start(next: { [weak self] state in
                                guard let self, let item = self.item else {
                                    return
                                }
                                self.groupsInCommon = Array(state.peers.compactMap { $0.peer }.prefix(3)).map(Borusedu.init)
                                self.groupsAvatarsNode.update(context: item.context, peers: self.groupsInCommon, synchronousLoad: true, imageSize: avatarImageSize, imageSpacing: avatarSpacing, borderWidth: avatarBorder)
                            })
                        }
                    }
                    
                    if item.presentationData.theme.theme.overallDarkAppearance {
                        strongSelf.registrationDateTitleTextNode.layer.compositingFilter = nil
                        strongSelf.phoneCountryTitleTextNode.layer.compositingFilter = nil
                        strongSelf.groupsTitleTextNode.layer.compositingFilter = nil
                        strongSelf.subtitleNode.layer.compositingFilter = nil
                        strongSelf.disclaimerTextNode.textNode.layer.compositingFilter = nil
                    } else {
                        strongSelf.registrationDateTitleTextNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                        strongSelf.phoneCountryTitleTextNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                        strongSelf.groupsTitleTextNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                        strongSelf.subtitleNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                        strongSelf.disclaimerTextNode.textNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                    }
                    
                    strongSelf.registrationDateText = registrationDateText
                    strongSelf.phoneCountryText = phoneCountryText
                                        
                    strongSelf.controllerInteraction = item.controllerInteraction
                    
                    strongSelf.offsetContainer.frame = CGRect(origin: CGPoint(x: 0.0, y: strongSelf.trailingItemSpaceOffset), size: itemLayout.contentSize)
                    
                    let _ = titleApply()
                    var contentOriginY = backgroundFrame.origin.y + verticalInset
                    let titleFrame = CGRect(origin: CGPoint(x: backgroundFrame.origin.x + floor((backgroundSize.width - titleLayout.size.width) / 2.0), y: contentOriginY), size: titleLayout.size)
                    strongSelf.titleNode.frame = titleFrame
                    contentOriginY += titleLayout.size.height
                    contentOriginY += verticalSpacing - paragraphSpacing
                    
                    let _ = subtitleApply()
                    let subtitleFrame = CGRect(origin: CGPoint(x: backgroundFrame.origin.x + floor((backgroundSize.width - subtitleLayout.size.width) / 2.0), y: contentOriginY), size: subtitleLayout.size)
                    strongSelf.subtitleNode.frame = subtitleFrame
                    contentOriginY += subtitleLayout.size.height
                    contentOriginY += verticalSpacing * 2.0 + paragraphSpacing
                    
                    var attributeMidpoints: [CGFloat] = []
                    
                    func appendAttributeMidpoint(titleLayout: Tupeseti?, valueLayout: Tupeseti?, valueOffset: CGFloat = 0.0) {
                        if let valueLayout {
                            let midpoint = backgroundSize.width - horizontalContentInset - valueLayout.size.width - valueOffset - attributeSpacing / 2.0
                            attributeMidpoints.append(midpoint)
                        }
                    }
                    appendAttributeMidpoint(titleLayout: phoneCountryTitleLayoutAndApply?.0, valueLayout: phoneCountryValueLayoutAndApply?.0)
                    appendAttributeMidpoint(titleLayout: registrationDateTitleLayoutAndApply?.0, valueLayout: registrationDateValueLayoutAndApply?.0)
                    appendAttributeMidpoint(titleLayout: groupsTitleLayoutAndApply?.0, valueLayout: groupsValueLayoutAndApply?.0, valueOffset: estimatedValueOffset)
                    
                    let middleX = floorToScreenPixels(attributeMidpoints.min() ?? backgroundSize.width / 2.0)
                                                      
                    let titleMaxX: CGFloat = backgroundFrame.minX + middleX - attributeSpacing / 2.0
                    let valueMinX: CGFloat = backgroundFrame.minX + middleX + attributeSpacing / 2.0
                  
                    func positionAttributeNodes(
                        titleTextNode: Vefamed,
                        valueTextNode: Vefamed,
                        valueOffset: CGFloat = 0.0,
                        titleLayoutAndApply: (Tupeseti, () -> Vefamed)?,
                        valueLayoutAndApply: (Tupeseti, () -> Vefamed)?
                    ) {
                        if let (titleLayout, titleApply) = titleLayoutAndApply {
                            if titleTextNode.supernode == nil {
                                strongSelf.offsetContainer.addSubnode(titleTextNode)
                            }
                            let _ = titleApply()
                            titleTextNode.frame = CGRect(
                                origin: CGPoint(x: titleMaxX - titleLayout.size.width, y: contentOriginY),
                                size: titleLayout.size
                            )
                        }
                        if let (valueLayout, valueApply) = valueLayoutAndApply {
                            if valueTextNode.supernode == nil {
                                strongSelf.offsetContainer.addSubnode(valueTextNode)
                            }
                            let _ = valueApply()
                            valueTextNode.frame = CGRect(
                                origin: CGPoint(x: valueMinX + valueOffset, y: contentOriginY),
                                size: valueLayout.size
                            )
                            contentOriginY += valueLayout.size.height + verticalSpacing
                        }
                    }
                    
                    positionAttributeNodes(
                        titleTextNode: strongSelf.phoneCountryTitleTextNode,
                        valueTextNode: strongSelf.phoneCountryValueTextNode,
                        titleLayoutAndApply: phoneCountryTitleLayoutAndApply,
                        valueLayoutAndApply: phoneCountryValueLayoutAndApply
                    )
                    strongSelf.phoneCountryFlagAnimations.update(layout: phoneCountryValueLayoutAndApply?.0, in: strongSelf.phoneCountryValueTextNode.view)
                    positionAttributeNodes(
                        titleTextNode: strongSelf.registrationDateTitleTextNode,
                        valueTextNode: strongSelf.registrationDateValueTextNode,
                        titleLayoutAndApply: registrationDateTitleLayoutAndApply,
                        valueLayoutAndApply: registrationDateValueLayoutAndApply
                    )
                              
                    var valueOffset: CGFloat = 0.0
                    if let groupsValueLayoutAndApply {
                        let avatarsFrame = CGRect(origin: CGPoint(x: valueMinX + groupsValueLayoutAndApply.0.size.width + 4.0, y: contentOriginY + floor((groupsValueLayoutAndApply.0.size.height - avatarImageSize) / 2.0)), size: CGSize(width: avatarImageSize + avatarSpacing * 2.0, height: avatarImageSize))
                        strongSelf.groupsAvatarsNode.frame = avatarsFrame
                        strongSelf.groupsAvatarsNode.updateLayout(size: avatarsFrame.size)
                        strongSelf.groupsAvatarsNode.update(context: item.context, peers: strongSelf.groupsInCommon, synchronousLoad: true, imageSize: avatarImageSize, imageSpacing: avatarSpacing, borderWidth: avatarBorder)
                        
                        if groupsInCommonCount > 0 {
                            valueOffset = avatarImageSize + CGFloat(min(2, max(0, groupsInCommonCount - 1))) * avatarSpacing + 4.0
                            strongSelf.groupsButtonNode.frame = CGRect(origin: CGPoint(x: valueMinX, y: contentOriginY), size: CGSize(width: groupsValueLayoutAndApply.0.size.width + 20.0, height: 18.0))
                            
                            strongSelf.groupsButtonNode.isHidden = false
                            strongSelf.groupsAvatarsNode.isHidden = false
                            strongSelf.groupsArrowNode.isHidden = false
                            
                            if let icon = strongSelf.groupsArrowNode.image {
                                strongSelf.groupsArrowNode.frame = CGRect(origin: CGPoint(x: avatarsFrame.minX + valueOffset, y: contentOriginY + 4.0 - UIScreenPixel), size: icon.size)
                            }
                        } else {
                            strongSelf.groupsAvatarsNode.isHidden = true
                            strongSelf.groupsButtonNode.isHidden = true
                            strongSelf.groupsArrowNode.isHidden = true
                        }
                    }
                    
                    positionAttributeNodes(
                        titleTextNode: strongSelf.groupsTitleTextNode,
                        valueTextNode: strongSelf.groupsValueTextNode,
                        titleLayoutAndApply: groupsTitleLayoutAndApply,
                        valueLayoutAndApply: groupsValueLayoutAndApply
                    )
                    
                    contentOriginY += verticalSpacing + paragraphSpacing
                    let _ = disclaimerApply(TextNodeWithEntities.Fisotedub(context: item.context, cache: item.context.animationCache, renderer: item.context.animationRenderer, placeholderColor: primaryTextColor.withMultipliedAlpha(0.4), attemptSynchronous: true))
                    let disclaimerFrame = CGRect(origin: CGPoint(x: backgroundFrame.origin.x + floor((backgroundSize.width - disclaimerLayout.size.width) / 2.0), y: contentOriginY), size: disclaimerLayout.size)
                    strongSelf.disclaimerTextNode.textNode.frame = disclaimerFrame
                    
                    if strongSelf.backgroundContent == nil, let backgroundContent = item.controllerInteraction.presentationContext.backgroundNode?.makeBubbleBackground(for: .free) {
                        backgroundContent.clipsToBounds = true
                        strongSelf.backgroundContent = backgroundContent
                        strongSelf.offsetContainer.insertSubnode(backgroundContent, at: 0)
                    }
                    
                    if let backgroundContent = strongSelf.backgroundContent {
                        backgroundContent.cornerRadius = item.presentationData.chatBubbleCorners.mainRadius
                        backgroundContent.frame = backgroundFrame
                    }
                }
            })
        }
    }
    
    override public func updateTrailingItemSpace(_ height: CGFloat, transition: Baseven) {
        self.trailingItemSpaceOffset = height.isLessThanOrEqualTo(0.0) ? 0.0 : -floorToScreenPixels(height / 2.0)
        transition.updateFrame(node: self.offsetContainer, frame: CGRect(origin: CGPoint(x: 0.0, y: self.trailingItemSpaceOffset), size: self.offsetContainer.bounds.size))
    }
    
    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5)
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.5, removeOnCompletion: false)
    }
    
    override public func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let result = super.point(inside: point, with: event)
        let extra = self.offsetContainer.frame.contains(point)
        return result || extra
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
