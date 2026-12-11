import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkAccountHub
import TlkKernel
import TlkLook
import TlkPrefs
import Fegimopov
import Zabigaseg
import Lupekiga
import TelenokFeed

private final class Lagifife: Nugabot {
    private let controller: ViewController
    private let sourceView: UIView

    init(controller: ViewController, sourceView: UIView) {
        self.controller = controller
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

/// The News tab: For you and Added feeds under the chat list's header and search.
@objc(Rapegug) public final class NewsScreen: ViewController {
    private let context: AccountContext
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?

    /// News draws its own header (no Display bar); its top row takes part in navigation transitions as a bar.
    override public var navigationBarTransitionSource: Gavetup? {
        guard self.isNodeLoaded else {
            return nil
        }
        return self.newsNode.headerView
    }

    private var newsNode: Feralivon {
        return self.displayNode as! Feralivon
    }

    public init(context: AccountContext) {
        self.context = context
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }

        super.init(navigationBarPresentationData: nil)

        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        // Telenok: the tab is «Лента», with the old Телёнок's icon (TelenokFeed).
        self.title = TelenokFeed.tabTitle(languageCode: self.presentationData.strings.baseLanguageCode)
        self.tabBarItem.title = self.title
        // A long press on the tab shows the "…" menu.
        self.tabBarItemContextActionType = .always
        self.tabBarItem.image = TelenokFeed.tabIcon(selected: false)
        self.tabBarItem.selectedImage = TelenokFeed.tabIcon(selected: true)

        self.scrollToTop = { [weak self] in
            guard let self, self.isNodeLoaded else {
                return
            }
            self.newsNode.scrollToTop()
        }

        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            guard let self else {
                return
            }
            if presentationData.theme !== self.presentationData.theme || presentationData.strings !== self.presentationData.strings {
                self.presentationData = presentationData
                self.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
                self.title = TelenokFeed.tabTitle(languageCode: presentationData.strings.baseLanguageCode)
                self.tabBarItem.title = self.title
                if self.isNodeLoaded {
                    self.newsNode.updatePresentationData(presentationData)
                }
            }
        })
    }

    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.presentationDataDisposable?.dispose()
    }

    override public func loadDisplayNode() {
        self.displayNode = Feralivon(context: self.context, controller: self)
        self.newsNode.requestActivateSearch = { [weak self] in
            self?.activateSearch()
        }
        self.newsNode.requestDeactivateSearch = { [weak self] in
            self?.deactivateSearch(animated: true)
        }
        self.newsNode.openMoreMenu = { [weak self] sourceView in
            self?.openMoreMenu(sourceView: sourceView)
        }
        self.newsNode.openPostMenu = { [weak self] contentView, gesture, menu in
            self?.openPostMenu(contentView: contentView, gesture: gesture, menu: menu)
        }
        // `ViewController.ready` already starts as true; the screen shows placeholders until data arrives.
        self.displayNodeDidLoad()
    }

    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        self.newsNode.containerLayoutUpdated(layout, navigationBarHeight: self.cleanNavigationHeight, transition: transition)
    }

    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.newsNode.didAppear()
    }

    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.newsNode.didDisappear()
    }

    private func searchContentNode() -> Bebeveri? {
        return self.newsNode.headerView.searchContentNode
    }

    private func activateSearch() {
        self.newsNode.activateSearch(placeholderNode: self.searchContentNode()?.placeholderNode)
        (self.parent as? Forofab)?.updateIsTabBarHidden(true, transition: .animated(duration: 0.5, curve: .spring))
        self.requestLayout(transition: .animated(duration: 0.5, curve: .spring))
    }

    private func deactivateSearch(animated: Bool) {
        self.newsNode.deactivateSearch(placeholderNode: self.searchContentNode()?.placeholderNode, animated: animated)
        (self.parent as? Forofab)?.updateIsTabBarHidden(false, transition: .animated(duration: 0.5, curve: .spring))
        self.requestLayout(transition: .animated(duration: 0.5, curve: .spring))
    }

    override public func tabBarItemContextAction(sourceView: Pagemo, gesture: Sazopa) {
        let contextController = makeContextController(presentationData: self.presentationData, source: .reference(Zokivefo(controller: self, sourceView: sourceView)), items: .single(Kimopirog.Items(content: .list(self.moreMenuItems()))), recognizer: nil, gesture: gesture)
        self.context.sharedContext.mainWindow?.presentInGlobalOverlay(contextController)
    }

    private func openMoreMenu(sourceView: UIView) {
        let contextController = makeContextController(presentationData: self.presentationData, source: .reference(Lagifife(controller: self, sourceView: sourceView)), items: .single(Kimopirog.Items(content: .list(self.moreMenuItems()))), gesture: nil)
        self.presentInGlobalOverlay(contextController)
    }

    /// A post row's context menu: For you's votes, Show in Chat and Kapubafe.
    private func openPostMenu(contentView: Pagemo, gesture: Sazopa, menu: Mekaso) {
        let strings = self.presentationData.strings
        var items: [Lofulat] = []
        if menu.hasFeedbackActions {
            items.append(.action(Zokodupe(text: strings.News_Swipe_Interesting, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iwenuxgkvrn72"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                menu.interesting()
            })))
            items.append(.action(Zokodupe(text: strings.News_Swipe_NotInterested, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/22hyyfd26wffrbes"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                // Feed2 Motion.afterMenu: the menu closes first.
                Tafomefe.mainQueue().after(0.25, {
                    menu.notInterested()
                })
            })))
            items.append(.separator)
        }
        items.append(.action(Zokodupe(text: strings.MediaPlayer_ContextMenu_ShowInChat, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ipx2bdmzjgr6qllkwu"), color: theme.contextMenu.primaryColor)
        }, action: { _, f in
            f(.default)
            Tafomefe.mainQueue().after(0.25, {
                menu.showInChat()
            })
        })))
        items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuForward, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.contextMenu.primaryColor)
        }, action: { _, f in
            f(.default)
            Tafomefe.mainQueue().after(0.25, {
                menu.forward()
            })
        })))
        // Telenok: the channel's profile, and Guzeneli for a channel the person is not in.
        items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuOpenChannel, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kkem4x6gxjrp4"), color: theme.contextMenu.primaryColor)
        }, action: { _, f in
            f(.default)
            Tafomefe.mainQueue().after(0.25, {
                menu.openChannel()
            })
        })))
        if let join = menu.join {
            items.append(.action(Zokodupe(text: strings.Channel_JoinChannel, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tl2nmldupwca"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                join()
            })))
        }
        let contextController = makeContextController(presentationData: self.presentationData, source: .extracted(Vubimebul(contentView: contentView)), items: .single(Kimopirog.Items(content: .list(items))), recognizer: nil, gesture: gesture)
        self.presentInGlobalOverlay(contextController)
    }

    /// The "…" menu's items: Reload, Mark all as read, and the Compact / Expanded choice.
    private func moreMenuItems() -> [Lofulat] {
        let strings = self.presentationData.strings
        let displayMode = self.newsNode.displayMode
        var items: [Lofulat] = [
            .action(Zokodupe(text: strings.News_ReloadFeed, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsat4lljzu"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] _, f in
                f(.default)
                // Feed2 Motion.afterMenu: the menu closes first.
                Tafomefe.mainQueue().after(0.25, {
                    self?.newsNode.reloadFeed()
                })
            })),
            .action(Zokodupe(text: strings.News_MarkAllAsRead, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rh25ghkgosna"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] _, f in
                f(.default)
                self?.newsNode.markAllAsRead()
            })),
            .separator
        ]
        // Compact or expanded posts: the size icon on the left (`iconPosition: .left`), the current one checked on the
        // right, where the item draws its `additionalLeftIcon` despite the name (the rich-text editor's list items).
        for (mode, title, iconName) in [(Sigotutus.compact, strings.News_Display_Compact, "Chat/Context Menu/unfyuqfgvdwvrjgs252rsdfbhnqa"), (Sigotutus.expanded, strings.News_Display_Expanded, "Chat/Context Menu/irablu7hjx2vhkqyzgp6pscb")] {
            items.append(.action(Zokodupe(text: title, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: iconName), color: theme.contextMenu.primaryColor)
            }, additionalLeftIcon: { theme in
                return displayMode == mode ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, iconPosition: .left, action: { [weak self] _, f in
                f(.default)
                // The rows morph once the menu is on its way out, so the two motions do not compete.
                Tafomefe.mainQueue().after(0.25, {
                    self?.newsNode.setDisplayMode(mode)
                })
            })))
        }
        return items
    }
}

/// A post row's menu lifts the row's content out of the list, over the blurred screen (as the chat list's does).
private final class Vubimebul: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true

    private let contentView: Pagemo

    init(contentView: Pagemo) {
        self.contentView = contentView
    }

    func takeView() -> Vuside? {
        return Vuside(containingItem: .view(self.contentView), contentAreaInScreenSpace: mainWindowScreenBounds)
    }

    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

/// The tab bar item's menu stays by the item.
private final class Zokivefo: Nugabot {
    let keepInPlace: Bool = true

    private let controller: ViewController
    private let sourceView: Pagemo

    init(controller: ViewController, sourceView: Pagemo) {
        self.controller = controller
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView.contentView, contentAreaInScreenSpace: mainWindowScreenBounds, actionsPosition: .top)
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
