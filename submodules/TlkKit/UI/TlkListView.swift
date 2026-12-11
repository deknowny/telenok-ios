import UIKit
import TlkKit

/// The collection view layout over a laid out list: every frame comes from `TlkListLayout`; nothing is measured
/// here.
@MainActor
final class TlkListCollectionLayout: UICollectionViewLayout {
    var list: TlkListLayout?

    override var collectionViewContentSize: CGSize {
        guard let list = self.list else {
            return .zero
        }
        return CGSize(width: list.frame.width, height: list.contentHeight)
    }

    private func attributes(_ row: TlkRowGeometry, index: Int) -> UICollectionViewLayoutAttributes {
        let attributes = UICollectionViewLayoutAttributes(forCellWith: IndexPath(item: row.path.row, section: row.path.section))
        attributes.frame = row.frame
        // Later rows over earlier ones: a pressed row's highlight covers the separator above it.
        attributes.zIndex = index
        return attributes
    }

    private func attributes(_ block: TlkTextBlockGeometry) -> UICollectionViewLayoutAttributes {
        let kind = block.kind == .header ? TlkTextBlockView.headerKind : TlkTextBlockView.footerKind
        let attributes = UICollectionViewLayoutAttributes(forSupplementaryViewOfKind: kind, with: IndexPath(item: 0, section: block.section))
        attributes.frame = block.frame
        return attributes
    }

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let list = self.list else {
            return []
        }
        var result: [UICollectionViewLayoutAttributes] = []
        for (index, row) in list.rows.enumerated() where row.frame.insetBy(dx: 0.0, dy: -1.0).intersects(rect) {
            result.append(self.attributes(row, index: index))
        }
        for block in list.texts where block.frame.intersects(rect) {
            result.append(self.attributes(block))
        }
        return result
    }

    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard let list = self.list else {
            return nil
        }
        let path = TlkRowPath(section: indexPath.section, row: indexPath.item)
        guard let index = list.rows.firstIndex(where: { $0.path == path }) else {
            return nil
        }
        return self.attributes(list.rows[index], index: index)
    }

    override func layoutAttributesForSupplementaryView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard let list = self.list else {
            return nil
        }
        let kind: TlkTextBlockGeometry.Lebuvome = elementKind == TlkTextBlockView.headerKind ? .header : .footer
        guard let block = list.texts.first(where: { $0.kind == kind && $0.section == indexPath.section }) else {
            return nil
        }
        return self.attributes(block)
    }

    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return false
    }
}

/// A grouped list ("blocks") that looks and behaves like the old item list screens: the rows, section titles and
/// notes of `sections`, laid out by `TlkListGeometry`, in the colours of `palette`.
@MainActor
public final class TlkListView: UIView, UICollectionViewDataSource, UICollectionViewDelegate {
    public private(set) var sections: [TlkListSection] = []
    /// Icons by the names rows use.
    public var images: [String: UIImage] = [:] {
        didSet {
            self.relayout(reload: true)
        }
    }
    /// The disclosure arrow (the app's, tinted by the theme).
    public var arrowImage: UIImage? {
        didSet {
            self.relayout(reload: true)
        }
    }
    /// A row was pressed.
    public var onSelect: ((TlkListRow) -> Void)?
    /// The rows' look; most old screens are `glass` now.
    public var style: TlkListStyle = .glass {
        didSet {
            if oldValue != self.style {
                self.relayout(reload: true)
            }
        }
    }

    /// The bars over and under the list: the content starts under the top one and scrolls under both.
    public var contentInsets: UIEdgeInsets = .zero {
        didSet {
            if oldValue != self.contentInsets {
                self.updateInsets()
            }
        }
    }

    public var scrollView: UIScrollView {
        return self.collectionView
    }

    private let collectionLayout: TlkListCollectionLayout
    private let collectionView: UICollectionView
    private var palette: TlkPalette
    private var measurer: TlkTextMeasurer
    private var list: TlkListLayout?

    public override init(frame: CGRect) {
        let collectionLayout = TlkListCollectionLayout()
        self.collectionLayout = collectionLayout
        self.collectionView = UICollectionView(frame: CGRect(origin: .zero, size: frame.size), collectionViewLayout: collectionLayout)
        self.palette = TlkPalette(list: TlkListPalette(blocksBackground: .white, plainBackground: .white, itemBlocksBackground: .white, itemHighlight: .white, itemBlocksSeparator: .black, itemPlainSeparator: .black, primaryText: .black, secondaryText: .black, disabledText: .black, accentText: .black, destructiveText: .black, disclosureArrow: .black, sectionHeaderText: .black, freeText: .black), typography: .standard, isDark: false)
        self.measurer = TlkFonts.measurer(.standard)
        super.init(frame: frame)
        self.collectionView.register(TlkRowCell.self, forCellWithReuseIdentifier: TlkRowCell.reuseIdentifier)
        self.collectionView.register(TlkTextBlockView.self, forSupplementaryViewOfKind: TlkTextBlockView.headerKind, withReuseIdentifier: TlkTextBlockView.reuseIdentifier)
        self.collectionView.register(TlkTextBlockView.self, forSupplementaryViewOfKind: TlkTextBlockView.footerKind, withReuseIdentifier: TlkTextBlockView.reuseIdentifier)
        self.collectionView.dataSource = self
        self.collectionView.delegate = self
        self.collectionView.alwaysBounceVertical = true
        self.collectionView.contentInsetAdjustmentBehavior = .never
        self.collectionView.showsHorizontalScrollIndicator = false
        self.addSubview(self.collectionView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// New content. Rows with the same ids in the same places are refilled in place; anything else lays the list
    /// out again.
    public func update(sections: [TlkListSection]) {
        let change = TlkListChange.between(self.sections, sections)
        self.sections = sections
        switch change {
        case .none:
            break
        case let .rows(paths):
            self.relayout(reload: false)
            for path in paths {
                self.refill(path)
            }
        case .structure:
            self.relayout(reload: true)
        }
    }

    public func update(palette: TlkPalette) {
        if palette == self.palette {
            return
        }
        self.palette = palette
        self.measurer = TlkFonts.measurer(palette.typography)
        self.collectionView.backgroundColor = palette.list.blocksBackground.uiColor
        self.collectionView.indicatorStyle = palette.isDark ? .white : .black
        self.relayout(reload: true)
    }

    public func scrollToTop(animated: Bool) {
        self.collectionView.setContentOffset(CGPoint(x: 0.0, y: -self.collectionView.contentInset.top), animated: animated)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        if self.collectionView.frame != self.bounds {
            self.collectionView.frame = self.bounds
            self.relayout(reload: true)
        }
    }

    private func updateInsets() {
        let top = self.collectionView.contentInset.top
        let offset = self.collectionView.contentOffset.y
        self.collectionView.contentInset = UIEdgeInsets(top: self.contentInsets.top, left: 0.0, bottom: self.contentInsets.bottom, right: 0.0)
        self.collectionView.verticalScrollIndicatorInsets = UIEdgeInsets(top: self.contentInsets.top, left: 0.0, bottom: self.contentInsets.bottom, right: 0.0)
        // Stay at the top when the top bar changes height.
        if offset <= -top + 0.5 {
            self.collectionView.contentOffset = CGPoint(x: 0.0, y: -self.contentInsets.top)
        }
        self.relayout(reload: false)
    }

    private func relayout(reload: Bool) {
        let width = self.bounds.width
        guard width > 0.0 else {
            return
        }
        var art = TlkListArtSizes.standard
        if let arrow = self.arrowImage {
            art.arrow = arrow.size
        }
        for (name, image) in self.images {
            art.icons[name] = image.size
        }
        let frame = TlkListFrame(width: width, safeLeft: self.contentInsets.left, safeRight: self.contentInsets.right, pixel: tlkScreenPixel)
        let list = TlkListGeometry.layout(self.sections, style: self.style, frame: frame, measure: self.measurer, art: art)
        let changed = list != self.list
        self.list = list
        self.collectionLayout.list = list
        if reload {
            self.collectionView.reloadData()
        } else if changed {
            self.collectionLayout.invalidateLayout()
            for path in self.collectionView.indexPathsForVisibleItems {
                self.refill(TlkRowPath(section: path.section, row: path.item))
            }
        }
    }

    private func refill(_ path: TlkRowPath) {
        guard let cell = self.collectionView.cellForItem(at: IndexPath(item: path.row, section: path.section)) as? TlkRowCell else {
            return
        }
        self.configure(cell, path: path)
    }

    private func configure(_ cell: TlkRowCell, path: TlkRowPath) {
        guard let row = self.sections.row(at: path), let geometry = self.list?.row(path) else {
            return
        }
        let icon = row.icon.flatMap { self.images[$0] }
        cell.apply(row: row, geometry: geometry, cornerRadius: self.list?.cornerRadius ?? TlkListGeometry.cornerRadius(self.style), palette: self.palette.list, measurer: self.measurer, icon: icon, arrow: self.arrowImage)
    }

    // MARK: UICollectionViewDataSource

    public func numberOfSections(in collectionView: UICollectionView) -> Int {
        return self.sections.count
    }

    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.sections[section].rows.count
    }

    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: TlkRowCell.reuseIdentifier, for: indexPath)
        if let cell = cell as? TlkRowCell {
            self.configure(cell, path: TlkRowPath(section: indexPath.section, row: indexPath.item))
        }
        return cell
    }

    public func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let view = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: TlkTextBlockView.reuseIdentifier, for: indexPath)
        let blockKind: TlkTextBlockGeometry.Lebuvome = kind == TlkTextBlockView.headerKind ? .header : .footer
        if let view = view as? TlkTextBlockView, let block = self.list?.texts.first(where: { $0.kind == blockKind && $0.section == indexPath.section }) {
            view.apply(block, palette: self.palette.list, measurer: self.measurer)
        }
        return view
    }

    // MARK: UICollectionViewDelegate

    public func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
        return self.sections.row(at: TlkRowPath(section: indexPath.section, row: indexPath.item))?.isSelectable ?? false
    }

    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let row = self.sections.row(at: TlkRowPath(section: indexPath.section, row: indexPath.item)) else {
            return
        }
        self.onSelect?(row)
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
