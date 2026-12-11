import Foundation

/// The colours a list screen draws with. Filled from the app's theme by the bridge (TlkKitBridge), so a new screen
/// shows exactly the colours the old one did, in every theme.
public struct TlkListPalette: Sendable, Hashable {
    /// The screen behind grouped blocks.
    public var blocksBackground: TlkColor
    /// The screen behind a plain list.
    public var plainBackground: TlkColor
    /// A row's background inside a block.
    public var itemBlocksBackground: TlkColor
    /// A pressed row.
    public var itemHighlight: TlkColor
    public var itemBlocksSeparator: TlkColor
    public var itemPlainSeparator: TlkColor
    public var primaryText: TlkColor
    public var secondaryText: TlkColor
    public var disabledText: TlkColor
    public var accentText: TlkColor
    public var destructiveText: TlkColor
    public var disclosureArrow: TlkColor
    /// Section titles above a block.
    public var sectionHeaderText: TlkColor
    /// Notes under a block.
    public var freeText: TlkColor

    public init(blocksBackground: TlkColor, plainBackground: TlkColor, itemBlocksBackground: TlkColor, itemHighlight: TlkColor, itemBlocksSeparator: TlkColor, itemPlainSeparator: TlkColor, primaryText: TlkColor, secondaryText: TlkColor, disabledText: TlkColor, accentText: TlkColor, destructiveText: TlkColor, disclosureArrow: TlkColor, sectionHeaderText: TlkColor, freeText: TlkColor) {
        self.blocksBackground = blocksBackground
        self.plainBackground = plainBackground
        self.itemBlocksBackground = itemBlocksBackground
        self.itemHighlight = itemHighlight
        self.itemBlocksSeparator = itemBlocksSeparator
        self.itemPlainSeparator = itemPlainSeparator
        self.primaryText = primaryText
        self.secondaryText = secondaryText
        self.disabledText = disabledText
        self.accentText = accentText
        self.destructiveText = destructiveText
        self.disclosureArrow = disclosureArrow
        self.sectionHeaderText = sectionHeaderText
        self.freeText = freeText
    }

    public func text(_ tone: TlkRowTone) -> TlkColor {
        switch tone {
        case .primary:
            return self.primaryText
        case .accent:
            return self.accentText
        case .destructive:
            return self.destructiveText
        case .disabled:
            return self.disabledText
        }
    }
}

/// Everything a new screen takes from the app's look: colours, text sizes and whether the theme is dark (status bar,
/// keyboard). A value: two palettes are equal when the screen would look the same.
public struct TlkPalette: Sendable, Hashable {
    public var list: TlkListPalette
    public var typography: TlkTypography
    public var isDark: Bool

    public init(list: TlkListPalette, typography: TlkTypography, isDark: Bool) {
        self.list = list
        self.typography = typography
        self.isDark = isDark
    }
}
