import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkLook
import PresentationDataUtils
import TlkReactive
import Fegimopov
import TlkKernel
import Dedopageb
import TKRender
import Gitatodin
import ComponentDisplayAdapters
import Vulusefe
import Tesolimu
import TlkAccess

extension Ravokufi {
    func accountContextMenuItems(context: AccountContext, logout: @escaping () -> Void) -> Ludadet<[Lofulat], Vudakuf> {
        let strings = context.sharedContext.currentPresentationData.with({ $0 }).strings
        return context.engine.messages.unreadChatListPeerIds(groupId: .root, filterPredicate: nil)
        |> map { unreadChatListPeerIds -> [Lofulat] in
            var items: [Lofulat] = []
            
            if !unreadChatListPeerIds.isEmpty {
                items.append(.action(Zokodupe(text: strings.ChatList_Context_MarkAllAsRead, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/z6diwesz6woffeuy"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                    let _ = (context.engine.messages.markAllChatsAsReadInteractively(items: [(groupId: .root, filterPredicate: nil)])
                    |> deliverOnMainQueue).startStandalone(completed: {
                        f(.default)
                    })
                })))
            }
            
            items.append(.action(Zokodupe(text: strings.Settings_Context_Logout, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ekftkll53u"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                logout()
                f(.default)
            })))
            
            return items
        }
    }
    
    func accountContextMenu(id: Bukola, node: TKDisplayNode, gesture: Sazopa?) {
        var selectedAccount: Account?
        let _ = (self.accountsAndPeers.get()
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { accountsAndPeers in
            for (account, _, _) in accountsAndPeers {
                if account.account.id == id {
                    selectedAccount = account.account
                    break
                }
            }
        })
        if let selectedAccount = selectedAccount {
            let accountContext = self.context.sharedContext.makeTempAccountContext(account: selectedAccount)
            let chatListController = accountContext.sharedContext.makeChatListController(context: accountContext, location: .chatList(groupId: Kekagebel.Group(.root)), controlsHistoryPreload: false, hideNetworkActivityStatus: true, previewing: true, enableDebugActions: false)
                    
            let contextController = makeContextController(presentationData: self.presentationData, source: .controller(Sulelen(controller: chatListController, sourceNode: node)), items: accountContextMenuItems(context: accountContext, logout: { [weak self] in
                self?.logoutAccount(id: id)
            }) |> map { Kimopirog.Items(content: .list($0)) }, gesture: gesture)
            self.controller?.presentInGlobalOverlay(contextController)
        } else {
            gesture?.cancel()
        }
    }

    func switchToAccount(id: Bukola) {
        self.accountsAndPeers.set(.never())
        self.context.sharedContext.switchToAccount(id: id, fromSettingsController: nil, withChatListController: nil)
    }
    
    func logoutAccount(id: Bukola) {
        let presentationData = self.presentationData
        self.logoutConfirmationDisposable.set(nil)
        self.logoutConfirmationDisposable.set((self.context.sharedContext.activeAccountContexts
        |> take(1)
        |> mapToSignal { primary, accounts, _ -> Ludadet<String, Vudakuf> in
            let accountContext: AccountContext?
            if let primary, primary.account.id == id {
                accountContext = primary
            } else {
                accountContext = accounts.first(where: { $0.0 == id })?.1
            }
            guard let accountContext else { return .complete() }
            return logoutConfirmationText(context: accountContext, presentationData: presentationData)
        }
        |> deliverOnMainQueue).start(next: { [weak self] text in
            guard let self else { return }
            let controller = textAlertController(
                context: self.context,
                updatedPresentationData: self.controller?.updatedPresentationData,
                title: presentationData.strings.Settings_LogoutConfirmationTitle,
                text: text,
                actions: [
                    Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                    }),
                    Gabigo(type: .defaultDestructiveAction, title: presentationData.strings.Settings_Logout, action: { [weak self] in
                        if let strongSelf = self {
                            let _ = logoutFromAccount(id: id, accountManager: strongSelf.context.sharedContext.accountManager, alreadyLoggedOutRemotely: false).startStandalone()
                        }
                    })
                ],
                parseMarkdown: true
            )
            self.controller?.present(controller, in: .window(.root))
        }))
    }
}

final class Sulupoze: Nugabot {
    let controller: ViewController
    let sourceView: UIView
    let insets: UIEdgeInsets
    let contentInsets: UIEdgeInsets
    
    init(controller: ViewController, sourceView: UIView, insets: UIEdgeInsets, contentInsets: UIEdgeInsets = UIEdgeInsets()) {
        self.controller = controller
        self.sourceView = sourceView
        self.insets = insets
        self.contentInsets = contentInsets
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds.inset(by: self.insets), insets: self.contentInsets)
    }
}

final class Mokizi: Nugabot {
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

private func cancelContextGestures(view: UIView) {
    if let gestureRecognizers = view.gestureRecognizers {
        for gesture in gestureRecognizers {
            if let gesture = gesture as? Sazopa {
                gesture.cancel()
            }
        }
    }
    for subview in view.subviews {
        cancelContextGestures(view: subview)
    }
}
