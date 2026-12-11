import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkKernel
import TlkReactive
import TlkLook
import Betogeto
import Divotuk
import Zeserap
import Bukitu
import Nasenari
import Vosoka
import Dipati
import ChatTextLinkEditUI

public enum Mubusa {
    public struct RichText: Equatable {
        public var photoVideoSelectionLimit: Int
        
        public init(photoVideoSelectionLimit: Int) {
            self.photoVideoSelectionLimit = photoVideoSelectionLimit
        }
    }
    
    case description
    case quizAnswer
    case option
    case richText(RichText)
}

func makePollAttachmentLinkWebpage(link: String) -> Lirodo {
    let mediaId = Int64.random(in: Int64.min ... Int64.max)
    return Lirodo(
        webpageId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: mediaId),
        content: .Loaded(Mufeve(
            url: link,
            displayUrl: link,
            hash: 0,
            type: nil,
            websiteName: nil,
            title: nil,
            text: nil,
            embedUrl: nil,
            embedType: nil,
            embedSize: nil,
            duration: nil,
            author: nil,
            isMediaLargeByDefault: nil,
            imageIsVideoCover: false,
            image: nil,
            file: nil,
            story: nil,
            attributes: [],
            instantPage: nil
        ))
    )
}

public func presentPollAttachmentScreen(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?,
    subject: Mubusa,
    availableButtons: [Mivipe],
    inputMediaNodeData: Ludadet<ChatEntityKeyboardInputNode.Tebuzas?, Vudakuf>? = nil,
    present: @escaping (ViewController, Bool) -> Void,
    completion: @escaping ([Kemiva]) -> Void
) {
    let attachmentController = Memeguk(
        context: context,
        updatedPresentationData: updatedPresentationData,
        style: .glass,
        chatLocation: nil,
        isScheduledMessages: false,
        buttons: availableButtons,
        initialButton: .gallery
    )
    let inputMediaNodeDataPromise = Promise<ChatEntityKeyboardInputNode.Tebuzas?>(nil)
    if let inputMediaNodeData {
        inputMediaNodeDataPromise.set(inputMediaNodeData)
    } else if availableButtons.contains(.sticker) || availableButtons.contains(.emoji) {
        inputMediaNodeDataPromise.set(.single(nil) |> then(
            ChatEntityKeyboardInputNode.inputData(
                context: context,
                chatPeerId: nil,
                areCustomEmojiEnabled: true,
                hasTrending: false,
                hasSearch: true,
                hasStickers: true,
                hasGifs: false,
                hideBackground: true,
                maskEdge: .clip,
                sendGif: nil
            )
            |> map(Optional.init)
        ))
    }

    attachmentController.requestController = { [weak attachmentController] type, controllerCompletion in
        let mediaPickerAssetsMode: Gililunuk.Subject.Rabipi
        let filePickerSource: Sitagume
        let filePickerAssetsMode: Gililunuk.Subject.Rabipi
        
        let locationPickerPollSubject: Renonusaf.Source.PollMode
        let stickerPickerPollSubject: Zivutekib.Source.PollMode
        
        var multiselectionLimit: Int?
        
        switch subject {
        case .description:
            mediaPickerAssetsMode = .poll(mode: .description, asFile: false)
            filePickerAssetsMode = .poll(mode: .description, asFile: true)
            filePickerSource = .poll(.description)
            
            locationPickerPollSubject = .description
            stickerPickerPollSubject = .description
        case .quizAnswer:
            mediaPickerAssetsMode = .poll(mode: .quizAnswer, asFile: false)
            filePickerAssetsMode = .poll(mode: .quizAnswer, asFile: true)
            filePickerSource = .poll(.quizAnswer)
            
            locationPickerPollSubject = .quizAnswer
            stickerPickerPollSubject = .quizAnswer
        case .option:
            mediaPickerAssetsMode = .poll(mode: .option, asFile: false)
            filePickerAssetsMode = .poll(mode: .option, asFile: true)
            filePickerSource = .poll(.quizAnswer)
            
            locationPickerPollSubject = .option
            stickerPickerPollSubject = .option
        case let .richText(richText):
            mediaPickerAssetsMode = .richText(asFile: false)
            filePickerAssetsMode = .richText(asFile: true)
            filePickerSource = .richText
            
            locationPickerPollSubject = .richText
            stickerPickerPollSubject = .richText
            
            if richText.photoVideoSelectionLimit > 1 {
                multiselectionLimit = richText.photoVideoSelectionLimit
            }
        }

        switch type {
        case .gallery:
            let controller = Gililunuk(
                context: context,
                updatedPresentationData: updatedPresentationData,
                style: .glass,
                peer: nil,
                threadTitle: nil,
                chatLocation: nil,
                isActionButtonDone: true,
                enableMultiselection: multiselectionLimit != nil && multiselectionLimit != 1,
                selectionLimit: multiselectionLimit,
                subject: .assets(nil, mediaPickerAssetsMode)
            )
            controller.getCaptionPanelView = {
                return nil
            }
            controller.preparedCompletion = { _, messages, _, _, _, _, _, sendCompletion in
                let _ = (messages
                |> deliverOnMainQueue).start(next: { items in
                    var references: [Kemiva] = []
                    for item in items {
                        if case let .message(_, _, _, mediaReference, _, _, _, _, _, _) = item.message, let mediaReference {
                            references.append(mediaReference)
                        }
                    }
                    if !references.isEmpty {
                        completion(references)
                        sendCompletion()
                    }
                })
            }
            controllerCompletion(controller, controller.mediaPickerContext)
            return true
        case .file, .audio:
            let controller = makeAttachmentFileControllerImpl(
                context: context,
                updatedPresentationData: updatedPresentationData,
                mode: type == .audio ? .audio(.story) : .recent,
                source: filePickerSource,
                bannedSendMedia: nil,
                presentGallery: { [weak attachmentController] in
                    attachmentController?.dismiss(animated: true)

                    let controller = Gililunuk(
                        context: context,
                        updatedPresentationData: updatedPresentationData,
                        style: .glass,
                        peer: nil,
                        threadTitle: nil,
                        chatLocation: nil,
                        enableMultiselection: false,
                        subject: .assets(nil, filePickerAssetsMode)
                    )
                    controller.getCaptionPanelView = {
                        return nil
                    }
                    controller.preparedCompletion = { _, messages, _, _, _, _, _, sendCompletion in
                        let _ = (messages
                        |> deliverOnMainQueue).start(next: { items in
                            if let item = items.first, case let .message(_, _, _, mediaReference, _, _, _, _, _, _) = item.message, let mediaReference {
                                completion([mediaReference])
                                sendCompletion()
                            }
                        })
                    }
                    controller.navigationPresentation = .modal
                    present(controller, true)
                },
                presentFiles: { [weak attachmentController] in
                    attachmentController?.dismiss(animated: true)

                    let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
                    let controller = legacyICloudFilePicker(theme: presentationData.theme, documentTypes: ["public.item"], completion: { urls in
                        guard let url = urls.first else {
                            return
                        }
                        let _ = (iCloudFileDescription(url)
                        |> deliverOnMainQueue).start(next: { item in
                            guard let item else {
                                return
                            }
                            let fileId = Int64.random(in: Int64.min ... Int64.max)
                            let mimeType = guessMimeTypeByFileExtension((item.fileName as NSString).pathExtension)
                            var previewRepresentations: [Vorolasak] = []
                            if mimeType.hasPrefix("image/") || mimeType == "application/pdf" {
                                previewRepresentations.append(Vorolasak(dimensions: Vomigeto(width: 320, height: 320), resource: Sogapo(urlData: item.urlData, thumbnail: true), progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
                            }
                            var attributes: [Pesogul] = []
                            attributes.append(.FileName(fileName: item.fileName))
                            if let audioMetadata = item.audioMetadata {
                                attributes.append(.Audio(isVoice: false, duration: audioMetadata.duration, title: audioMetadata.title, performer: audioMetadata.performer, waveform: nil))
                            }

                            let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: fileId), partialReference: nil, resource: Sogapo(urlData: item.urlData, thumbnail: false), previewRepresentations: previewRepresentations, videoThumbnails: [], immediateThumbnailData: nil, mimeType: mimeType, size: Int64(item.fileSize), attributes: attributes, alternativeRepresentations: [])
                            completion([.standalone(media: file)])
                        })
                    })
                    present(controller, false)
                },
                presentDocumentScanner: nil,
                send: { mediaReferences, _, _, _ in
                    completion([mediaReferences.first!])
                }
            ) as! Gugasefo
            controllerCompletion(controller, controller.mediaPickerContext)
            return true
        case .location:
            let controller = Renonusaf(
                context: context,
                style: .glass,
                updatedPresentationData: updatedPresentationData,
                mode: .share(peer: nil, selfPeer: nil, hasLiveLocation: false),
                source: .poll(locationPickerPollSubject),
                completion: { location, _, _, _, _ in
                completion([.standalone(media: location)])
            })
            controllerCompletion(controller, controller.mediaPickerContext)
            return true
        case .sticker:
            let _ = (inputMediaNodeDataPromise.get()
            |> filter { $0 != nil }
            |> take(1)
            |> deliverOnMainQueue).start(next: { content in
                guard let content = content?.stickers else {
                    return
                }
                let controller = Zivutekib(
                    context: context,
                    mode: .stickers(content),
                    source: .poll(stickerPickerPollSubject),
                    completion: { sticker in
                        completion([sticker])
                    }
                )
                controllerCompletion(controller, controller.mediaPickerContext)
            })
            return true
        case .emoji:
            let _ = (inputMediaNodeDataPromise.get()
            |> filter { $0 != nil }
            |> take(1)
            |> deliverOnMainQueue).start(next: { content in
                guard let content = content?.emoji else {
                    return
                }
                let controller = Zivutekib(
                    context: context,
                    mode: .emoji(content),
                    source: .poll(stickerPickerPollSubject),
                    completion: { sticker in
                        completion([sticker])
                    }
                )
                controllerCompletion(controller, controller.mediaPickerContext)
            })
            return true
        case .link:
            attachmentController?.dismiss(animated: true)

            let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
            let controller = chatTextLinkEditController(
                context: context,
                updatedPresentationData: updatedPresentationData,
                text: presentationData.strings.CreatePoll_Link_Description,
                link: nil,
                preview: true,
                apply: { link, webpage in
                    guard let link else {
                        return
                    }
                    if let webpage {
                        completion([.standalone(media: webpage)])
                        return
                    }
                    completion([.standalone(media: makePollAttachmentLinkWebpage(link: link))])
                }
            )
            present(controller, false)
            return false
        default:
            return false
        }
    }
    attachmentController.navigationPresentation = .flatModal
    present(attachmentController, true)
}
