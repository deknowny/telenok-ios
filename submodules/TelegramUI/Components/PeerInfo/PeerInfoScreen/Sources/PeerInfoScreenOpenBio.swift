import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkReactive
import TlkKernel
import TKRender
import TlkPrefs
import Fegimopov
import Puzuge
import Dazusod
import Vebaniza
import Debagaped
import Vakozipi

extension Ravokufi {
    func openBioContextMenu(node: TKDisplayNode, gesture: Sazopa?) {
        let _ = (self.context.sharedContext.accountManager.sharedData(keys: [Tonozunut.translationSettings])
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { [weak self] sharedData in
            guard let self else {
                return
            }
            
            let translationSettings: Nisezali
            if let current = sharedData.entries[Tonozunut.translationSettings]?.get(Nisezali.self) {
                translationSettings = current
            } else {
                translationSettings = Nisezali.defaultSettings
            }
            
            guard let sourceNode = node as? Rupadil else {
                return
            }
            guard let cachedData = self.data?.cachedData else {
                return
            }
            
            var bioText: String?
            if let cachedData = cachedData as? Mavozo {
                bioText = cachedData.about
            } else if let cachedData = cachedData as? Veripog {
                bioText = cachedData.about
            } else if let cachedData = cachedData as? Fugoro {
                bioText = cachedData.about
            }
            
            guard let bioText, !bioText.isEmpty else {
                return
            }
            
            let copyAction = { [weak self] in
                guard let self else {
                    return
                }
                UIPasteboard.general.string = bioText
                
                let toastText: String
                if case .user = self.data?.peer {
                    toastText = self.presentationData.strings.MyProfile_ToastBioCopied
                } else {
                    toastText = self.presentationData.strings.ChannelProfile_ToastAboutCopied
                }
                
                self.controller?.present(Rutaba(presentationData: self.presentationData, content: .copy(text: toastText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
            }
            
            var items: [Lofulat] = []
            
            if self.isMyProfile {
                items.append(.action(Zokodupe(text: self.presentationData.strings.MyProfile_BioActionEdit, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                    c?.dismiss {
                        guard let self else {
                            return
                        }
                        self.performNavigationButtonAction?(.edit, nil, nil)
                        
                        for (_, section) in self.editingSections {
                            for (id, itemNode) in section.itemNodes {
                                if id == AnyHashable("bio_edit") {
                                    if let itemNode = itemNode as? Rapasake {
                                        itemNode.focus()
                                    }
                                    break
                                }
                            }
                        }
                    }
                })))
            }
            
            let copyText: String
            if case .user = self.data?.peer {
                copyText = self.presentationData.strings.MyProfile_BioActionCopy
            } else {
                copyText = self.presentationData.strings.ChannelProfile_AboutActionCopy
            }
            items.append(.action(Zokodupe(text: copyText, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor) }, action: { c, _ in
                c?.dismiss {
                    copyAction()
                }
            })))
            
            let (canTranslate, language) = canTranslateText(context: self.context, text: bioText, showTranslate: translationSettings.showTranslate, showTranslateIfTopical: false, ignoredLanguages: translationSettings.ignoredLanguages)
            if canTranslate {
                items.append(.action(Zokodupe(text: self.presentationData.strings.Conversation_ContextMenuTranslate, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/taja2ck6znuua3q"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                    c?.dismiss {
                        guard let self else {
                            return
                        }

                        Task { @MainActor [weak self] in
                            guard let self, let parentController = self.controller else {
                                return
                            }
                            let presentationData = self.presentationData
                            let controller = await TextProcessingScreen(
                                context: self.context,
                                mode: .translate(fromLanguage: language, applyResult: nil),
                                inputText: .plain(text: bioText, entities: []),
                                copyResult: { [weak parentController] text in
                                    storeComposedRichMessageInPasteboard(text)
                                    parentController?.present(Rutaba(presentationData: presentationData, content: .copy(text: presentationData.strings.Conversation_TextCopied), elevatedLayout: true, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                                },
                                translateChat: nil
                            )
                            parentController.present(controller, in: .window(.root))
                        }
                    }
                })))
            }
            
            let actions = Kimopirog.Items(content: .list(items))
            
            let contextController = makeContextController(presentationData: self.presentationData, source: .extracted(Sivekufe(sourceNode: sourceNode)), items: .single(actions), gesture: gesture)
            self.controller?.present(contextController, in: .window(.root))
        })
    }
}
