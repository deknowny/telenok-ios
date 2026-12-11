import UIKit
import TlkKit

/// A rounded-or-square background piece of a block: the corners the geometry asks for, the same path the old corner
/// masks were cut with (UIBezierPath rounded rect, 11 pt).
@MainActor
final class TlkBlockShapeView: UIView {
    private var corners: TlkCorners = []
    private var shapeSize: CGSize = .zero
    private var radius: CGFloat = 0.0
    private let shape = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(frame: CGRect, corners: TlkCorners, radius: CGFloat) {
        self.frame = frame
        if corners == self.corners && frame.size == self.shapeSize && radius == self.radius {
            return
        }
        self.corners = corners
        self.shapeSize = frame.size
        self.radius = radius
        if corners.isEmpty {
            self.layer.mask = nil
            return
        }
        var rectCorners: UIRectCorner = []
        if corners.contains(.top) {
            rectCorners.insert(.topLeft)
            rectCorners.insert(.topRight)
        }
        if corners.contains(.bottom) {
            rectCorners.insert(.bottomLeft)
            rectCorners.insert(.bottomRight)
        }
        self.shape.frame = CGRect(origin: .zero, size: frame.size)
        self.shape.path = UIBezierPath(roundedRect: CGRect(origin: .zero, size: frame.size), byRoundingCorners: rectCorners, cornerRadii: CGSize(width: radius, height: radius)).cgPath
        self.layer.mask = self.shape
    }
}

/// A list row: background, pressed background, separators, icon, title, value and arrow, placed by
/// `TlkRowGeometry`. Reused by the list.
@MainActor
public final class TlkRowCell: UICollectionViewCell {
    static let reuseIdentifier = "TlkRowCell"

    private let blockBackground = TlkBlockShapeView()
    private let highlight = TlkBlockShapeView()
    private let separator = UIView()
    private let topSeparator = UIView()
    private let iconView = UIImageView()
    private let titleView = TlkTextLineView()
    private let valueView = TlkTextLineView()
    private var detailViews: [TlkTextLineView] = []
    private let arrowView = UIImageView()
    private var selectable = true

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.clipsToBounds = false
        self.contentView.clipsToBounds = false
        self.backgroundView = nil
        self.backgroundColor = nil
        self.contentView.addSubview(self.blockBackground)
        self.contentView.addSubview(self.separator)
        self.contentView.addSubview(self.topSeparator)
        self.contentView.addSubview(self.highlight)
        self.contentView.addSubview(self.iconView)
        self.contentView.addSubview(self.titleView)
        self.contentView.addSubview(self.valueView)
        self.contentView.addSubview(self.arrowView)
        self.highlight.alpha = 0.0
        self.isAccessibilityElement = true
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func apply(row: TlkListRow, geometry: TlkRowGeometry, cornerRadius: CGFloat, palette: TlkListPalette, measurer: TlkTextMeasurer, icon: UIImage?, arrow: UIImage?) {
        self.selectable = row.isSelectable
        self.blockBackground.update(frame: geometry.background, corners: geometry.corners, radius: cornerRadius)
        self.blockBackground.backgroundColor = palette.itemBlocksBackground.uiColor
        self.highlight.update(frame: geometry.highlight, corners: geometry.corners, radius: cornerRadius)
        self.highlight.backgroundColor = palette.itemHighlight.uiColor

        if let frame = geometry.separator {
            self.separator.isHidden = false
            self.separator.frame = frame
            self.separator.backgroundColor = palette.itemBlocksSeparator.uiColor
        } else {
            self.separator.isHidden = true
        }
        if let frame = geometry.topSeparator {
            self.topSeparator.isHidden = false
            self.topSeparator.frame = frame
            self.topSeparator.backgroundColor = palette.itemBlocksSeparator.uiColor
        } else {
            self.topSeparator.isHidden = true
        }

        if let frame = geometry.icon, let icon {
            self.iconView.isHidden = false
            self.iconView.image = icon
            self.iconView.frame = frame
        } else {
            self.iconView.isHidden = true
            self.iconView.image = nil
        }

        self.titleView.frame = geometry.title.frame
        self.titleView.update(geometry.title, color: palette.text(row.tone), measurer: measurer)

        if let value = geometry.value {
            self.valueView.isHidden = false
            self.valueView.frame = value.frame
            self.valueView.update(value, color: palette.secondaryText, measurer: measurer)
        } else {
            self.valueView.isHidden = true
        }

        while self.detailViews.count < geometry.detail.count {
            let view = TlkTextLineView()
            self.contentView.addSubview(view)
            self.detailViews.append(view)
        }
        for index in self.detailViews.indices {
            let view = self.detailViews[index]
            if index < geometry.detail.count {
                let box = geometry.detail[index]
                view.isHidden = false
                view.frame = box.frame
                view.update(box, color: palette.secondaryText, measurer: measurer)
            } else {
                view.isHidden = true
            }
        }

        if let frame = geometry.arrow, let arrow {
            self.arrowView.isHidden = false
            self.arrowView.image = arrow
            self.arrowView.frame = frame
        } else {
            self.arrowView.isHidden = true
            self.arrowView.image = nil
        }

        self.accessibilityLabel = row.title
        self.accessibilityValue = row.value ?? row.detail
        self.accessibilityTraits = row.isSelectable ? [.button] : [.staticText]
    }

    public override var isHighlighted: Bool {
        didSet {
            self.updateHighlight(animated: true)
        }
    }

    /// Pressed: the highlight at once; released: it fades out over 0.4 s, as the old rows do.
    private func updateHighlight(animated: Bool) {
        let on = self.isHighlighted && self.selectable
        self.highlight.layer.removeAllAnimations()
        if on {
            self.highlight.alpha = 1.0
        } else if animated && self.highlight.alpha > 0.0 {
            let highlight = self.highlight
            UIView.animate(withDuration: 0.4, delay: 0.0, options: [.beginFromCurrentState, .allowUserInteraction], animations: {
                MainActor.assumeIsolated {
                    highlight.alpha = 0.0
                }
            })
        } else {
            self.highlight.alpha = 0.0
        }
    }

    public override func prepareForReuse() {
        super.prepareForReuse()
        self.highlight.layer.removeAllAnimations()
        self.highlight.alpha = 0.0
    }
}

/// A section's title above its block or its note under it.
@MainActor
public final class TlkTextBlockView: UICollectionReusableView {
    static let headerKind = "TlkListHeader"
    static let footerKind = "TlkListFooter"
    static let reuseIdentifier = "TlkTextBlockView"

    private var lineViews: [TlkTextLineView] = []

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.backgroundColor = nil
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func apply(_ block: TlkTextBlockGeometry, palette: TlkListPalette, measurer: TlkTextMeasurer) {
        while self.lineViews.count < block.lines.count {
            let view = TlkTextLineView()
            self.addSubview(view)
            self.lineViews.append(view)
        }
        let color = block.kind == .header ? palette.sectionHeaderText : palette.freeText
        for index in self.lineViews.indices {
            let view = self.lineViews[index]
            if index < block.lines.count {
                let box = block.lines[index]
                view.isHidden = false
                view.frame = box.frame
                view.update(box, color: color, measurer: measurer)
            } else {
                view.isHidden = true
            }
        }
        self.isAccessibilityElement = true
        self.accessibilityLabel = block.lines.map { $0.text }.joined(separator: " ")
        self.accessibilityTraits = block.kind == .header ? [.header] : [.staticText]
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
