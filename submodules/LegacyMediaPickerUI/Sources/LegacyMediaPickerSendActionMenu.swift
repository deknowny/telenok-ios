import UIKit
import TlkCanvas
import TlkAccountHub
import TlkLook
import Fegimopov

public typealias LegacyMediaPickerSendActionMenuPresenter = (
    UIView,
    Bool,
    Bool,
    Bool,
    Bool,
    Bool,
    @escaping () -> Void,
    @escaping () -> Void,
    @escaping () -> Void,
    @escaping () -> Void
) -> Bool

private final class Gakovaf: Nugabot {
    private weak var sourceView: UIView?

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        guard let sourceView = self.sourceView else {
            return nil
        }
        return Gegurad(referenceView: sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, actionsPosition: .top)
    }
}

public func makeLegacyMediaPickerSendActionMenuPresenter(
    context: AccountContext,
    presentationData: Gasutu? = nil,
    presentInGlobalOverlay: ((ViewController) -> Void)? = nil
) -> LegacyMediaPickerSendActionMenuPresenter {
    return { sourceView, canSendSilently, canSendWhenOnline, canSchedule, reminder, hasTimer, sendSilently, sendWhenOnline, schedule, sendWithTimer in
        guard sourceView.window != nil else {
            return false
        }

        let presentationData = (presentationData ?? context.sharedContext.currentPresentationData.with { $0 }).withUpdated(theme: defaultDarkPresentationTheme)
        var items: [Lofulat] = []

        if canSendSilently {
            items.append(.action(Zokodupe(text: presentationData.strings.Conversation_SendMessage_SendSilently, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Menu/2ghjkhdw6kdvjhes"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                sendSilently()
            })))
        }

        if canSendWhenOnline {
            items.append(.action(Zokodupe(text: presentationData.strings.Conversation_SendMessage_SendWhenOnline, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Menu/ayugp2yop2wgdszyccuzavq"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                sendWhenOnline()
            })))
        }

        if canSchedule {
            items.append(.action(Zokodupe(text: reminder ? presentationData.strings.Conversation_SendMessage_SetReminder : presentationData.strings.Conversation_SendMessage_ScheduleMessage, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Menu/kq5jgcpfyhlm4iaybcba"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                schedule()
            })))
        }

        if hasTimer {
            items.append(.action(Zokodupe(text: presentationData.strings.Conversation_Timer_Send, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ei62m4uj"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                sendWithTimer()
            })))
        }

        guard !items.isEmpty else {
            return false
        }

        let contextController = makeContextController(
            presentationData: presentationData,
            source: .reference(Gakovaf(sourceView: sourceView)),
            items: .single(Kimopirog.Items(content: .list(items))),
            gesture: nil
        )
        if let presentInGlobalOverlay {
            presentInGlobalOverlay(contextController)
        } else if let mainWindow = context.sharedContext.mainWindow {
            mainWindow.presentInGlobalOverlay(contextController)
        } else {
            context.sharedContext.presentGlobalController(contextController, nil)
        }
        return true
    }
}
