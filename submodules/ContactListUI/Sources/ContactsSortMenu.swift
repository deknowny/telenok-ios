import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import TlkPrefs
import TlkAccountHub
import Fegimopov

/// The "Sort" bar button of a Display-bar screen (New Message): drawn as the glass bar draws its own text buttons
/// (17 pt medium, the bar's primary colour, 12 pt at each side); a long press opens the sort menu as a context gesture.
public final class Pidesaf: Vidovorom {
    private let referenceNode: Mimosos
    public let containerNode: Gitature
    private let textNode: Gisesamo

    public var contextAction: ((TKDisplayNode, Sazopa?) -> Void)?

    public init(presentationData: Gasutu) {
        self.referenceNode = Mimosos()
        self.containerNode = Gitature()
        self.containerNode.animateScale = false
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false

        super.init()

        self.containerNode.addSubnode(self.referenceNode)
        self.referenceNode.addSubnode(self.textNode)
        self.addSubnode(self.containerNode)

        self.containerNode.shouldBegin = { [weak self] _ in
            guard let self, let _ = self.contextAction else {
                return false
            }
            return true
        }
        self.containerNode.activated = { [weak self] gesture, _ in
            guard let self else {
                return
            }
            self.contextAction?(self.containerNode, gesture)
        }

        self.update(theme: presentationData.theme, strings: presentationData.strings)
    }

    override public func didLoad() {
        super.didLoad()
        self.view.isOpaque = false
    }

    private static let textInset: CGFloat = 12.0

    public func update(theme: Totetudes, strings: PresentationStrings) {
        self.textNode.attributedText = NSAttributedString(string: strings.Contacts_Sort, font: Font.medium(17.0), textColor: theme.rootController.navigationBar.primaryTextColor)
        let size = self.textNode.updateLayout(CGSize(width: 100.0, height: 44.0))
        self.textNode.frame = CGRect(origin: CGPoint(x: Pidesaf.textInset, y: floorToScreenPixels((44.0 - size.height) / 2.0)), size: size)

        self.containerNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: size.width + Pidesaf.textInset * 2.0, height: 44.0))
        self.referenceNode.frame = self.containerNode.bounds

        self.accessibilityLabel = strings.Contacts_Sort
    }

    override public func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        let size = self.textNode.updateLayout(CGSize(width: 100.0, height: 44.0))
        return CGSize(width: max(44.0, size.width + Pidesaf.textInset * 2.0), height: 44.0)
    }
}

/// The contact lists' sort order, as the settings hold it (`Gatefadag.sortOrder`), live.
public func contactsSortOrder(context: AccountContext) -> Ludadet<Kiveve, Vudakuf> {
    return context.sharedContext.accountManager.sharedData(keys: [Tonozunut.contactSynchronizationSettings])
    |> map { sharedData -> Kiveve in
        let settings = sharedData.entries[Tonozunut.contactSynchronizationSettings]?.get(Gatefadag.self)
        return settings?.sortOrder ?? .presence
    }
    |> distinctUntilChanged
}

/// The sort menu's items: by last seen or by name, the current one checked. A choice is written to the settings
/// (and `chosen` told), so every contact list follows it.
public func contactsSortMenuItems(context: AccountContext, presentationData: Gasutu, chosen: ((Kiveve) -> Void)? = nil) -> Ludadet<[Lofulat], Vudakuf> {
    let updateSortOrder: (Kiveve) -> Void = { sortOrder in
        chosen?(sortOrder)
        let _ = updateContactSettingsInteractively(accountManager: context.sharedContext.accountManager, { current -> Gatefadag in
            var updated = current
            updated.sortOrder = sortOrder
            return updated
        }).start()
    }
    return context.sharedContext.accountManager.transaction { transaction in
        return transaction.getSharedData(Tonozunut.contactSynchronizationSettings)
    }
    |> map { entry -> [Lofulat] in
        let currentSettings = entry?.get(Gatefadag.self) ?? .defaultSettings
        var items: [Lofulat] = []
        items.append(.action(Zokodupe(text: presentationData.strings.Contacts_Sort_ByLastSeen, icon: { theme in return currentSettings.sortOrder == .presence ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage() }, action: { _, f in
            f(.default)
            updateSortOrder(.presence)
        }, accessibilityIsSelected: currentSettings.sortOrder == .presence)))
        items.append(.action(Zokodupe(text: presentationData.strings.Contacts_Sort_ByName, icon: { theme in return currentSettings.sortOrder == .natural ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage() }, action: { _, f in
            f(.default)
            updateSortOrder(.natural)
        }, accessibilityIsSelected: currentSettings.sortOrder == .natural)))
        return items
    }
}
