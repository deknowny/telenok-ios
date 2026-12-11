import Foundation
import CoreGraphics

/// The expanded stories row's grid: where each avatar's 60×77 item stands. A row that fits is centred with even
/// gaps; a row that does not scrolls from the leading inset.
public struct TlkStoryStripLayout: Equatable, Sendable {
    public static let itemSize = CGSize(width: 60.0, height: 77.0)
    public static let itemSpacing: CGFloat = 14.0
    /// The items' top inset in the row.
    public static let topInset: CGFloat = 16.0
    /// The row's side insets are the list's, less this.
    public static let sideInsetReduction: CGFloat = 4.0
    /// The widest gap a centred row gets.
    public static let maximumCenteredSpacing: CGFloat = 100.0

    /// How far an avatar's ring reaches past its item (radius 30.66 in a 60 pt item): where it starts to show at the
    /// edge.
    public static let ringOutset: CGFloat = 0.66
    /// A peek of the edge's avatar narrower than this is a sliver.
    public static let maximumSliverWidth: CGFloat = 4.0

    public let containerSize: CGSize
    public let leftInset: CGFloat
    public let rightInset: CGFloat
    public let itemCount: Int
    /// The gap between items when the row scrolls.
    public let itemSpacing: CGFloat
    public let contentSize: CGSize

    /// `listLeftInset` / `listRightInset`: the chat list's side insets.
    public init(containerSize: CGSize, listLeftInset: CGFloat, listRightInset: CGFloat, itemCount: Int) {
        self.init(containerSize: containerSize, leftInset: listLeftInset - TlkStoryStripLayout.sideInsetReduction, rightInset: listRightInset - TlkStoryStripLayout.sideInsetReduction, itemSize: TlkStoryStripLayout.itemSize, baseSpacing: TlkStoryStripLayout.itemSpacing, itemCount: itemCount)
    }

    public init(containerSize: CGSize, leftInset: CGFloat, rightInset: CGFloat, itemSize: CGSize, baseSpacing: CGFloat, itemCount: Int) {
        self.containerSize = containerSize
        self.leftInset = leftInset
        self.rightInset = rightInset
        self.itemCount = itemCount
        self.itemSize = itemSize

        // Whether the row scrolls is decided at the base spacing; a row that scrolls widens its spacing when only a
        // sliver of the avatar its edge cuts would show.
        var spacing = baseSpacing
        let baseContentWidth = leftInset + rightInset + CGFloat(itemCount) * itemSize.width + CGFloat(max(0, itemCount - 1)) * baseSpacing
        if itemCount > 1 && baseContentWidth >= containerSize.width {
            spacing = TlkStoryStripLayout.scrollingSpacing(containerWidth: containerSize.width, leadingInset: leftInset, itemWidth: itemSize.width, baseSpacing: baseSpacing, itemCount: itemCount)
        }
        self.itemSpacing = spacing
        self.contentSize = CGSize(width: leftInset + rightInset + CGFloat(itemCount) * itemSize.width + CGFloat(max(0, itemCount - 1)) * spacing, height: containerSize.height)
    }

    public let itemSize: CGSize

    /// The frame of the item at `index`.
    public func frame(at index: Int) -> CGRect {
        let top = TlkStoryStripLayout.topInset
        if self.itemCount <= 1 {
            return CGRect(origin: CGPoint(x: self.leftInset + floor((self.containerSize.width - self.leftInset - self.rightInset - self.itemSize.width) * 0.5), y: top), size: self.itemSize)
        } else if self.contentSize.width < self.containerSize.width {
            let usableWidth = self.containerSize.width - self.leftInset - self.rightInset
            let usableSpacingWidth = usableWidth - self.itemSize.width * CGFloat(self.itemCount)

            var spacing = floor(usableSpacingWidth / CGFloat(self.itemCount + 1))
            spacing = min(TlkStoryStripLayout.maximumCenteredSpacing, spacing)

            let contentWidth = self.itemSize.width * CGFloat(self.itemCount) + spacing * CGFloat(max(0, self.itemCount - 1))
            return CGRect(origin: CGPoint(x: floor((self.containerSize.width - contentWidth) * 0.5) + (self.itemSize.width + spacing) * CGFloat(index), y: top), size: self.itemSize)
        } else {
            return CGRect(origin: CGPoint(x: self.leftInset + (self.itemSize.width + self.itemSpacing) * CGFloat(index), y: top), size: self.itemSize)
        }
    }

    /// The spacing of a row whose content, at `baseSpacing`, is wider than `containerWidth`: the designed one, unless
    /// only a sliver of the avatar the edge cuts would show (iPhone Duo folded: five avatars fit exactly and the
    /// sixth's ring shows at the edge); then it grows until the avatar before it is cut at its centre.
    public static func scrollingSpacing(containerWidth: CGFloat, leadingInset: CGFloat, itemWidth: CGFloat, baseSpacing: CGFloat, itemCount: Int) -> CGFloat {
        let pitch = itemWidth + baseSpacing
        var cutIndex = 0
        while leadingInset + CGFloat(cutIndex) * pitch + itemWidth <= containerWidth {
            cutIndex += 1
        }
        if cutIndex < 2 || cutIndex >= itemCount {
            return baseSpacing
        }
        let visibleItemWidth = containerWidth - (leadingInset + CGFloat(cutIndex) * pitch)
        let peekWidth = visibleItemWidth + self.ringOutset
        if peekWidth <= 0.0 || peekWidth >= self.maximumSliverWidth {
            return baseSpacing
        }
        let previousVisibleWidth = visibleItemWidth + pitch
        return baseSpacing + floor((previousVisibleWidth - itemWidth * 0.5) / CGFloat(cutIndex - 1))
    }
}
