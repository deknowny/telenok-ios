import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkAccountHub
import Fegimopov
import Vakozipi
import Pelenibim

extension Ravokufi {
    func openAgentConnect() {
        guard let controller = self.controller, let settingsContext = self.data?.agentSettingsContext else {
            return
        }
        let botPeer = self.data?.peer
        let screen = AgentConnectScreen(context: self.context, settingsContext: settingsContext, completion: { [weak self] provider in
            guard let self else {
                return
            }
            let presentationData = self.presentationData
            let botName = botPeer?.addressName.flatMap { "@\($0)" } ?? botPeer?.compactDisplayTitle ?? ""
            Tafomefe.mainQueue().after(0.4, { [weak self] in
                guard let self else {
                    return
                }
                self.controller?.present(Rutaba(
                    presentationData: presentationData,
                    content: .actionSucceeded(title: presentationData.strings.Agent_Connected_Title(provider.title).string, text: presentationData.strings.Agent_Connected_Text(botName).string, cancel: presentationData.strings.Agent_Connected_Start, destructive: false),
                    elevatedLayout: false,
                    action: { [weak self] action in
                        if case .undo = action {
                            self?.openChat(peerId: nil)
                        }
                        return true
                    }
                ), in: .current)
            })
        })
        controller.push(screen)
    }

    func setAgentActiveProvider(_ provider: String) {
        guard let settingsContext = self.data?.agentSettingsContext, let settings = self.data?.agentState?.settings, settings.keys.count > 1, settings.activeProvider != provider else {
            return
        }
        let _ = (settingsContext.setActiveProvider(provider)
        |> deliverOnMainQueue).startStandalone(error: { [weak self] _ in
            self?.presentAgentError()
        })
    }

    func openAgentProviderContextMenu(provider: String, node: TKDisplayNode, gesture: Sazopa?) {
        guard let sourceNode = node as? Rupadil, let settingsContext = self.data?.agentSettingsContext else {
            gesture?.cancel()
            return
        }
        let items: [Lofulat] = [
            .action(Zokodupe(text: self.presentationData.strings.Common_Delete, textColor: .destructive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
            }, action: { [weak self] c, _ in
                c?.dismiss(completion: {
                    let _ = (settingsContext.disconnect(provider: provider)
                    |> deliverOnMainQueue).startStandalone(error: { [weak self] _ in
                        self?.presentAgentError()
                    })
                })
            }))
        ]
        let contextController = makeContextController(presentationData: self.presentationData, source: .extracted(Sivekufe(sourceNode: sourceNode)), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
        self.controller?.present(contextController, in: .window(.root))
    }

    private func presentAgentError() {
        self.controller?.present(Rutaba(presentationData: self.presentationData, content: .info(title: nil, text: self.presentationData.strings.Login_UnknownError, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return true }), in: .current)
    }
}
