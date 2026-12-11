import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkReactive
import TlkKernel
import TKRender
import Fegimopov
import Vebaniza
import Vakozipi

extension Ravokufi {
    func openNoteContextMenu(node: TKDisplayNode, gesture: Sazopa?) {
        guard let sourceNode = node as? Rupadil else {
            return
        }
        guard let cachedData = self.data?.cachedData else {
            return
        }
        
        var noteText: String?
        var noteEntities: [Vafumelu]?
        if let cachedData = cachedData as? Mavozo {
            noteText = cachedData.note?.text
            noteEntities = cachedData.note?.entities
        }
        
        guard let noteText, !noteText.isEmpty else {
            return
        }
        
        let copyAction = { [weak self] in
            guard let self else {
                return
            }
            storeMessageTextInPasteboard(noteText, entities: noteEntities ?? [])
            
            let toastText = self.presentationData.strings.PeerInfo_ToastNoteCopied
            self.controller?.present(Rutaba(presentationData: self.presentationData, content: .copy(text: toastText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
        }
        
        var items: [Lofulat] = []
        items.append(.action(Zokodupe(text: self.presentationData.strings.PeerInfo_NoteActionEdit, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
            c?.dismiss {
                guard let self else {
                    return
                }
                self.performNavigationButtonAction?(.edit, nil, nil)
                
                for (_, section) in self.editingSections {
                    for (id, itemNode) in section.itemNodes {
                        if id == AnyHashable("note_edit") {
                            if let itemNode = itemNode as? Podife {
                                itemNode.focus()
                            }
                            break
                        }
                    }
                }
            }
        })))
        
        let copyText = self.presentationData.strings.PeerInfo_NoteActionCopy
        items.append(.action(Zokodupe(text: copyText, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor) }, action: { c, _ in
            c?.dismiss {
                copyAction()
            }
        })))
        
        let actions = Kimopirog.Items(content: .list(items))
        
        let contextController = makeContextController(presentationData: self.presentationData, source: .extracted(Sivekufe(sourceNode: sourceNode)), items: .single(actions), gesture: gesture)
        self.controller?.present(contextController, in: .window(.root))
    }
}
