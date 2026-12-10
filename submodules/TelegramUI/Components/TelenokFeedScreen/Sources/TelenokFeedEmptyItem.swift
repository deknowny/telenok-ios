import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook

/// The empty feed (lead 01.12, owner: «делай как лучше»): one short line, «Подпишитесь на каналы — их посты появятся
/// здесь», in the accent colour; a tap on it opens the global search on its channels tab. No button, no more words.
/// It is a row of the list (TelenokFeedContent.hasEmptyRow), as tall as the free space, so the list has something to
/// pull and pull to refresh works on an empty feed too.
final class TelenokFeedEmptyItem: Bonepigeg {
    let presentationData: Gasutu
    let action: () -> Void
    let selectable: Bool = false

    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    init(presentationData: Gasutu, action: @escaping () -> Void) {
        self.presentationData = presentationData
        self.action = action
    }

    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        Tafomefe.mainQueue().async {
            let node = TelenokFeedEmptyItemNode()
            let height = node.update(item: self, params: params)
            node.contentSize = CGSize(width: params.width, height: height)
            node.insets = UIEdgeInsets()
            completion(node, {
                return (nil, { _ in })
            })
        }
    }

    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            guard let nodeValue = node() as? TelenokFeedEmptyItemNode else {
                return
            }
            let height = nodeValue.update(item: self, params: params)
            completion(Puzaduba(contentSize: CGSize(width: params.width, height: height), insets: UIEdgeInsets()), { _ in
            })
        }
    }
}

final class TelenokFeedEmptyItemNode: ListViewItemNode {
    private let textNode = Gisesamo()
    private let buttonNode = Zesobaz()
    private var item: TelenokFeedEmptyItem?

    init() {
        super.init(layerBacked: false, rotated: false)
        self.textNode.displaysAsynchronously = false
        self.textNode.maximumNumberOfLines = 0
        self.textNode.textAlignment = .center
        self.textNode.isUserInteractionEnabled = false
        self.addSubnode(self.textNode)
        self.addSubnode(self.buttonNode)
        self.buttonNode.addTarget(self, action: #selector(self.pressed), forControlEvents: .touchUpInside)
        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.textNode.layer.removeAnimation(forKey: "opacity")
                self.textNode.alpha = 0.4
            } else {
                self.textNode.alpha = 1.0
                self.textNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
            }
        }
    }

    @objc private func pressed() {
        self.item?.action()
    }

    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        super.animateInsertion(currentTimestamp, duration: duration, options: options)
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.6)
    }

    /// The line in the middle of the free space a little over its centre, as the feed's empty state stood before;
    /// returns the row's height: the free space itself.
    func update(item: TelenokFeedEmptyItem, params: Zivokos) -> CGFloat {
        self.item = item
        let theme = item.presentationData.theme
        self.textNode.attributedText = NSAttributedString(string: item.presentationData.strings.Telenok_Feed_EmptyText, font: Font.regular(15.0), textColor: theme.list.itemAccentColor)
        let width = params.width - params.leftInset - params.rightInset
        let textSize = self.textNode.updateLayout(CGSize(width: max(1.0, min(320.0, width - 64.0)), height: 300.0))
        let height = max(textSize.height + 40.0, floor(params.availableHeight))
        let textFrame = CGRect(x: params.leftInset + floor((width - textSize.width) / 2.0), y: floor((height - textSize.height) * 0.42), width: textSize.width, height: textSize.height)
        self.textNode.frame = textFrame
        self.buttonNode.frame = textFrame.insetBy(dx: -16.0, dy: -12.0)
        self.buttonNode.accessibilityLabel = item.presentationData.strings.Telenok_Feed_EmptyText
        self.buttonNode.accessibilityTraits = .button
        return height
    }
}
