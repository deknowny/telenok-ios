import Foundation

// The chat attachment Gallery tab embeds the system PHPicker (garvis OD-347) while the selection stays in our
// ChatMediaPickSelection. Both sides hold an ordered list; these pure functions say what each side must change to
// follow the other. Keys are the picker's asset identifiers for items that came from the picker; our other selected items
// (none today, but a camera capture could join) keep their own keys and are never touched.

struct MediaPickerSystemSelectionMove: Equatable {
    var key: String
    // 0-based index in our selection after the move (ChatMediaPickSelection.move takes it zero-based too).
    var index: Int
}

struct MediaPickerSystemSelectionPlan: Equatable {
    // Leave our selection.
    var remove: [String] = []
    // Guzeneli our selection, appended in this order.
    var add: [String] = []
    // Applied in order after remove and add: take the key out and insert it at the index.
    var moves: [MediaPickerSystemSelectionMove] = []

    var isEmpty: Bool {
        return self.remove.isEmpty && self.add.isEmpty && self.moves.isEmpty
    }
}

// Our selection following the picker. `current` is our selection in order, `picker` the picker's, `pickerItems` the keys
// whose item is loaded (a picked asset still loading is not selected on our side yet). Picker items end up in the
// picker's order in the slots picker items hold; other items keep their places.
func mediaPickerSelectionFollowingPicker(current: [String], picker: [String], pickerItems: Set<String>) -> MediaPickerSystemSelectionPlan {
    var plan = MediaPickerSystemSelectionPlan()
    let pickerSet = Set(picker)

    plan.remove = current.filter { pickerItems.contains($0) && !pickerSet.contains($0) }
    let removed = Set(plan.remove)
    var working = current.filter { !removed.contains($0) }

    let present = Set(working)
    plan.add = picker.filter { pickerItems.contains($0) && !present.contains($0) }
    working.append(contentsOf: plan.add)

    var ordered = picker.filter { pickerItems.contains($0) }.makeIterator()
    var target = working
    for index in target.indices where pickerItems.contains(target[index]) {
        if let key = ordered.next() {
            target[index] = key
        }
    }

    for index in target.indices where working[index] != target[index] {
        let key = target[index]
        guard let from = working.firstIndex(of: key) else {
            continue
        }
        working.remove(at: from)
        working.insert(key, at: index)
        plan.moves.append(MediaPickerSystemSelectionMove(key: key, index: index))
    }
    return plan
}

struct MediaPickerSystemPickerPlan: Equatable {
    // Deselect in the picker (PHPickerViewController.deselectAssets).
    var deselect: [String] = []
    // Our selection holds a picker item the picker no longer shows as selected (re-checked in our viewer): the picker
    // has no API to select, so it is created again with `preselected`.
    var reloadWith: [String]?
}

// The picker following our selection (an item unchecked or re-checked in our viewer, the selection cleared after
// sending). Items still loading are left alone: they are in the picker and not yet on our side.
func mediaPickerPickerFollowingSelection(picker: [String], current: [String], pickerItems: Set<String>) -> MediaPickerSystemPickerPlan {
    var plan = MediaPickerSystemPickerPlan()
    let ours = current.filter { pickerItems.contains($0) }
    let oursSet = Set(ours)
    plan.deselect = picker.filter { pickerItems.contains($0) && !oursSet.contains($0) }

    let pickerSet = Set(picker)
    if ours.contains(where: { !pickerSet.contains($0) }) {
        let loading = picker.filter { !pickerItems.contains($0) }
        plan.reloadWith = ours + loading
    }
    return plan
}

// Which pickers show the system PHPicker: the chat attachment Gallery tab (`.assets(nil, .default)`: the chat and
// story-reply attachment menus, editing a message's media) and the story camera's gallery (`.assets(nil, .story)`, a tap
// opens the story editor) on iOS 17+ (ordered continuous selection, deselecting by API and trait overrides need it).
// A story collage keeps our grid, and so does a chat where both photos and videos are banned (our grid shows the ban).
// iOS 15–16 keep our grid.
func mediaPickerUsesSystemPicker(isChatAttachment: Bool, isStoryCamera: Bool = false, isGlass: Bool, forCollage: Bool, photosBanned: Bool, videosBanned: Bool, isSystemPickerAvailable: Bool) -> Bool {
    return isSystemPickerAvailable && (isChatAttachment || isStoryCamera) && isGlass && !forCollage && !(photosBanned && videosBanned)
}

// What a picked item is loaded as without library access (garvis OD-347): its item provider's file representation, so an
// animated or moving original never turns into a still picture. Decided from the provider's registeredTypeIdentifiers.
enum MediaPickerSystemItemKind: Equatable {
    // A GIF file: converted to an mp4 animation and sent as a GIF (animation), like a GIF from the library.
    case gif
    // A Live Photo: its paired video, sent as a video.
    case livePhoto
    // A video file.
    case video
    // A still image.
    case photo
    // Nothing we can send.
    case none
}

private let mediaPickerGifTypes: Set<String> = [tlkLit("x3maf2zjv2wnwjikx7bmbx32cyhb4")]
private let mediaPickerLivePhotoTypes: Set<String> = ["com.apple.live-photo", "com.apple.live-photo-bundle", "com.apple.private.live-photo-bundle"]
private let mediaPickerMovieTypes: Set<String> = [
    "public.movie", "public.video", "public.audiovisual-content", "com.apple.quicktime-movie", "public.mpeg-4", "public.mpeg",
    "com.apple.m4v-video", "public.avi", "public.3gpp", "public.3gpp2", "public.hevc"
]

// GIF before Live Photo before video before still: a GIF and a Live Photo also offer a still image representation.
func mediaPickerSystemItemKind(typeIdentifiers: [String]) -> MediaPickerSystemItemKind {
    let types = Set(typeIdentifiers.map { $0.lowercased() })
    if !types.isDisjoint(with: mediaPickerGifTypes) {
        return .gif
    }
    if !types.isDisjoint(with: mediaPickerLivePhotoTypes) {
        return .livePhoto
    }
    if !types.isDisjoint(with: mediaPickerMovieTypes) {
        return .video
    }
    if types.isEmpty {
        return .none
    }
    return .photo
}

// The system camera's media types next to the system picker (UIImagePickerController.mediaTypes): what the camera offers,
// less what the chat bans. Empty when both are banned (the picker is not shown then).
func mediaPickerSystemCameraMediaTypes(available: [String], photosBanned: Bool, videosBanned: Bool) -> [String] {
    var types: [String] = []
    if !photosBanned, available.contains("public.image") {
        types.append("public.image")
    }
    if !videosBanned, available.contains("public.movie") {
        types.append("public.movie")
    }
    return types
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
