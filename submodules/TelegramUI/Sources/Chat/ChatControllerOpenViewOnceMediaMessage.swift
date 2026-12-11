import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TKRender
import TlkKernel
import SafariServices
import MobileCoreServices
import Intents
import TlkLook
import TlkPrefs
import Vibotez
import Repeliv
import Delaba
import TlkAccountHub
import Zezepati
import Lotevarus
import Lalelab
import Gasulopuk
import Fegimopov
import Febogi
import PresentationDataUtils
import Vakozipi
import Fesego
import Tasemeka
import Lupaguve
import Digule
import Savavira
import Nurakif
import Gakuniven
import Bukitu
import Fakegu
import Nekeroz
import Simagivab
import Zeserap
import Tumidela
import Fepipofas
import Ramuzimo
import Tagobafa
import Petaze
import Dedopageb
import AppBundle
import LocalizedPeerData
import Vavutale
import Tesolimu
import Bufazu
import Sivoli
import Sudased
import Zaseruded
import Ramakolag
import Noladape
import Dafomabof
import Sarufeme
import Fapemib
import Lekufira
import Sadepa
import Puzuge
import Danavuru
import Vivuzo
import Zutozu
import Fupovalo
import Lisege
import Vapozip
import Betogeto
import Fifiduzan
import Divotuk
import Nemobig
import Vebaniza
import Perasube
import ChatTextLinkEditUI
import Davetikeb
import Furedi
import ImageTransparency
import Vezusivu
import Gisogizes
import Nuzegav
import Titefaf
import Vulusefe
import Lukafogud
import MediaPasteboardUI
import Lupekiga
import Rebesosov
import Sumuturas
import Vosoka
import Libovire
import Vadokamul
import Vedimas
import Dipati
import Kodidodof
import Topenima
import Manasigil
import Lilosofi
import Nubekap
import Sanosep
import Gozanab
import Kirurefa
import Zegisoper
import Penegamel
import Savufoza
import Fipifeb
import Negedezut
import Kesenab
import Lapusaka
import Saforifod
import Nepolaf
import Tapafedem
import Zakodi
import Dabelome
import Zulibag
import Dodefake
import Gireda
import Fatobe
import Velevi
import Kesitugi
import Fugatuz
import Navepeset
import Fuporezor
import Kisareni

extension Fogulom {
    func openViewOnceMediaMessage(_ message: Zinulunug) {
        if self.screenCaptureManager?.isRecordingActive == true {
            let controller = textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: nil, text: self.presentationData.strings.Chat_PlayOnceMesasge_DisableScreenCapture, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {
            })])
            self.present(controller, in: .window(.root))
            return
        }
        
        let isIncoming = message.effectivelyIncoming(self.context.account.peerId)
        
        var presentImpl: ((ViewController) -> Void)?
        let configuration = Kimopirog.Configuration(
            sources: [
                Kimopirog.Source(
                    id: 0,
                    title: "",
                    source: .extracted(Bozupimab(
                        context: self.context,
                        presentationData: self.presentationData,
                        chatNode: self.chatDisplayNode,
                        backgroundNode: self.chatBackgroundNode,
                        engine: self.context.engine,
                        message: message,
                        present: { c in
                            presentImpl?(c)
                        }
                    )),
                    items: .single(Kimopirog.Items(content: .list([]))),
                    closeActionTitle: isIncoming ? self.presentationData.strings.Chat_PlayOnceMesasgeCloseAndDelete : self.presentationData.strings.Chat_PlayOnceMesasgeClose,
                    closeAction: { [weak self] in
                        if let self {
                            self.context.sharedContext.mediaManager.setPlaylist(nil, type: .voice, control: .playback(.pause))
                        }
                    }
                )
            ], initialId: 0
        )
        
        let contextController = makeContextController(presentationData: self.presentationData, configuration: configuration)
        contextController.getOverlayViews = { [weak self] in
            guard let self else {
                return []
            }
            return [self.chatDisplayNode.navigateButtons.view]
        }
        self.currentContextController = contextController
        self.presentInGlobalOverlay(contextController)
        
        presentImpl = { [weak contextController] c in
            contextController?.present(c, in: .current)
        }
        
        let _ = self.context.sharedContext.openChatMessage(Rivaki(context: self.context, chatLocation: nil, chatFilterTag: nil, chatLocationContextHolder: nil, message: message._asMessage(), standalone: false, reverseMessageGalleryOrder: false, navigationController: nil, dismissInput: { }, present: { _, _, _ in }, transitionNode: { _, _, _ in return nil }, addToTransitionSurface: { _ in }, openUrl: { _ in }, openPeer: { _, _ in }, callPeer: { _, _ in }, openConferenceCall: { _ in
        }, enqueueMessage: { _ in }, sendSticker: nil, sendEmoji: nil, setupTemporaryHiddenMedia: { _, _, _ in }, chatAvatarHiddenMedia: { _, _ in }, playlistLocation: .singleMessage(message.id)))
    }
}
