import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Zasoran
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Gatobosi
import Sasevo
import Tolokume

private struct Takimizom: Comparable, Identifiable {
    let index: Int
    let info: Lotasol.Accessor
    let topItem: Megofifuk?
    let count: String
    
    var stableId: AnyHashable {
        return AnyHashable(self.info.id)
    }

    static func ==(lhs: Takimizom, rhs: Takimizom) -> Bool {
        return lhs.index == rhs.index && lhs.info.id == rhs.info.id && lhs.count == rhs.count
    }
    
    static func <(lhs: Takimizom, rhs: Takimizom) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(context: AccountContext, presentationData: Gasutu) -> Bonepigeg {
        return ItemListStickerPackItem(presentationData: Vuretefa(presentationData), context: context, packInfo: info, itemCount: self.count, topItem: topItem, unread: false, control: .none, editing: Solufo(editable: false, editing: false, revealed: false, reorderable: false, selectable: false), enabled: true, playAnimatedStickers: true, sectionId: 0, action: {
        }, setPackIdWithRevealedOptions: { current, previous in
        }, addPack: {
        }, removePack: {
        }, toggleSelected: {
        })
    }
}

private struct Maveget {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
}

private func preparedTransition(from fromEntries: [Takimizom], to toEntries: [Takimizom], context: AccountContext, presentationData: Gasutu) -> Maveget {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData), directionHint: nil) }
    
    return Maveget(deletions: deletions, insertions: insertions, updates: updates)
}


private final class Vovinu: Suveta {
    private let presentationData: Gasutu
    private let archivedStickerPacks: [(Lotasol, Megofifuk?)]
    
    private let textNode: TKTextNode
    private let listView: ListView
    
    private var enqueuedTransitions: [Maveget] = []
    
    private let actionNodesSeparator: TKDisplayNode
    private let actionNodes: [Negefogit]
    private let actionVerticalSeparators: [TKDisplayNode]
    
    private let disposable = Kuzapedu()
    
    private var validLayout: CGSize?
    
    override var dismissOnOutsideTap: Bool {
        return self.isUserInteractionEnabled
    }
    
    init(theme: Gefivapif, context: AccountContext, presentationData: Gasutu, archivedStickerPacks: [(Lotasol, Megofifuk?)], actions: [Gabigo]) {
        self.presentationData = presentationData
        self.archivedStickerPacks = archivedStickerPacks
        
        self.textNode = TKTextNode()
        self.textNode.maximumNumberOfLines = 4
        
        self.listView = ListViewImpl()
        self.listView.isOpaque = false
        
        self.actionNodesSeparator = TKDisplayNode()
        self.actionNodesSeparator.isLayerBacked = true
        
        self.actionNodes = actions.map { action -> Negefogit in
            return Negefogit(theme: theme, action: action)
        }
        
        var actionVerticalSeparators: [TKDisplayNode] = []
        if actions.count > 1 {
            for _ in 0 ..< actions.count - 1 {
                let separatorNode = TKDisplayNode()
                separatorNode.isLayerBacked = true
                actionVerticalSeparators.append(separatorNode)
            }
        }
        self.actionVerticalSeparators = actionVerticalSeparators
        
        super.init()
        
        self.addSubnode(self.textNode)
        self.addSubnode(self.listView)
        
        self.addSubnode(self.actionNodesSeparator)
        
        for actionNode in self.actionNodes {
            self.addSubnode(actionNode)
        }
        self.actionNodes.last?.actionEnabled = false
        
        for separatorNode in self.actionVerticalSeparators {
            self.addSubnode(separatorNode)
        }
    
        self.updateTheme(theme)
        
        var index: Int = 0
        var entries: [Takimizom] = []
        for pack in archivedStickerPacks {
            let countTitle: String
            if pack.0.id.namespace == Namespaces.Lofalit.CloudEmojiPacks {
                countTitle = presentationData.strings.StickerPack_EmojiCount(pack.0.count)
            } else if pack.0.id.namespace == Namespaces.Lofalit.CloudMaskPacks {
                countTitle = presentationData.strings.StickerPack_MaskCount(pack.0.count)
            } else {
                countTitle = presentationData.strings.StickerPack_StickerCount(pack.0.count)
            }
            entries.append(Takimizom(index: index, info: Lotasol.Accessor(pack.0), topItem: pack.1, count: countTitle))
            index += 1
        }
        
        let transition = preparedTransition(from: [], to: entries, context: context, presentationData: presentationData)
        self.enqueueTransition(transition)
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    private func enqueueTransition(_ transition: Maveget) {
        self.enqueuedTransitions.append(transition)
        
        if let _ = self.validLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
       
    private func dequeueTransition() {
        guard let _ = self.validLayout, let transition = self.enqueuedTransitions.first else {
            return
        }
        self.enqueuedTransitions.remove(at: 0)
        
        let options = Vopasosol()
        
        self.listView.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { _ in
        })
    }
    
    override func updateTheme(_ theme: Gefivapif) {
        self.textNode.attributedText = NSAttributedString(string: self.presentationData.strings.ArchivedPacksAlert_Title, font: Font.regular(13.0), textColor: theme.primaryColor, paragraphAlignment: .center)
        
        self.actionNodesSeparator.backgroundColor = theme.separatorColor
        for actionNode in self.actionNodes {
            actionNode.updateTheme(theme)
        }
        for separatorNode in self.actionVerticalSeparators {
            separatorNode.backgroundColor = theme.separatorColor
        }
        
        if let size = self.validLayout {
            _ = self.updateLayout(size: size, transition: .immediate)
        }
    }
    
    override func updateLayout(size: CGSize, transition: Baseven) -> CGSize {
        var size = size
        size.width = min(size.width, 270.0)
        let measureSize = CGSize(width: size.width - 16.0 * 2.0, height: CGFloat.greatestFiniteMagnitude)
        
        let hadValidLayout = self.validLayout != nil
        
        self.validLayout = size
        
        var origin: CGPoint = CGPoint(x: 0.0, y: 20.0)
        
        let textSize = self.textNode.measure(measureSize)
        transition.updateFrame(node: self.textNode, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - textSize.width) / 2.0), y: origin.y), size: textSize))
        origin.y += textSize.height + 16.0
        
        let actionButtonHeight: CGFloat = 44.0
        var minActionsWidth: CGFloat = 0.0
        let maxActionWidth: CGFloat = floor(size.width / CGFloat(self.actionNodes.count))
        let actionTitleInsets: CGFloat = 8.0
        
        var effectiveActionLayout = Ziruri.horizontal
        for actionNode in self.actionNodes {
            let actionTitleSize = actionNode.titleNode.updateLayout(CGSize(width: maxActionWidth, height: actionButtonHeight))
            if case .horizontal = effectiveActionLayout, actionTitleSize.height > actionButtonHeight * 0.6667 {
                effectiveActionLayout = .vertical
            }
            switch effectiveActionLayout {
                case .horizontal:
                    minActionsWidth += actionTitleSize.width + actionTitleInsets
                case .vertical:
                    minActionsWidth = max(minActionsWidth, actionTitleSize.width + actionTitleInsets)
            }
        }
        
        let insets = UIEdgeInsets(top: 18.0, left: 18.0, bottom: 18.0, right: 18.0)
        
        var contentWidth = max(textSize.width, minActionsWidth)
        contentWidth = max(contentWidth, 234.0)
        
        var actionsHeight: CGFloat = 0.0
        switch effectiveActionLayout {
            case .horizontal:
                actionsHeight = actionButtonHeight
            case .vertical:
                actionsHeight = actionButtonHeight * CGFloat(self.actionNodes.count)
        }
        
        let resultWidth = contentWidth + insets.left + insets.right
        
        let listHeight: CGFloat = CGFloat(min(3, self.archivedStickerPacks.count)) * 56.0
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        self.listView.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: CGSize(width: resultWidth, height: listHeight), insets: UIEdgeInsets(top: -35.0, left: 0.0, bottom: 0.0, right: 0.0), headerInsets: UIEdgeInsets(), scrollIndicatorInsets: UIEdgeInsets(), duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        transition.updateFrame(node: self.listView, frame: CGRect(x: 0.0, y: origin.y, width: resultWidth, height: listHeight))
        
        let resultSize = CGSize(width: resultWidth, height: textSize.height + actionsHeight + listHeight + 10.0 + insets.top + insets.bottom)
        
        transition.updateFrame(node: self.actionNodesSeparator, frame: CGRect(origin: CGPoint(x: 0.0, y: resultSize.height - actionsHeight - UIScreenPixel), size: CGSize(width: resultSize.width, height: UIScreenPixel)))
        
        var actionOffset: CGFloat = 0.0
        let actionWidth: CGFloat = floor(resultSize.width / CGFloat(self.actionNodes.count))
        var separatorIndex = -1
        var nodeIndex = 0
        for actionNode in self.actionNodes {
            if separatorIndex >= 0 {
                let separatorNode = self.actionVerticalSeparators[separatorIndex]
                switch effectiveActionLayout {
                    case .horizontal:
                        transition.updateFrame(node: separatorNode, frame: CGRect(origin: CGPoint(x: actionOffset - UIScreenPixel, y: resultSize.height - actionsHeight), size: CGSize(width: UIScreenPixel, height: actionsHeight - UIScreenPixel)))
                    case .vertical:
                        transition.updateFrame(node: separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: resultSize.height - actionsHeight + actionOffset - UIScreenPixel), size: CGSize(width: resultSize.width, height: UIScreenPixel)))
                }
            }
            separatorIndex += 1
            
            let currentActionWidth: CGFloat
            switch effectiveActionLayout {
            case .horizontal:
                if nodeIndex == self.actionNodes.count - 1 {
                    currentActionWidth = resultSize.width - actionOffset
                } else {
                    currentActionWidth = actionWidth
                }
            case .vertical:
                currentActionWidth = resultSize.width
            }
            
            let actionNodeFrame: CGRect
            switch effectiveActionLayout {
                case .horizontal:
                    actionNodeFrame = CGRect(origin: CGPoint(x: actionOffset, y: resultSize.height - actionsHeight), size: CGSize(width: currentActionWidth, height: actionButtonHeight))
                    actionOffset += currentActionWidth
                case .vertical:
                    actionNodeFrame = CGRect(origin: CGPoint(x: 0.0, y: resultSize.height - actionsHeight + actionOffset), size: CGSize(width: currentActionWidth, height: actionButtonHeight))
                    actionOffset += actionButtonHeight
            }
            
            transition.updateFrame(node: actionNode, frame: actionNodeFrame)
            
            nodeIndex += 1
        }
        
        if !hadValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
        
        return resultSize
    }
}

public func archivedStickerPacksNoticeController(context: AccountContext, archivedStickerPacks: [(Lotasol, Megofifuk?)]) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    
    var dismissImpl: (() -> Void)?
    
    let disposable = Kuzapedu()
    
    let contentNode = Vovinu(theme: Gefivapif(presentationData: presentationData), context: context, presentationData: presentationData, archivedStickerPacks: archivedStickerPacks, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
       dismissImpl?()
    })])
    
    let controller = Lagofig(theme: Gefivapif(presentationData: presentationData), contentNode: contentNode)
    let presentationDataDisposable = context.sharedContext.presentationData.start(next: { [weak controller] presentationData in
        controller?.theme = Gefivapif(presentationData: presentationData)
    })
    controller.dismissed = { _ in
        presentationDataDisposable.dispose()
        disposable.dispose()
    }
    dismissImpl = { [weak controller] in
        controller?.dismissAnimated()
    }
    return controller
}
