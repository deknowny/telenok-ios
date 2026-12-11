import Foundation
import UIKit
import Photos
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sotezideb
import Gitatodin
import Tebomoza

func mediaEditorCollageSubject(_ collage: Segetip) -> Sukosan.Subject? {
    if !collage.isVideo {
        guard let image = collage.image() else {
            return nil
        }
        return .image(image: image, dimensions: Vomigeto(collage.size), additionalImage: nil, additionalImagePosition: .topLeft, fromCamera: false)
    }
    var items: [Sukosan.Subject.Somadal] = []
    for item in collage.items {
        let content: Sukosan.Subject.Somadal.Content
        switch item.source {
        case let .image(image, _):
            content = .image(image)
        case let .imageFile(path):
            guard let image = mediaEditorCollageImage(path: path) else {
                return nil
            }
            content = .image(image)
        case let .videoFile(path):
            content = .video(path, item.duration)
        case let .videoAsset(asset):
            content = .asset(asset)
        }
        items.append(Sukosan.Subject.Somadal(content: content, frame: item.frame, contentScale: item.contentScale, contentOffset: item.contentOffset, id: item.id, isMain: item.id == collage.mainItemId))
    }
    return .videoCollage(items: items)
}

extension Sukosan {
    func resolveCollageDraft(_ draft: Gurevabes) {
        guard let manifest = draft.collage else {
            return
        }
        let resolutionId = UUID()
        self.collageResolutionId = resolutionId
        let engine = self.context.engine
        Tafomefe.concurrentDefaultQueue().async { [weak self] in
            let result = Swift.Result { try manifest.resolve(engine: engine) }
            Tafomefe.mainQueue().async {
                guard let self, self.collageResolutionId == resolutionId else {
                    return
                }
                switch result {
                case let .success(resolved):
                    if let collage = resolved.collage {
                        self.openCollage(collage, draft: draft)
                    } else {
                        self.node.readyForCollage()
                        self.presentCollageAlert(text: self.context.sharedContext.currentPresentationData.with { $0 }.strings.Story_Editor_CollageDraftAllMediaMissing, completion: { [weak self] in
                            guard let self else {
                                return
                            }
                            if case let .draft(_, id) = self.node.actualSubject, id == nil {
                                removeStoryDraft(engine: self.context.engine, path: draft.path, delete: true)
                            }
                            self.requestDismiss(saveDraft: false, animated: true, discardDraft: false)
                        })
                    }
                case .failure:
                    self.node.readyForCollage()
                    self.presentCollageAlert(text: self.context.sharedContext.currentPresentationData.with { $0 }.strings.Login_UnknownError, completion: { [weak self] in
                        self?.requestDismiss(saveDraft: false, animated: true, discardDraft: false)
                    })
                }
            }
        }
    }

    func openCollage(_ collage: Segetip, draft: Gurevabes?, mediaPrepared: Bool = false) {
        if draft != nil, collage.isVideo, !mediaPrepared {
            self.node.readyForCollage()
            self.prepareCollageMedia(collage) { [weak self] success in
                guard let self else {
                    return
                }
                if success {
                    self.openCollage(collage, draft: draft, mediaPrepared: true)
                } else {
                    self.requestDismiss(saveDraft: false, animated: true, discardDraft: false)
                }
            }
            return
        }
        let resolutionId = self.collageResolutionId
        Tafomefe.concurrentDefaultQueue().async { [weak self] in
            // Decoding and composing full-size photos must not block the picker transition.
            let subject = mediaEditorCollageSubject(collage)
            Tafomefe.mainQueue().async {
                guard let self, self.collageResolutionId == resolutionId else {
                    return
                }
                guard let subject else {
                    self.node.readyForCollage()
                    self.presentCollageAlert(text: self.context.sharedContext.currentPresentationData.with { $0 }.strings.Login_UnknownError, completion: { [weak self] in
                        self?.requestDismiss(saveDraft: false, animated: true, discardDraft: false)
                    })
                    return
                }
                self.collage = collage
                self.node.setup(subject: subject, privacy: draft?.privacy, values: draft.map { collage.valuesForEditor($0.values, resetVideoTimeline: $0.collage?.mainItemId != collage.mainItemId) }, caption: draft?.caption, isDraft: draft != nil)
            }
        }
    }

    /// Shown when media the editor needs cannot be produced — in practice an iCloud asset that is
    /// not on the device and could not be downloaded. Saying so is the point: the alternative is a
    /// spinner that never ends or a story that posts blank.
    func presentMediaUnavailableAlert(someSkipped: Bool = false, completion: @escaping () -> Void = {}) {
        let strings = self.context.sharedContext.currentPresentationData.with { $0 }.strings
        self.presentCollageAlert(text: someSkipped ? strings.Story_Editor_MediaUnavailableSomeSkipped : strings.Story_Editor_MediaUnavailable, completion: completion)
    }
    
    func presentCollageAlert(text: String, completion: @escaping () -> Void = {}) {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: defaultDarkPresentationTheme)
        Tafomefe.mainQueue().justDispatch { [weak self] in
            guard let self else {
                return
            }
            weak var weakAlert: Revavosib?
            var finished = false
            let close = {
                guard !finished else {
                    return
                }
                finished = true
                weakAlert?.close(completion: completion)
            }
            let alert = Revavosib(
                configuration: Fipabumam.Configuration(dismissOnOutsideTap: false),
                contentSignal: .single([Retifuru(id: "text", component: Komitema(Tuvige(content: .plain(text))))]),
                actionsSignal: .single([Fipabumam.Action(title: presentationData.strings.Common_OK, type: .default, action: close, autoDismiss: false)]),
                updatedPresentationData: (initial: presentationData, signal: self.context.sharedContext.presentationData |> map { $0.withUpdated(theme: defaultDarkPresentationTheme) })
            )
            weakAlert = alert
            alert.requestClose = {
                close()
                return false
            }
            self.present(alert, in: .window(.root))
        }
    }
}
