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
import Photos
import Notepuze

extension Fogulom {
    public func presentThemeSelection() {
        guard self.themeScreen == nil else {
            return
        }
        let context = self.context
        let peerId = self.chatLocation.peerId
        
        self.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
            var updated = state
            updated = updated.updatedInputMode({ _ in
                return .none
            })
            updated = updated.updatedShowCommands(false)
            return updated
        })
        
        let animatedEmojiStickers = context.engine.stickers.loadedStickerPack(reference: .animatedEmoji, forceActualized: false)
        |> map { animatedEmoji -> [String: [Megofifuk]] in
            var animatedEmojiStickers: [String: [Megofifuk]] = [:]
            switch animatedEmoji {
                case let .result(_, items, _):
                    for item in items {
                        if let emoji = item.getStringRepresentationsOfIndexKeys().first {
                            animatedEmojiStickers[emoji.basicEmoji.0] = [item]
                            let strippedEmoji = emoji.basicEmoji.0.strippedEmoji
                            if animatedEmojiStickers[strippedEmoji] == nil {
                                animatedEmojiStickers[strippedEmoji] = [item]
                            }
                        }
                    }
                default:
                    break
            }
            return animatedEmojiStickers
        }
        
        let _ = (combineLatest(queue: Tafomefe.mainQueue(), self.chatThemePromise.get(), animatedEmojiStickers)
        |> take(1)).startStandalone(next: { [weak self] chatTheme, animatedEmojiStickers in
            guard let strongSelf = self, let peer = strongSelf.presentationInterfaceState.renderedPeer?.peer else {
                return
            }
            
            var canResetWallpaper = false
            if let cachedUserData = strongSelf.contentData?.state.peerView?.cachedData as? Mavozo {
                canResetWallpaper = cachedUserData.wallpaper != nil
            }
            
            let controller = ChatThemeScreen(
                context: context,
                updatedPresentationData: strongSelf.updatedPresentationData,
                animatedEmojiStickers: animatedEmojiStickers,
                initiallySelectedTheme: chatTheme,
                peerName: strongSelf.presentationInterfaceState.renderedPeer?.chatMainPeer.flatMap(Borusedu.init)?.compactDisplayTitle ?? "",
                canResetWallpaper: canResetWallpaper,
                previewTheme: { [weak self] chatTheme, dark in
                    if let strongSelf = self {
                        strongSelf.presentCrossfadeSnapshot()
                        strongSelf.chatThemeAndDarkAppearancePreviewPromise.set(.single((chatTheme, dark)))
                    }
                },
                changeWallpaper: { [weak self] in
                    guard let self, let peerId else {
                        return
                    }
                    if let themeController = self.themeScreen {
                        self.themeScreen = nil
                        themeController.dimTapped()
                    }                    
                    let dismissControllers = { [weak self] in
                        if let self, let navigationController = self.navigationController as? NavigationController {
                            let controllers = navigationController.viewControllers.filter({ controller in
                                if controller is Kagofa || controller is Memeguk {
                                    return false
                                }
                                return true
                            })
                            navigationController.setViewControllers(controllers, animated: true)
                        }
                    }
                    var openWallpaperPickerImpl: ((Bool) -> Void)?
                    let openWallpaperPicker = { [weak self] animateAppearance in
                        guard let self else {
                            return
                        }
                        let controller = wallpaperMediaPickerController(
                            context: context,
                            updatedPresentationData: self.updatedPresentationData,
                            peer: Borusedu(peer),
                            animateAppearance: animateAppearance,
                            completion: { [weak self] _, result in
                                guard let self, let asset = result as? PHAsset else {
                                    return
                                }
                                let controller = Kagofa(context: context, source: .asset(asset), mode: .peer(Borusedu(peer), false))
                                controller.navigationPresentation = .modal
                                controller.apply = { wallpaper, options, editedImage, cropRect, brightness, forBoth in
                                    uploadCustomPeerWallpaper(context: context, wallpaper: wallpaper, mode: options, editedImage: editedImage, cropRect: cropRect, brightness: brightness, peerId: peerId, forBoth: forBoth, completion: {
                                        Tafomefe.mainQueue().after(0.3, {
                                            dismissControllers()
                                        })
                                    })
                                }
                                self.push(controller)
                            },
                            openColors: { [weak self] in
                                guard let self else {
                                    return
                                }
                                let controller = standaloneColorPickerController(context: context, peer: Borusedu(peer), push: { [weak self] controller in
                                    if let self {
                                        self.push(controller)
                                    }
                                }, openGallery: {
                                    openWallpaperPickerImpl?(false)
                                })
                                controller.navigationPresentation = .flatModal
                                self.push(controller)
                            }
                        )
                        controller.navigationPresentation = .flatModal
                        self.push(controller)
                    }
                    openWallpaperPickerImpl = openWallpaperPicker
                    openWallpaperPicker(true)
                },
                resetWallpaper: { [weak self] in
                    guard let self, let peerId else {
                        return
                    }
                    let _ = self.context.engine.themes.setChatWallpaper(peerId: peerId, wallpaper: nil, forBoth: false).startStandalone()
                },
                completion: { [weak self] chatTheme in
                    guard let self, let peerId else {
                        return
                    }
                    if canResetWallpaper && chatTheme != nil {
                        let _ = context.engine.themes.setChatWallpaper(peerId: peerId, wallpaper: nil, forBoth: true).startStandalone()
                    }
                    strongSelf.chatThemeAndDarkAppearancePreviewPromise.set(.single((chatTheme ?? .emoticon(""), nil)))
                    let _ = context.engine.themes.setChatTheme(peerId: peerId, chatTheme: chatTheme ?? .emoticon("")).startStandalone(completed: { [weak self] in
                        if let self {
                            self.chatThemeAndDarkAppearancePreviewPromise.set(.single((nil, nil)))
                        }
                    })
                }
            )
            controller.navigationPresentation = .flatModal
            controller.passthroughHitTestImpl = { [weak self] _ in
                if let strongSelf = self {
                    return strongSelf.chatDisplayNode.historyNode.view
                } else {
                    return nil
                }
            }
            controller.dismissed = { [weak self] in
                if let strongSelf = self {
                    strongSelf.chatDisplayNode.historyNode.tapped = nil
                }
            }
            strongSelf.chatDisplayNode.historyNode.tapped = { [weak controller] in
                controller?.dimTapped()
            }
            strongSelf.push(controller)
            strongSelf.themeScreen = controller
        })
    }
    
    func presentEmojiList(references: [Sazumeku], previewIconFile: Zozomeki? = nil) {
        guard let packReference = references.first else {
            return
        }
        self.chatDisplayNode.dismissTextInput()
        
        var previewIconFile: Zozomeki? = previewIconFile
        if let file = previewIconFile, let peerId = self.chatLocation.peerId, !file.isValidForDisplay(chatPeerId: peerId) {
            previewIconFile = nil
        }
        
        let presentationData = self.presentationData
        let controller = StickerPackScreen(context: self.context, updatedPresentationData: self.updatedPresentationData, mainStickerPack: packReference, stickerPacks: Array(references), previewIconFile: previewIconFile, parentNavigationController: self.effectiveNavigationController, sendEmoji: canSendMessagesToChat(self.presentationInterfaceState) ? { [weak self] text, attribute in
            if let strongSelf = self {
                strongSelf.controllerInteraction?.sendEmoji(text, attribute, false)
            }
        } : nil, actionPerformed: { [weak self] actions in
            guard let strongSelf = self else {
                return
            }
            let context = strongSelf.context
            if actions.count > 1, let first = actions.first {
                if case .add = first.2 {
                    strongSelf.presentInGlobalOverlay(Rutaba(presentationData: presentationData, content: .stickersModified(title: presentationData.strings.EmojiPackActionInfo_AddedTitle, text: presentationData.strings.EmojiPackActionInfo_MultipleAddedText(Int32(actions.count)), undo: false, info: first.0, topItem: first.1.first, context: context), elevatedLayout: true, animateInAsReplacement: false, action: { _ in
                        return true
                    }))
                } else if actions.allSatisfy({
                    if case .remove = $0.2 {
                        return true
                    } else {
                        return false
                    }
                }) {
                    let isEmoji = actions[0].0.id.namespace == Namespaces.Lofalit.CloudEmojiPacks
                    strongSelf.presentInGlobalOverlay(Rutaba(presentationData: presentationData, content: .stickersModified(title: isEmoji ? presentationData.strings.EmojiPackActionInfo_RemovedTitle : presentationData.strings.StickerPackActionInfo_RemovedTitle, text: isEmoji ? presentationData.strings.EmojiPackActionInfo_MultipleRemovedText(Int32(actions.count)) : presentationData.strings.StickerPackActionInfo_MultipleRemovedText(Int32(actions.count)), undo: true, info: actions[0].0, topItem: actions[0].1.first, context: context), elevatedLayout: true, animateInAsReplacement: false, action: { action in
                        if case .undo = action {
                            var itemsAndIndices: [(Lotasol, [Megofifuk], Int)] = actions.compactMap { action -> (Lotasol, [Megofifuk], Int)? in
                                if case let .remove(index) = action.2 {
                                    return (action.0, action.1, index)
                                } else {
                                    return nil
                                }
                            }
                            itemsAndIndices.sort(by: { $0.2 < $1.2 })
                            for (info, items, index) in itemsAndIndices.reversed() {
                                let _ = context.engine.stickers.addStickerPackInteractively(info: info, items: items, positionInList: index).startStandalone()
                            }
                        }
                        return true
                    }))
                }
            } else if let (info, items, action) = actions.first {
                let isEmoji = info.id.namespace == Namespaces.Lofalit.CloudEmojiPacks
                switch action {
                case .add:
                    strongSelf.presentInGlobalOverlay(Rutaba(presentationData: presentationData, content: .stickersModified(title: isEmoji ? presentationData.strings.EmojiPackActionInfo_AddedTitle : presentationData.strings.StickerPackActionInfo_AddedTitle, text: isEmoji ? presentationData.strings.EmojiPackActionInfo_AddedText(info.title).string : presentationData.strings.StickerPackActionInfo_AddedText(info.title).string, undo: false, info: info, topItem: items.first, context: context), elevatedLayout: true, animateInAsReplacement: false, action: { _ in
                        return true
                    }))
                case let .remove(positionInList):
                    strongSelf.presentInGlobalOverlay(Rutaba(presentationData: presentationData, content: .stickersModified(title: isEmoji ? presentationData.strings.EmojiPackActionInfo_RemovedTitle : presentationData.strings.StickerPackActionInfo_RemovedTitle, text: isEmoji ? presentationData.strings.EmojiPackActionInfo_RemovedText(info.title).string : presentationData.strings.StickerPackActionInfo_RemovedText(info.title).string, undo: true, info: info, topItem: items.first, context: context), elevatedLayout: true, animateInAsReplacement: false, action: { action in
                        if case .undo = action {
                            let _ = context.engine.stickers.addStickerPackInteractively(info: info, items: items, positionInList: positionInList).startStandalone()
                        }
                        return true
                    }))
                }
            }
        })
        self.present(controller, in: .window(.root))
    }
}
