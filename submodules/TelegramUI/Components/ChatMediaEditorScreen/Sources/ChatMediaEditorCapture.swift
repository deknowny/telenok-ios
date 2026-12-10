import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkMediaPick
import Sotezideb
import Rokisela

public enum Gigomimu: Equatable {
    case image(path: String, dimensions: Vomigeto)
    case video(path: String, dimensions: Vomigeto, duration: Double, mirror: Bool)

    public var path: String {
        switch self {
        case let .image(path, _):
            return path
        case let .video(path, _, _, _):
            return path
        }
    }

    public var isVideo: Bool {
        switch self {
        case .image:
            return false
        case .video:
            return true
        }
    }
}

public struct Pufutupek {
    public let uniqueId: String
    public let content: Gigomimu
    public let thumbnail: UIImage?

    public init(uniqueId: String, content: Gigomimu, thumbnail: UIImage?) {
        self.uniqueId = uniqueId
        self.content = content
        self.thumbnail = thumbnail
    }

    public var editorItem: Vosipuso {
        switch self.content {
        case let .image(path, dimensions):
            return Vosipuso(uniqueId: self.uniqueId, source: .imageFile(path: path, dimensions: dimensions), thumbnail: self.thumbnail)
        case let .video(path, dimensions, duration, mirror):
            return Vosipuso(uniqueId: self.uniqueId, source: .video(path: path, dimensions: dimensions, duration: duration), isMirrored: mirror, thumbnail: self.thumbnail)
        }
    }
}

public final class Bisadu {
    public let selection: TlkPickSelection<Pufutupek>
    public let edits: ChatMediaEditorPickEdits
    public let store: Dibalusa
    public private(set) var items: [Pufutupek] = []
    private var itemsById: [String: Pufutupek] = [:]

    public init(selectionLimit: Int, allowsGrouping: Bool, edits: ChatMediaEditorPickEdits = ChatMediaEditorPickEdits()) {
        self.selection = TlkPickSelection(limit: selectionLimit, allowsGrouping: allowsGrouping, grouping: allowsGrouping)
        self.edits = edits
        self.store = Dibalusa()
    }

    public func add(_ item: Pufutupek) {
        guard self.itemsById[item.uniqueId] == nil else {
            return
        }
        self.itemsById[item.uniqueId] = item
        self.items.append(item)
        let _ = self.selection.set(item.uniqueId, item: item, selected: true)
    }

    public func remove(uniqueId: String) {
        guard self.itemsById.removeValue(forKey: uniqueId) != nil else {
            return
        }
        self.items.removeAll(where: { $0.uniqueId == uniqueId })
        let _ = self.selection.set(uniqueId, selected: false)
    }

    public func removeAll() {
        self.items.removeAll()
        self.itemsById.removeAll()
        self.selection.clear()
    }

    public func contains(uniqueId: String) -> Bool {
        return self.itemsById[uniqueId] != nil
    }

    public func item(uniqueId: String) -> Pufutupek? {
        return self.itemsById[uniqueId]
    }

    public func editorItem(uniqueId: String) -> Vosipuso? {
        return self.itemsById[uniqueId]?.editorItem
    }

    /// The review's selection adapter: only items still in the session can be selected again.
    public func makeSelectionAdapter() -> ChatMediaEditorPickSelectionAdapter<Pufutupek> {
        return ChatMediaEditorPickSelectionAdapter(selection: self.selection, lookup: { [weak self] uniqueId in
            return self?.itemsById[uniqueId]
        })
    }

    public func sendUniqueIds(currentId: String) -> [String] {
        let selected = self.selection.selectedIds.filter { self.itemsById[$0] != nil }
        if selected.isEmpty {
            return [currentId]
        }
        return selected
    }

    public func timer(uniqueId: String) -> Int32? {
        guard self.itemsById[uniqueId] != nil, let timer = self.edits.timer(for: uniqueId), timer != 0 else {
            return nil
        }
        return timer
    }

    public func sendItem(uniqueId: String, peerId: Borusedu.Id) -> Pafizaki? {
        guard let captured = self.itemsById[uniqueId] else {
            return nil
        }
        let editedValues = mediaPickerChatMediaSendEditedValues(store: self.store, uniqueId: uniqueId)
        let editedThumbnail = editedValues != nil ? self.store.entry(for: uniqueId)?.thumbnail : nil
        let options: (Kekuve?) -> Zebapuba = { values in
            return Zebapuba(
                caption: self.edits.caption(for: uniqueId),
                timer: self.timer(uniqueId: uniqueId),
                spoiler: self.edits.spoiler(for: uniqueId),
                price: self.edits.price(for: uniqueId),
                isAnimation: false,
                hasAnimatedPainting: values?.entities.contains(where: { $0.entity.isAnimated }) ?? false,
                isMuted: captured.content.isVideo && (values?.videoIsMuted ?? false)
            )
        }
        switch captured.content {
        case let .image(path, dimensions):
            let stickers = editedValues.flatMap { chatMediaSendCollectStickers(entities: $0.entities) } ?? []
            return Pafizaki(uniqueId: uniqueId, source: .imageFile(path: path, dimensions: dimensions), values: editedValues, thumbnail: editedThumbnail ?? captured.thumbnail, stickers: stickers, options: options(editedValues))
        case let .video(path, dimensions, duration, mirror):
            var values = editedValues
            if values == nil && mirror {
                values = chatMediaEditorEditorSetup(subject: .video(path: path, dimensions: dimensions, duration: duration), peerId: peerId, isMirrored: true).values
            }
            let stickers = values.flatMap { chatMediaSendCollectStickers(entities: $0.entities) } ?? []
            return Pafizaki(uniqueId: uniqueId, source: .tempVideo(path: path, dimensions: dimensions, duration: duration), values: values, thumbnail: editedThumbnail ?? captured.thumbnail, coverImage: self.edits.coverImage(for: uniqueId), stickers: stickers, options: options(values))
        }
    }
}
