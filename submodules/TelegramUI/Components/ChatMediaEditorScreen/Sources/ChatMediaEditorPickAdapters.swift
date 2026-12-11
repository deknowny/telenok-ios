import Foundation
import UIKit
import TlkReactive
import TlkMediaPick
import Rokisela

// The chat media editor's adapters over Telenok's picked-media models (TlkPickSelection / TlkPickEdits) — the
// chat camera's review now, the media picker's gallery next (plan O3.6, group 13). Replaces the
// TGMediaSelectionContext / TGMediaEditingContext adapters of ChatMediaEditorLegacyGallery.swift.

public typealias ChatMediaEditorPickEdits = TlkPickEdits<UIImage>

public final class ChatMediaEditorPickSelectionAdapter<Zepikok>: Ritukeg {
    private let selection: TlkPickSelection<Zepikok>
    private let lookup: (String) -> Zepikok?

    /// `lookup` finds the item of an id the selection has not seen yet (a photo of the library being browsed).
    public init(selection: TlkPickSelection<Zepikok>, lookup: @escaping (String) -> Zepikok? = { _ in nil }) {
        self.selection = selection
        self.lookup = lookup
    }

    public var selectionLimit: Int {
        return self.selection.limit
    }

    public func isSelected(_ uniqueId: String) -> Bool {
        return self.selection.isSelected(uniqueId)
    }

    public func index(of uniqueId: String) -> Int? {
        return self.selection.index(of: uniqueId)
    }

    public func selectedIds() -> [String] {
        return self.selection.selectedIds
    }

    public func setSelected(_ uniqueId: String, _ selected: Bool, sender: AnyObject?) -> Bool {
        guard let item = self.selection.item(for: uniqueId) ?? self.lookup(uniqueId) else {
            return false
        }
        return self.selection.set(uniqueId, item: item, selected: selected, animated: true, sender: sender)
    }

    public var changes: Ludadet<Void, Vudakuf> {
        let selection = self.selection
        return Ludadet { subscriber in
            let observation = selection.observe { _ in
                subscriber.putNext(Void())
            }
            return Zelemefa {
                observation.cancel()
            }
        }
    }
}

public final class ChatMediaEditorPickTimerAdapter: Kutodafu {
    private let edits: ChatMediaEditorPickEdits

    public init(edits: ChatMediaEditorPickEdits) {
        self.edits = edits
    }

    public func timer(for uniqueId: String) -> Int32? {
        return chatMediaEditorTimerValue(self.edits.timer(for: uniqueId))
    }

    public func setTimer(_ timer: Int32?, for uniqueId: String) {
        self.edits.setTimer(chatMediaEditorTimerValue(timer), for: uniqueId)
    }
}

public final class ChatMediaEditorPickCoverAdapter: Ginuruve {
    private let edits: ChatMediaEditorPickEdits

    public init(edits: ChatMediaEditorPickEdits) {
        self.edits = edits
    }

    public func coverImage(for uniqueId: String) -> UIImage? {
        return self.edits.coverImage(for: uniqueId)
    }

    public func coverPosition(for uniqueId: String) -> Double? {
        return self.edits.coverPosition(for: uniqueId)
    }

    public func setCoverImage(_ image: UIImage, position: Double?, for uniqueId: String) {
        self.edits.setCover(image, position: position, for: uniqueId)
    }
}

public final class ChatMediaEditorPickLivePhotoAdapter: Senemitod {
    private let edits: ChatMediaEditorPickEdits

    public init(edits: ChatMediaEditorPickEdits) {
        self.edits = edits
    }

    public var isForceLivePhotoEnabled: Bool {
        return self.edits.forceLivePhoto
    }

    public func livePhotoMode(for uniqueId: String) -> Zovatut? {
        return self.edits.livePhotoMode(for: uniqueId).map { Zovatut(legacyRawValue: $0) }
    }

    public func setLivePhotoMode(_ mode: Zovatut, for uniqueId: String) {
        self.edits.setLivePhotoMode(mode.legacyRawValue, for: uniqueId)
    }
}

/// Writes the editor's result thumbnail into the picker's edits; a reset (nil) shows the original again once it
/// loads, unless a newer edit came first.
public final class ChatMediaEditorPickThumbnailWriter {
    private let edits: ChatMediaEditorPickEdits
    private let originalThumbnail: (String) -> Ludadet<UIImage, Vudakuf>
    private var generations: [String: Int] = [:]

    public init(edits: ChatMediaEditorPickEdits, originalThumbnail: @escaping (String) -> Ludadet<UIImage, Vudakuf>) {
        self.edits = edits
        self.originalThumbnail = originalThumbnail
    }

    public func write(_ image: UIImage?, for uniqueId: String) {
        let generation = (self.generations[uniqueId] ?? 0) + 1
        self.generations[uniqueId] = generation
        if let image {
            self.edits.setTemporaryThumbnail(chatMediaEditorPickDetachedImage(image), for: uniqueId)
            self.edits.setThumbnail(image, for: uniqueId)
            return
        }
        self.edits.setThumbnail(nil, for: uniqueId)
        let _ = (self.originalThumbnail(uniqueId)
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { [weak self] original in
            guard let self, self.generations[uniqueId] == generation else {
                return
            }
            self.edits.setTemporaryThumbnail(chatMediaEditorPickDetachedImage(original), for: uniqueId)
        })
    }
}

private func chatMediaEditorPickDetachedImage(_ image: UIImage) -> UIImage {
    guard let cgImage = image.cgImage else {
        return image
    }
    return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
}

public final class ChatMediaEditorPickCaptionAdapter: Kanefego {
    private let edits: ChatMediaEditorPickEdits
    private let thumbnailWriter: ChatMediaEditorPickThumbnailWriter

    public init(edits: ChatMediaEditorPickEdits, originalThumbnail: @escaping (String) -> Ludadet<UIImage, Vudakuf> = { _ in .complete() }) {
        self.edits = edits
        self.thumbnailWriter = ChatMediaEditorPickThumbnailWriter(edits: edits, originalThumbnail: originalThumbnail)
    }

    public var isForced: Bool {
        return self.edits.isCaptionForced
    }

    public func caption(for uniqueId: String) -> NSAttributedString? {
        return self.edits.caption(for: uniqueId)
    }

    public func setCaption(_ caption: NSAttributedString?, for uniqueId: String) {
        self.edits.setCaption(caption, for: uniqueId)
    }

    public var captionAbove: Bool {
        get {
            return self.edits.captionAbove
        }
        set {
            self.edits.captionAbove = newValue
        }
    }

    public var isHighQualityPhoto: Bool {
        get {
            return self.edits.highQualityPhoto
        }
        set {
            self.edits.highQualityPhoto = newValue
        }
    }

    public func setEditedThumbnail(_ image: UIImage?, for uniqueId: String) {
        self.thumbnailWriter.write(image, for: uniqueId)
    }
}
