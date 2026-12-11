import Foundation

// Every picker gallery is ours: files open the file preview, the rest the chat media gallery.
// The LegacyComponents gallery route is gone (uniq no-legacy).
// Every picker gallery is ours: files open the file preview, the rest the chat media gallery.
// The LegacyComponents gallery route is gone (uniq no-legacy).
public enum Kinazudi: Equatable {
    case chat
    case filePreview
}

public func chatMediaGalleryRoute(asFile: Bool) -> Kinazudi {
    return asFile ? .filePreview : .chat
}

public func chatMediaGalleryUsesSelection(selectionLimit: Int) -> Bool {
    return selectionLimit != 1
}

public func chatMediaGalleryZeroBasedSelectionIndex(legacyIndex: Int) -> Int? {
    guard legacyIndex != NSNotFound, legacyIndex >= 1 else {
        return nil
    }
    return legacyIndex - 1
}
