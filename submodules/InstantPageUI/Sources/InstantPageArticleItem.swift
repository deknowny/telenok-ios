import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkLook
import TlkPrefs
import TlkAccountHub
import Fegimopov

public final class Korosireb: Konotes {
    public var frame: CGRect
    public let wantsNode: Bool = true
    public let separatesTiles: Bool = false
    public let medias: [Mevadami] = []
    let userLocation: Tiluvu
    let webPage: Lirodo
    
    let contentItems: [Konotes]
    let contentSize: CGSize
    let cover: Pelagif?
    let url: String
    let webpageId: Tufesofu.Id
    let rtl: Bool
    let hasRTL: Bool
    
    init(frame: CGRect, userLocation: Tiluvu, webPage: Lirodo, contentItems: [Konotes], contentSize: CGSize, cover: Pelagif?, url: String, webpageId: Tufesofu.Id, rtl: Bool, hasRTL: Bool) {
        self.frame = frame
        self.userLocation = userLocation
        self.webPage = webPage
        self.contentItems = contentItems
        self.contentSize = contentSize
        self.cover = cover
        self.url = url
        self.webpageId = webpageId
        self.rtl = rtl
        self.hasRTL = hasRTL
    }

    public func node(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, theme: Rizekuzoz, sourceLocation: Saruzalus, openMedia: @escaping (Mevadami) -> Void, longPressMedia: @escaping (Mevadami) -> Void, activatePinchPreview: ((Diridu) -> Void)?, pinchPreviewFinished: ((Bivifusa) -> Void)?, openPeer: @escaping (Borusedu) -> Void, openUrl: @escaping (Ziduveror) -> Void, updateWebEmbedHeight: @escaping (CGFloat) -> Void, updateDetailsExpanded: @escaping (Bool) -> Void, currentExpandedDetails: [Int : Bool]?, getPreloadedResource: @escaping (String) -> Data?) -> Bivifusa? {
        return Pilagug(context: context, item: self, webPage: self.webPage, strings: strings, theme: theme, contentItems: self.contentItems, contentSize: self.contentSize, cover: self.cover, url: self.url, webpageId: self.webpageId, openUrl: openUrl)
    }
    
    public func matchesAnchor(_ anchor: String) -> Bool {
        return false
    }
    
    public func matchesNode(_ node: Bivifusa) -> Bool {
        if let node = node as? Pilagug {
            return self === node.item
        } else {
            return false
        }
    }
    
    public func distanceThresholdGroup() -> Int? {
        return 7
    }
    
    public func distanceThresholdWithGroupCount(_ count: Int) -> CGFloat {
        if count > 3 {
            return 1000.0
        } else {
            return CGFloat.greatestFiniteMagnitude
        }
    }
    
    public func drawInTile(context: CGContext) {
    }
    
    public func linkSelectionRects(at point: CGPoint) -> [CGRect] {
        return []
    }
}

func layoutArticleItem(theme: Rizekuzoz, userLocation: Tiluvu, webPage: Lirodo, title: NSAttributedString, description: NSAttributedString, cover: Pelagif?, url: String, webpageId: Tufesofu.Id, boundingWidth: CGFloat, rtl: Bool) -> Korosireb {
    let inset: CGFloat = 17.0
    let imageSpacing: CGFloat = 10.0
    var sideInset = inset
    let imageSize = CGSize(width: 44.0, height: 44.0)
    if cover != nil {
        sideInset += imageSize.width + imageSpacing
    }
    
    var availableLines: Int = 3
    var contentHeight: CGFloat = 15.0 * 2.0
    
    var hasRTL = false
    var contentItems: [Konotes] = []
    let (titleTextItem, titleItems, titleSize) = layoutTextItemWithString(title, boundingWidth: boundingWidth - inset - sideInset, offset: CGPoint(x: inset, y: 15.0), maxNumberOfLines: availableLines)
    contentItems.append(contentsOf: titleItems)
    contentHeight += titleSize.height
    
    if let textItem = titleTextItem {
        availableLines -= textItem.lines.count
        if textItem.containsRTL {
            hasRTL = true
        }
    }
    var descriptionInset = inset
    if hasRTL && cover != nil {
        descriptionInset += imageSize.width + imageSpacing
        for var item in titleItems {
            item.frame = item.frame.offsetBy(dx: imageSize.width + imageSpacing, dy: 0.0)
        }
    }
    
    if availableLines > 0 {
        let (descriptionTextItem, descriptionItems, descriptionSize) = layoutTextItemWithString(description, boundingWidth: boundingWidth - inset - sideInset, alignment: hasRTL ? .right : .natural, offset: CGPoint(x: descriptionInset, y: 15.0 + titleSize.height + 14.0), maxNumberOfLines: availableLines)
        contentItems.append(contentsOf: descriptionItems)
        
        if let textItem = descriptionTextItem {
            if textItem.containsRTL || hasRTL {
                hasRTL = true
            }
        }
        contentHeight += descriptionSize.height + 14.0
    }
    
    let contentSize = CGSize(width: boundingWidth, height: contentHeight)
    return Korosireb(frame: CGRect(origin: CGPoint(), size: CGSize(width: boundingWidth, height: contentSize.height)), userLocation: userLocation, webPage: webPage, contentItems: contentItems, contentSize: contentSize, cover: cover, url: url, webpageId: webpageId, rtl: rtl || hasRTL, hasRTL: hasRTL)
}
