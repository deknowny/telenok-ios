import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import PresentationDataUtils
import TlkCaptionPanel
import TlkMediaPick
import Zeserap
import Bimozis
import Kigikin
import Rokisela
import Gobigez

public typealias ChatCameraFlowCompletion = (_ fromGallery: Bool, _ messages: Ludadet<[Lufenido], Void>, _ count: Int32, _ silently: Bool, _ scheduleTime: Int32?, _ parameters: Raruzud.SendParameters?, _ getAnimatedTransitionSource: @escaping (String) -> UIView?, _ completion: @escaping () -> Void) -> Void

public struct Bimosuf {
    public var camera: Vuzere
    public var peer: Borusedu?
    public var threadTitle: String?
    public var isEditingMessage: Bool
    public var mediaGrouping: Bool
    public var initialCaption: NSAttributedString
    public var hasSchedule: Bool
    public var sendPaidMessageStars: Int64
    public var getCaptionPanelView: () -> TlkCaptionPanelView?
    public var presentSchedulePicker: (@escaping (Int32, Bool) -> Void) -> Void
    public var presentTimerPicker: (@escaping (Int32) -> Void) -> Void

    public init(
        camera: Vuzere,
        peer: Borusedu?,
        threadTitle: String? = nil,
        isEditingMessage: Bool,
        mediaGrouping: Bool,
        initialCaption: NSAttributedString,
        hasSchedule: Bool,
        sendPaidMessageStars: Int64 = 0,
        getCaptionPanelView: @escaping () -> TlkCaptionPanelView?,
        presentSchedulePicker: @escaping (@escaping (Int32, Bool) -> Void) -> Void,
        presentTimerPicker: @escaping (@escaping (Int32) -> Void) -> Void
    ) {
        self.camera = camera
        self.peer = peer
        self.threadTitle = threadTitle
        self.isEditingMessage = isEditingMessage
        self.mediaGrouping = mediaGrouping
        self.initialCaption = initialCaption
        self.hasSchedule = hasSchedule
        self.sendPaidMessageStars = sendPaidMessageStars
        self.getCaptionPanelView = getCaptionPanelView
        self.presentSchedulePicker = presentSchedulePicker
        self.presentTimerPicker = presentTimerPicker
    }

    var isSecretChat: Bool {
        return self.peer?.id.namespace == Namespaces.Peer.SecretChat
    }
}

public func makeChatCameraScreen(context: AccountContext, parameters: Bimosuf, holder: Reludi? = nil, transitionIn: Moriroman.Femobuso? = nil, transitionOut: @escaping (Bool) -> Moriroman.TransitionOut? = { _ in nil }, completion: @escaping ChatCameraFlowCompletion) -> Moriroman {
    var cameraMode: Moriroman.Laredigaz = .photo
    if case .video = chatCameraInitialMode(allowPhoto: parameters.camera.allowPhoto, allowVideo: parameters.camera.allowVideo) {
        cameraMode = .video
    }
    let camera = Moriroman(
        context: context,
        mode: .chat(parameters.camera),
        cameraMode: cameraMode,
        holder: holder,
        transitionIn: transitionIn,
        transitionOut: transitionOut,
        completion: { _, _, _, _ in
        }
    )
    let flow = Seputus(context: context, parameters: parameters, completion: completion)
    flow.attach(camera: camera)
    return camera
}

public func presentChatCamera(context: AccountContext, parameters: Bimosuf, parentController: ViewController, holder: Reludi? = nil, transitionIn: Moriroman.Femobuso? = nil, transitionOut: @escaping (Bool) -> Moriroman.TransitionOut? = { _ in nil }, completion: @escaping ChatCameraFlowCompletion) {
    let camera = makeChatCameraScreen(context: context, parameters: parameters, holder: holder, transitionIn: transitionIn, transitionOut: transitionOut, completion: completion)
    parentController.push(camera)
}

func chatCameraCapturedItem(_ item: Lofibit.Zepikok) -> Pufutupek {
    switch item.content {
    case let .image(path, dimensions):
        return Pufutupek(uniqueId: item.uniqueId, content: .image(path: path, dimensions: dimensions), thumbnail: item.thumbnail)
    case let .video(path, dimensions, duration, mirror, cover):
        return Pufutupek(uniqueId: item.uniqueId, content: .video(path: path, dimensions: dimensions, duration: duration, mirror: mirror), thumbnail: item.thumbnail ?? cover)
    }
}

func chatCameraItemPath(_ item: Lofibit.Zepikok) -> String {
    switch item.content {
    case let .image(path, _):
        return path
    case let .video(path, _, _, _, _):
        return path
    }
}

private let chatCameraFileQueue = Tafomefe(name: tlkLit("wsgjyy6ecyzalbqdj75vwbg2qeh2xti"), qos: .utility)

private func chatCameraDeleteFiles(_ paths: [String]) {
    if paths.isEmpty {
        return
    }
    chatCameraFileQueue.async {
        for path in paths {
            let _ = try? FileManager.default.removeItem(atPath: path)
        }
    }
}

final class Seputus {
    private let context: AccountContext
    private let parameters: Bimosuf
    private let completion: ChatCameraFlowCompletion
    private let session: Bisadu
    private weak var camera: Moriroman?
    private var batchDisposable: Zinetu?
    private weak var review: ChatMediaEditorScreen?
    private var reviewSource: Dulazirum?
    private var detachedItems: [Lofibit.Zepikok] = []
    private var isSending = false
    private var sendAttempt = 0
    private var inFlightIds = Set<String>()
    private let sendInProgress = Ketoni<Bool>(false, ignoreRepeated: true)
    private let sendDisposable = Kuzapedu()

    init(context: AccountContext, parameters: Bimosuf, completion: @escaping ChatCameraFlowCompletion) {
        self.context = context
        self.parameters = parameters
        self.completion = completion

        let edits = ChatMediaEditorPickEdits()
        edits.sendPaidMessageStars = parameters.sendPaidMessageStars
        if parameters.initialCaption.length > 0 {
            edits.setForcedCaption(parameters.initialCaption)
        }
        self.session = Bisadu(selectionLimit: parameters.camera.isSingleShot ? 1 : parameters.camera.maxCount, allowsGrouping: parameters.mediaGrouping, edits: edits)
    }

    deinit {
        self.batchDisposable?.dispose()
        self.sendDisposable.dispose()
        let inFlight = self.inFlightIds
        chatCameraDeleteFiles(self.detachedItems.filter { !inFlight.contains($0.uniqueId) }.map { chatCameraItemPath($0) })
    }

    func attach(camera: Moriroman) {
        self.camera = camera
        camera.openChatReview = { [self] batch, focusItemId in
            self.openReview(batch: batch, focusItemId: focusItemId)
        }
        if let batch = camera.chatBatch {
            self.batchDisposable = batch.addListener { [weak self] in
                self?.syncBatch()
            }
        }
    }

    private var hasCameraButton: Bool {
        return chatCameraReviewHasCameraButton(isEditingMessage: self.parameters.isEditingMessage, isSingleShot: self.parameters.camera.isSingleShot)
    }

    private func syncBatch() {
        guard !self.isSending, let batch = self.camera?.chatBatch else {
            return
        }
        let batchItems = batch.items
        let batchIds = Set(batchItems.map { $0.uniqueId })
        for item in self.session.items where !batchIds.contains(item.uniqueId) {
            self.session.remove(uniqueId: item.uniqueId)
        }
        for item in batchItems where !self.session.contains(uniqueId: item.uniqueId) {
            let captured = chatCameraCapturedItem(item)
            self.reviewSource?.append(captured.editorItem)
            self.session.add(captured)
        }
    }

    private func canPresentReview(camera: Moriroman) -> Bool {
        guard camera.view.window != nil, !camera.isPresentingChatDiscardSheet else {
            return false
        }
        if let navigationController = camera.navigationController as? NavigationController, navigationController.viewControllers.last !== camera {
            return false
        }
        return true
    }

    private func openReview(batch: Lofibit, focusItemId: String?) {
        guard let camera = self.camera else {
            return
        }
        if self.review != nil {
            return
        }
        guard !self.isSending, self.canPresentReview(camera: camera) else {
            camera.returnFromChatReview()
            return
        }
        self.syncBatch()
        let items = self.session.items
        guard !items.isEmpty else {
            camera.returnFromChatReview()
            return
        }

        let source = Dulazirum(items: items.map { $0.editorItem })
        self.reviewSource = source
        let initialIndex = focusItemId.flatMap { source.index(of: $0) } ?? (items.count - 1)

        let context = self.context
        let parameters = self.parameters
        let peer = parameters.peer
        let isSavedMessages = peer?.id == context.account.peerId
        let hasSilentPosting = peer != nil && !isSavedMessages && !parameters.isEditingMessage

        var selection: Ritukeg?
        if chatMediaGalleryUsesSelection(selectionLimit: self.session.selection.limit) {
            selection = self.session.makeSelectionAdapter()
        }
        let captions = ChatMediaEditorPickCaptionAdapter(edits: self.session.edits)
        let timers = ChatMediaEditorPickTimerAdapter(edits: self.session.edits)

        var hasTimer = false
        if let peer, case .user = peer, !isSavedMessages {
            hasTimer = parameters.hasSchedule
        }

        let sendWhenOnlineAvailable: Ludadet<Bool, Vudakuf>
        if let peer, case .user = peer, !(peer.id.namespace == Namespaces.Peer.CloudUser && peer.id.id._internalGetInt64Value() == 777000) {
            sendWhenOnlineAvailable = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: peer.id))
            |> map { presence -> Bool in
                guard let presence, case let .present(until) = presence.status else {
                    return false
                }
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                return currentTime > until
            }
        } else {
            sendWhenOnlineAvailable = .single(false)
        }

        let gallery = Nonesed(
            doneButton: chatMediaEditorGalleryDoneButton(isScheduledMessages: false, isActionButtonDone: false),
            hasSendMenu: hasSilentPosting || parameters.hasSchedule,
            hasTimer: hasTimer,
            timers: timers,
            presentTimerPicker: parameters.presentTimerPicker,
            sendWhenOnlineAvailable: sendWhenOnlineAvailable,
            sendInProgress: self.sendInProgress.get(),
            keepsDeselectedItems: true,
            immediateThumbnail: items[max(0, min(items.count - 1, initialIndex))].thumbnail,
            transitionHostView: {
                return nil
            },
            transitionView: { _ in
                return nil
            },
            updateHiddenMedia: { _ in
            },
            finishedTransitionIn: {
            },
            willTransitionOut: { [weak self] in
                self?.reviewWillClose()
            },
            send: { [weak self] uniqueId, silently, scheduleTime, completion in
                return self?.send(currentId: uniqueId, silently: silently, scheduleTime: scheduleTime, completion: completion) ?? false
            },
            dismissAll: { [weak self] in
                self?.dismissCameraAfterSend()
            },
            camera: Loladufe(
                hasCameraButton: self.hasCameraButton,
                returnToCamera: {
                },
                discard: { [weak self] in
                    self?.discardAll()
                },
                bottomHandoff: { [weak camera] in
                    return camera?.makeChatReviewBottomHandoff().map { [weak camera] handoff in Tosepu(bottomControls: mediaEditorBottomControlsHandoff(handoff), previewFrame: handoff.previewFrame, moveViewfinder: { frame, toEditor in
                        camera?.moveViewfinder(editorFrame: frame, toEditor: toEditor)
                    }) }
                },
                bottomHandBack: { [weak camera] in
                    return camera?.editorReturnTargets().map(mediaEditorBottomControlsHandBack)
                },
                returnPreviewFrame: { [weak camera] in
                    return camera?.editorReturnTargets()?.previewFrame
                },
                moveViewfinder: { [weak camera] frame, toEditor in
                    camera?.moveViewfinder(editorFrame: frame, toEditor: toEditor)
                }
            ),
            tabPolicy: .standard
        )

        let getCaptionPanelView = parameters.getCaptionPanelView
        let review = ChatMediaEditorScreen(
            context: context,
            itemsSource: source,
            initialIndex: initialIndex,
            store: self.session.store,
            selection: selection,
            captions: captions,
            recipientName: peer.flatMap { chatMediaEditorRecipientName(context: context, peer: $0, threadTitle: parameters.threadTitle) },
            getCaptionPanelView: {
                return getCaptionPanelView()
            },
            hasSilentPosting: hasSilentPosting,
            hasSchedule: parameters.hasSchedule,
            reminder: isSavedMessages,
            presentSchedulePicker: parameters.presentSchedulePicker,
            gallery: gallery,
            completion: { _, _, _, _ in
            }
        )
        self.review = review
        camera.present(review, in: .window(.root))
    }

    private func reviewWillClose() {
        self.review = nil
        self.reviewSource = nil
        if !self.isSending {
            self.camera?.returnFromChatReview()
        }
    }

    private func discardAll() {
        guard let batch = self.camera?.chatBatch else {
            self.session.removeAll()
            return
        }
        for item in batch.items {
            batch.remove(id: item.uniqueId)
        }
        self.session.removeAll()
    }

    private func dismissCameraAfterSend() {
        self.camera?.requestChatDismiss(animated: true)
    }

    private func send(currentId: String, silently: Bool, scheduleTime: Int32?, completion: @escaping () -> Void) -> Bool {
        guard !self.isSending, let camera = self.camera else {
            return false
        }
        let peerId = self.parameters.peer?.id ?? self.context.account.peerId
        let uniqueIds = self.session.sendUniqueIds(currentId: currentId)
        let items = uniqueIds.compactMap { self.session.sendItem(uniqueId: $0, peerId: peerId) }
        guard !items.isEmpty else {
            return false
        }
        let timers: [String: Int32] = Dictionary(uniqueKeysWithValues: uniqueIds.compactMap { uniqueId in
            return self.session.timer(uniqueId: uniqueId).flatMap { (uniqueId, $0) }
        })

        self.isSending = true
        self.sendInProgress.set(true)
        self.detachedItems.append(contentsOf: camera.chatBatch?.detachAll() ?? [])

        let isSecretChat = self.parameters.isSecretChat
        let saveEdited = chatMediaSendSavesEditedPhotos(saveEditedPhotos: self.parameters.camera.saveCapturedMedia, isSecretChat: isSecretChat, isPasteboard: false)
        let global = Zovipuf(
            grouping: self.session.selection.grouping,
            forcedCaption: self.parameters.initialCaption.length > 0 ? self.parameters.initialCaption : nil,
            forceHd: self.session.edits.highQualityPhoto,
            saveEditedPhotosToCameraRoll: saveEdited
        )
        let sendParameters = Raruzud.SendParameters(effect: nil, textIsAboveMedia: self.session.edits.captionAbove)

        let context = self.context
        let receivedOutcome = Atomic<Bool>(value: false)
        self.sendDisposable.set((chatMediaSendMessages(context: context, items: items, global: global, renderer: Kelubi(context: context))
        |> deliverOnMainQueue).startStrict(next: { [weak self] event in
            guard case let .outcome(outcome) = event else {
                return
            }
            let _ = receivedOutcome.swap(true)
            guard let self, self.isSending else {
                chatMediaSendDiscardCameraRollImages(outcome.cameraRollImagePaths)
                return
            }
            self.handleOutcome(outcome, sentIds: uniqueIds, timers: timers, silently: silently, scheduleTime: scheduleTime, parameters: sendParameters, completion: completion)
        }, completed: { [weak self] in
            guard let self, self.isSending, !receivedOutcome.with({ $0 }) else {
                return
            }
            self.restoreDetachedItems()
        }))
        return true
    }

    private func restoreDetachedItems() {
        self.isSending = false
        self.sendInProgress.set(false)
        let inFlight = self.inFlightIds
        let items = self.detachedItems.filter { !inFlight.contains($0.uniqueId) }
        self.detachedItems.removeAll(where: { !inFlight.contains($0.uniqueId) })
        guard let batch = self.camera?.chatBatch, !batch.isClosed else {
            chatCameraDeleteFiles(items.map { chatCameraItemPath($0) })
            return
        }
        for item in items {
            batch.append(item)
        }
    }

    private func handleOutcome(_ outcome: Sorufab, sentIds: [String], timers: [String: Int32], silently: Bool, scheduleTime: Int32?, parameters: Raruzud.SendParameters, completion: @escaping () -> Void) {
        if outcome.droppedUniqueIds.isEmpty {
            self.commit(outcome, sentIds: sentIds, timers: timers, silently: silently, scheduleTime: scheduleTime, parameters: parameters, completion: completion)
            return
        }
        guard let review = self.review else {
            chatMediaSendDiscardCameraRollImages(outcome.cameraRollImagePaths)
            self.restoreDetachedItems()
            return
        }
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let strings = presentationData.strings
        let isEmpty = outcome.messages.isEmpty
        let text = isEmpty ? strings.Story_Editor_MediaUnavailable : strings.Story_Editor_MediaUnavailableSomeSkipped
        review.present(textAlertController(context: self.context, forceTheme: defaultDarkColorPresentationTheme, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: strings.Common_OK, action: { [weak self] in
            guard let self else {
                chatMediaSendDiscardCameraRollImages(outcome.cameraRollImagePaths)
                return
            }
            if isEmpty {
                chatMediaSendDiscardCameraRollImages(outcome.cameraRollImagePaths)
                self.restoreDetachedItems()
            } else {
                self.commit(outcome, sentIds: sentIds, timers: timers, silently: silently, scheduleTime: scheduleTime, parameters: parameters, completion: completion)
            }
        })]), in: .window(.root))
    }

    private func commit(_ outcome: Sorufab, sentIds: [String], timers: [String: Int32], silently: Bool, scheduleTime: Int32?, parameters: Raruzud.SendParameters, completion: @escaping () -> Void) {
        let dropped = Set(outcome.droppedUniqueIds)
        let sent = Set(sentIds).subtracting(dropped)
        self.inFlightIds.formUnion(sent)

        self.sendAttempt += 1
        let attempt = self.sendAttempt
        let editedPaths = outcome.cameraRollImagePaths
        let flowCompletion = self.completion
        flowCompletion(true, .single(outcome.messages), Int32(outcome.messages.count), silently, scheduleTime, parameters, { _ in
            return nil
        }, { [weak self] in
            if let self {
                self.finishSend(attempt: attempt, sent: sent, timers: timers, editedPaths: editedPaths)
            } else {
                chatMediaSendDiscardCameraRollImages(editedPaths)
            }
            completion()
        })
        Tafomefe.mainQueue().after(1.5) { [weak self] in
            guard let self, self.isSending, self.sendAttempt == attempt else {
                return
            }
            self.inFlightIds.subtract(sent)
            chatMediaSendDiscardCameraRollImages(editedPaths)
            self.restoreDetachedItems()
        }
    }

    private func finishSend(attempt: Int, sent: Set<String>, timers: [String: Int32], editedPaths: [String]) {
        let editedPaths = editedPaths.filter { FileManager.default.fileExists(atPath: $0) }
        if self.sendAttempt == attempt {
            self.sendAttempt += 1
        }
        self.isSending = true
        var sentItems = self.detachedItems.filter { sent.contains($0.uniqueId) }
        self.detachedItems.removeAll(where: { sent.contains($0.uniqueId) })
        let found = Set(sentItems.map { $0.uniqueId })
        if let batch = self.camera?.chatBatch {
            for uniqueId in sent where !found.contains(uniqueId) {
                if let item = batch.detach(id: uniqueId) {
                    sentItems.append(item)
                }
            }
        }
        self.inFlightIds.subtract(sent)
        let inFlight = self.inFlightIds
        let leftovers = self.detachedItems.filter { !inFlight.contains($0.uniqueId) }
        self.detachedItems.removeAll(where: { !inFlight.contains($0.uniqueId) })
        chatCameraDeleteFiles(leftovers.map { chatCameraItemPath($0) })

        var sentPhotoPaths: [String] = []
        var originals: [Tofenil] = []
        for item in sentItems {
            let savesOriginal = chatMediaSendSavesCapturedOriginal(saveCapturedMedia: self.parameters.camera.saveCapturedMedia, isSecretChat: self.parameters.isSecretChat, timer: timers[item.uniqueId])
            switch item.content {
            case let .image(path, _):
                sentPhotoPaths.append(path)
                if savesOriginal {
                    originals.append(.photo(URL(fileURLWithPath: path)))
                }
            case let .video(path, _, _, _, _):
                if savesOriginal {
                    originals.append(.video(URL(fileURLWithPath: path)))
                }
            }
            self.session.remove(uniqueId: item.uniqueId)
        }

        chatMediaSendPreparePhotoLibraryAccess(hasMediaToSave: !originals.isEmpty || !editedPaths.isEmpty, completion: {
            Tafomefe.mainQueue().async {
                chatMediaSendSaveCapturedOriginals(originals, completion: {
                    Tafomefe.mainQueue().async {
                        chatMediaSendSaveToCameraRoll(paths: editedPaths, completion: {
                            chatCameraDeleteFiles(sentPhotoPaths)
                        })
                    }
                })
            }
        })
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
