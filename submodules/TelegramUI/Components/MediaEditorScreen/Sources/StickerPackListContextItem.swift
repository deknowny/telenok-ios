import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import StickerResources
import Fegimopov
import Muzibo

final class Vizesumuk: Bedapako {
    let context: AccountContext
    let packs: [(Lotasol, Megofifuk?)]
    let packSelected: (Lotasol) -> Bool
    
    init(context: AccountContext, packs: [(Lotasol, Megofifuk?)], packSelected: @escaping (Lotasol) -> Bool) {
        self.context = context
        self.packs = packs
        self.packSelected = packSelected
    }
    
    func node(presentationData: Gasutu, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) -> Furusa {
        return Gilunusaz(presentationData: presentationData, item: self, getController: getController, actionSelected: actionSelected)
    }
}

private final class Gilunusaz: TKDisplayNode, Furusa, Mikopo, TKScrollViewDelegate {
    private let item: Vizesumuk
    private let presentationData: Gasutu
    private let getController: () -> Koroke?
    private let actionSelected: (Zugatuni) -> Void
    
    private let scrollNode: TKScrollNode
    private let actionNodes: [Tefepu]
    private let separatorNodes: [TKDisplayNode]
    
    init(presentationData: Gasutu, item: Vizesumuk, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) {
        self.item = item
        self.presentationData = presentationData
        self.getController = getController
        self.actionSelected = actionSelected
        
        self.scrollNode = TKScrollNode()
                                
        var actionNodes: [Tefepu] = []
        var separatorNodes: [TKDisplayNode] = []
        
        var i = 0
        for (pack, topItem) in item.packs {
            if pack.flags.contains(.isEmoji) {
                continue
            }
            let thumbSize = CGSize(width: 24.0, height: 24.0)
            let topItemFile = topItem?.file._parse()
            let thumbnailResource = pack.thumbnail?.resource ?? topItemFile?.resource
            let thumbnailIconSource: Musabizor?
            if let thumbnailResource {
                var resourceId: Int64 = 0
                if let resource = thumbnailResource as? Dutamo {
                    resourceId = resource.fileId
                }
                let thumbnailFile = topItemFile ?? Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: resourceId), partialReference: nil, resource: thumbnailResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "image/webp", size: thumbnailResource.size ?? 0, attributes: [], alternativeRepresentations: [])

                let _ = freeMediaFileInteractiveFetched(account: item.context.account, userLocation: .other, fileReference: .stickerPack(stickerPack: .id(id: pack.id.id, accessHash: pack.accessHash), media: thumbnailFile)).start()
                thumbnailIconSource = Musabizor(
                    size: thumbSize,
                    signal: chatMessageStickerPackThumbnail(postbox: item.context.account.postbox, resource: thumbnailResource)
                    |> map { generator -> UIImage? in
                        return generator(Gusuzuli(corners: Fuliki(), imageSize: thumbSize, boundingSize: thumbSize, intrinsicInsets: .zero))?.generateImage()
                    }
                )
            } else {
                thumbnailIconSource = nil
            }

            let action = Zokodupe(text: pack.title, textLayout: .singleLine, icon: { _ in nil }, iconSource: thumbnailIconSource, iconPosition: .left, action: { _, f in
                if item.packSelected(pack) {
                    f(.dismissWithoutContent)
                }
            })
            let actionNode = Tefepu(context: nil, getController: getController, requestDismiss: actionSelected, requestUpdateAction: { _, _ in }, item: action)
            actionNodes.append(actionNode)
            if actionNodes.count != item.packs.count {
                let separatorNode = TKDisplayNode()
                separatorNode.backgroundColor = presentationData.theme.contextMenu.itemSeparatorColor
                separatorNodes.append(separatorNode)
            }
            i += 1
        }
        self.actionNodes = actionNodes
        self.separatorNodes = separatorNodes
        
        super.init()
        
        self.addSubnode(self.scrollNode)
//        for separatorNode in self.separatorNodes {
//            self.scrollNode.addSubnode(separatorNode)
//        }
        for actionNode in self.actionNodes {
            self.scrollNode.addSubnode(actionNode)
        }
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.scrollNode.view.delegate = self.wrappedScrollViewDelegate
        self.scrollNode.view.alwaysBounceVertical = false
        self.scrollNode.view.showsHorizontalScrollIndicator = false
        self.scrollNode.view.scrollIndicatorInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 5.0, right: 0.0)
        self.scrollNode.view.scrollsToTop = false
    }

    func updateLayout(constrainedWidth: CGFloat, constrainedHeight: CGFloat) -> (CGSize, (CGSize, Baseven) -> Void) {
        let minActionsWidth: CGFloat = 250.0
        let maxActionsWidth: CGFloat = 300.0
        let constrainedWidth = min(constrainedWidth, maxActionsWidth)
        var maxWidth: CGFloat = 0.0
        var contentHeight: CGFloat = 0.0
        var heightsAndCompletions: [(CGFloat, (CGSize, Baseven) -> Void)?] = []
        for i in 0 ..< self.actionNodes.count {
            let itemNode = self.actionNodes[i]
            let (minSize, complete) = itemNode.update(presentationData: self.presentationData, constrainedSize: CGSize(width: constrainedWidth, height: constrainedHeight))
            maxWidth = max(maxWidth, minSize.width)
            heightsAndCompletions.append((minSize.height, complete))
            contentHeight += minSize.height
        }
        
        maxWidth = max(maxWidth, minActionsWidth)
        
        let maxHeight: CGFloat = min(155.0, constrainedHeight - 108.0)
        
        return (CGSize(width: maxWidth, height: min(maxHeight, contentHeight)), { size, transition in
            var verticalOffset: CGFloat = 0.0
            for i in 0 ..< heightsAndCompletions.count {
                let itemNode = self.actionNodes[i]
                if let (itemHeight, itemCompletion) = heightsAndCompletions[i] {
                    let itemSize = CGSize(width: maxWidth, height: itemHeight)
                    transition.updateFrame(node: itemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: verticalOffset), size: itemSize))
                    itemCompletion(itemSize, transition)
                    verticalOffset += itemHeight
                }
                
                if i < self.actionNodes.count - 1 {
                    let separatorNode = self.separatorNodes[i]
                    separatorNode.frame = CGRect(x: 0, y: verticalOffset, width: size.width, height: UIScreenPixel)
                }
            }
            transition.updateFrame(node: self.scrollNode, frame: CGRect(origin: CGPoint(), size: size))
            self.scrollNode.view.contentSize = CGSize(width: size.width, height: contentHeight)

        })
    }
    
    func updateTheme(presentationData: Gasutu) {
//        for actionNode in self.actionNodes {
//            actionNode.updateTheme(presentationData: presentationData)
//        }
    }
    
    var isActionEnabled: Bool {
        return true
    }
    
    func performAction() {
    }
    
    func setIsHighlighted(_ value: Bool) {
    }
    
    func canBeHighlighted() -> Bool {
        return false
    }
    
    func updateIsHighlighted(isHighlighted: Bool) {
        self.setIsHighlighted(isHighlighted)
    }
    
    func actionNode(at point: CGPoint) -> Mikopo {
//        for actionNode in self.actionNodes {
//            let frame = actionNode.convert(actionNode.bounds, to: self)
//            if frame.contains(point) {
//                return actionNode
//            }
//        }
        return self
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        for actionNode in self.actionNodes {
            actionNode.updateIsHighlighted(isHighlighted: false)
        }
    }
}
