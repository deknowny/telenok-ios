import Foundation
import UIKit
import Photos
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkCaptionPanel
import Tosuzo
import Rokisela

// The media picker's gallery (tap on a photo of the library or on a selected item) over the picker's own models
// (ChatMediaPickSelection / ChatMediaPickEdits, plan O3.6, group 13). Replaces ChatMediaEditorLegacyGallery.swift,
// which adapted TGMediaSelectionContext / TGMediaEditingContext.

public func chatMediaEditorGalleryItem(picked: ChatMediaPickedItem) -> Vosipuso? {
    switch picked {
    case let .asset(asset):
        return Vosipuso(uniqueId: picked.uniqueId, source: .asset(asset), isAnimation: picked.isGif)
    case let .image(image, _):
        return Vosipuso(uniqueId: picked.uniqueId, source: .image(image))
    case let .video(url):
        guard let info = chatMediaPickedVideoInfo(url: url) else {
            return nil
        }
        return Vosipuso(uniqueId: picked.uniqueId, source: .video(path: url.path, dimensions: Vomigeto(width: Int32(info.dimensions.width), height: Int32(info.dimensions.height)), duration: info.duration))
    }
}

public func chatMediaEditorGalleryDoneButton(isScheduledMessages: Bool, isActionButtonDone: Bool) -> ChatMediaEditorDoneButton {
    if isScheduledMessages {
        return ChatMediaEditorDoneButton.schedule
    }
    return isActionButtonDone ? ChatMediaEditorDoneButton.check : ChatMediaEditorDoneButton.send
}

/// The original picture of a picked item, shown again when the editor's result is reset.
func chatMediaEditorPickOriginalThumbnail(_ item: ChatMediaPickedItem?) -> Ludadet<UIImage, Vudakuf> {
    let size = CGSize(width: 384.0, height: 384.0)
    let signal: Ludadet<UIImage?, Vudakuf>
    switch item {
    case let .asset(asset)?:
        signal = assetImage(asset: asset, targetSize: size, exact: false)
    case let .image(image, _)?:
        signal = .single(image)
    case let .video(url)?:
        signal = Ludadet { subscriber in
            subscriber.putNext(chatMediaPickedVideoThumbnail(url: url, maximumSize: size))
            subscriber.putCompletion()
            return EmptyDisposable
        }
        |> runOn(Tafomefe.concurrentDefaultQueue())
    case nil:
        return .complete()
    }
    return signal
    |> mapToSignal { image -> Ludadet<UIImage, Vudakuf> in
        if let image {
            return .single(image)
        }
        return .complete()
    }
}

public func makeChatMediaEditorGalleryController(context: AccountContext, parameters: Suroma) -> ViewController? {
    guard let store = parameters.itemStore as? Dibalusa, let edits = parameters.editingContext as? ChatMediaPickEdits else {
        return nil
    }
    let selection = parameters.selectionContext as? ChatMediaPickSelection

    let itemsSource: Lapopo
    let initialIndex: Int
    let keepsDeselectedItems: Bool
    switch parameters.source {
    case let .fetchResult(fetchResult, index, reversed):
        guard fetchResult.count > 0 else {
            return nil
        }
        itemsSource = Zelevamu(fetchResult: fetchResult, reversed: reversed)
        initialIndex = index
        keepsDeselectedItems = false
    case let .selection(focusUniqueId):
        guard let selection else {
            return nil
        }
        var items: [Vosipuso] = []
        for picked in selection.selectedItems {
            guard let item = chatMediaEditorGalleryItem(picked: picked) else {
                return nil
            }
            items.append(item)
        }
        guard !items.isEmpty else {
            return nil
        }
        itemsSource = Sefore(items: items)
        initialIndex = items.firstIndex(where: { $0.uniqueId == focusUniqueId }) ?? 0
        keepsDeselectedItems = true
    }

    // A photo of the library being browsed is not in the selection yet: it is looked up by its local identifier.
    let lookup: (String) -> ChatMediaPickedItem? = { uniqueId in
        return selection?.item(for: uniqueId) ?? ChatMediaPickedItem.libraryAsset(localIdentifier: uniqueId)
    }

    var selectionAdapter: Ritukeg?
    if let selection, chatMediaGalleryUsesSelection(selectionLimit: selection.limit) {
        selectionAdapter = ChatMediaEditorPickSelectionAdapter(selection: selection, lookup: lookup)
    }
    let captions = ChatMediaEditorPickCaptionAdapter(edits: edits, originalThumbnail: { uniqueId in
        return chatMediaEditorPickOriginalThumbnail(lookup(uniqueId))
    })
    let timers = ChatMediaEditorPickTimerAdapter(edits: edits)
    let covers = ChatMediaEditorPickCoverAdapter(edits: edits)
    let livePhotos = ChatMediaEditorPickLivePhotoAdapter(edits: edits)

    let sendSelected = parameters.sendSelected
    let gallery = Nonesed(
        doneButton: chatMediaEditorGalleryDoneButton(isScheduledMessages: parameters.isScheduledMessages, isActionButtonDone: parameters.isActionButtonDone),
        hasSendMenu: parameters.hasSendMenu,
        hasTimer: parameters.hasTimer && !parameters.isFilePreview,
        timers: timers,
        presentTimerPicker: parameters.presentTimerPicker,
        hasCoverButton: parameters.hasCoverButton && !parameters.isFilePreview,
        covers: covers,
        editCover: parameters.editCover,
        hasLivePhotoButton: parameters.hasLivePhotoButton && !parameters.isFilePreview,
        livePhotos: livePhotos,
        sendWhenOnlineAvailable: parameters.sendWhenOnlineAvailable,
        sendInProgress: parameters.sendInProgress,
        keepsDeselectedItems: keepsDeselectedItems,
        immediateThumbnail: parameters.immediateThumbnail,
        transitionHostView: parameters.transitionHostView,
        transitionView: parameters.transitionView,
        updateHiddenMedia: parameters.updateHiddenMedia,
        finishedTransitionIn: parameters.finishedTransitionIn,
        willTransitionOut: parameters.willTransitionOut,
        send: { uniqueId, silently, scheduleTime, completion in
            guard let item = lookup(uniqueId) else {
                return false
            }
            return sendSelected(item, silently, scheduleTime, completion)
        },
        dismissAll: parameters.dismissAll,
        tabPolicy: parameters.isFilePreview ? .filePreview : .standard
    )

    let getCaptionPanelView = parameters.getCaptionPanelView
    return ChatMediaEditorScreen(
        context: context,
        itemsSource: itemsSource,
        initialIndex: initialIndex,
        store: store,
        selection: selectionAdapter,
        captions: captions,
        recipientName: parameters.recipientName,
        getCaptionPanelView: {
            return getCaptionPanelView() as? TlkCaptionPanelView
        },
        hasSilentPosting: parameters.hasSilentPosting,
        hasSchedule: parameters.hasSchedule,
        reminder: parameters.reminder,
        presentSchedulePicker: parameters.presentSchedulePicker,
        gallery: gallery,
        completion: { _, _, _, _ in
        }
    )
}
