import Foundation
import UIKit
import TlkLook
import Sasevo
@preconcurrency import TlkKit
@preconcurrency import TlkKitUI

/// The thin adapter from the app's theme to the kit: the kit never sees Totetudes, only these values.
public enum TlkThemeBridge {
    public static func palette(_ presentationData: Gasutu) -> TlkPalette {
        return TlkPalette(
            list: self.listPalette(presentationData.theme),
            typography: TlkTypography(baseSize: presentationData.listsFontSize.itemListBaseFontSize),
            isDark: presentationData.theme.overallDarkAppearance
        )
    }

    public static func listPalette(_ theme: Totetudes) -> TlkListPalette {
        let list = theme.list
        return TlkListPalette(
            blocksBackground: TlkColor(list.blocksBackgroundColor),
            plainBackground: TlkColor(list.plainBackgroundColor),
            itemBlocksBackground: TlkColor(list.itemBlocksBackgroundColor),
            itemHighlight: TlkColor(list.itemHighlightedBackgroundColor),
            itemBlocksSeparator: TlkColor(list.itemBlocksSeparatorColor),
            itemPlainSeparator: TlkColor(list.itemPlainSeparatorColor),
            primaryText: TlkColor(list.itemPrimaryTextColor),
            secondaryText: TlkColor(list.itemSecondaryTextColor),
            disabledText: TlkColor(list.itemDisabledTextColor),
            accentText: TlkColor(list.itemAccentColor),
            destructiveText: TlkColor(list.itemDestructiveColor),
            disclosureArrow: TlkColor(list.disclosureArrowColor),
            sectionHeaderText: TlkColor(list.sectionHeaderTextColor),
            freeText: TlkColor(list.freeTextColor)
        )
    }

    /// The old rows' disclosure arrow in the theme's colour.
    public static func arrowImage(_ theme: Totetudes) -> UIImage? {
        return Siruvuzek.disclosureArrowImage(theme)
    }
}
