import XCTest

final class MediaPickerSystemPickerSyncTests: XCTestCase {
    // Applies a plan the way MediaPickerSystemPicker does on ChatMediaPickSelection.
    private func apply(_ plan: MediaPickerSystemSelectionPlan, to current: [String]) -> [String] {
        var result = current.filter { !plan.remove.contains($0) }
        result.append(contentsOf: plan.add)
        for move in plan.moves {
            if let from = result.firstIndex(of: move.key) {
                result.remove(at: from)
                result.insert(move.key, at: move.index)
            }
        }
        return result
    }

    func testPickingAppendsInPickerOrder() {
        let plan = mediaPickerSelectionFollowingPicker(current: [], picker: ["a", "b"], pickerItems: ["a", "b"])
        XCTAssertEqual(plan.add, ["a", "b"])
        XCTAssertEqual(plan.remove, [])
        XCTAssertEqual(plan.moves, [])
        XCTAssertEqual(self.apply(plan, to: []), ["a", "b"])
    }

    func testUnpickingRemoves() {
        let plan = mediaPickerSelectionFollowingPicker(current: ["a", "b", "c"], picker: ["a", "c"], pickerItems: ["a", "b", "c"])
        XCTAssertEqual(plan.remove, ["b"])
        XCTAssertEqual(plan.add, [])
        XCTAssertEqual(self.apply(plan, to: ["a", "b", "c"]), ["a", "c"])
    }

    func testSameSelectionIsANoOp() {
        let plan = mediaPickerSelectionFollowingPicker(current: ["a", "b"], picker: ["a", "b"], pickerItems: ["a", "b"])
        XCTAssertTrue(plan.isEmpty)
    }

    func testItemStillLoadingWaitsAndKeepsItsPlaceWhenLoaded() {
        // "a" loads after "b": b joins first, then a is put before it.
        let first = mediaPickerSelectionFollowingPicker(current: [], picker: ["a", "b"], pickerItems: ["b"])
        XCTAssertEqual(first.add, ["b"])
        XCTAssertEqual(self.apply(first, to: []), ["b"])

        let second = mediaPickerSelectionFollowingPicker(current: ["b"], picker: ["a", "b"], pickerItems: ["a", "b"])
        XCTAssertEqual(second.add, ["a"])
        XCTAssertEqual(second.moves, [MediaPickerSystemSelectionMove(key: "a", index: 0)])
        XCTAssertEqual(self.apply(second, to: ["b"]), ["a", "b"])
    }

    func testReorderFollowsPicker() {
        let plan = mediaPickerSelectionFollowingPicker(current: ["a", "b", "c"], picker: ["c", "a", "b"], pickerItems: ["a", "b", "c"])
        XCTAssertEqual(self.apply(plan, to: ["a", "b", "c"]), ["c", "a", "b"])
    }

    func testOtherItemsKeepTheirPlaces() {
        // "x" is not from the picker (e.g. a camera capture): untouched, picker items fill the other slots in order.
        let current = ["a", "x", "b"]
        let plan = mediaPickerSelectionFollowingPicker(current: current, picker: ["b", "a", "c"], pickerItems: ["a", "b", "c"])
        XCTAssertFalse(plan.remove.contains("x"))
        XCTAssertEqual(self.apply(plan, to: current), ["b", "x", "a", "c"])
    }

    func testEmptyPickerClearsOnlyPickerItems() {
        let plan = mediaPickerSelectionFollowingPicker(current: ["a", "x"], picker: [], pickerItems: ["a"])
        XCTAssertEqual(plan.remove, ["a"])
        XCTAssertEqual(self.apply(plan, to: ["a", "x"]), ["x"])
    }

    func testUncheckedInOurViewerIsDeselectedInPicker() {
        let plan = mediaPickerPickerFollowingSelection(picker: ["a", "b"], current: ["a"], pickerItems: ["a", "b"])
        XCTAssertEqual(plan.deselect, ["b"])
        XCTAssertNil(plan.reloadWith)
    }

    func testClearedSelectionDeselectsLoadedOnly() {
        // "c" is still loading: it stays picked in the picker.
        let plan = mediaPickerPickerFollowingSelection(picker: ["a", "b", "c"], current: [], pickerItems: ["a", "b"])
        XCTAssertEqual(plan.deselect, ["a", "b"])
        XCTAssertNil(plan.reloadWith)
    }

    func testRecheckedInOurViewerReloadsPickerWithOurOrder() {
        // b was unchecked (deselected in the picker) and checked again in our viewer; c is still loading.
        let plan = mediaPickerPickerFollowingSelection(picker: ["a", "c"], current: ["a", "b"], pickerItems: ["a", "b"])
        XCTAssertEqual(plan.deselect, [])
        XCTAssertEqual(plan.reloadWith, ["a", "b", "c"])
    }

    func testMatchingSidesNeedNothing() {
        let plan = mediaPickerPickerFollowingSelection(picker: ["a", "b"], current: ["a", "b"], pickerItems: ["a", "b"])
        XCTAssertEqual(plan, MediaPickerSystemPickerPlan())
    }

    func testRoundTripAfterPickerChangeIsStable() {
        // After our selection follows the picker, the picker has nothing to follow back.
        let current = ["a", "b"]
        let picker = ["b", "c"]
        let items: Set<String> = ["a", "b", "c"]
        let ours = self.apply(mediaPickerSelectionFollowingPicker(current: current, picker: picker, pickerItems: items), to: current)
        XCTAssertEqual(ours, ["b", "c"])
        XCTAssertEqual(mediaPickerPickerFollowingSelection(picker: picker, current: ours, pickerItems: items), MediaPickerSystemPickerPlan())
    }

    func testOnlyTheChatAttachmentOnIos17UsesTheSystemPicker() {
        XCTAssertTrue(mediaPickerUsesSystemPicker(isChatAttachment: true, isGlass: true, forCollage: false, photosBanned: false, videosBanned: false, isSystemPickerAvailable: true))
        XCTAssertTrue(mediaPickerUsesSystemPicker(isChatAttachment: true, isGlass: true, forCollage: false, photosBanned: true, videosBanned: false, isSystemPickerAvailable: true))
        XCTAssertFalse(mediaPickerUsesSystemPicker(isChatAttachment: true, isGlass: true, forCollage: false, photosBanned: true, videosBanned: true, isSystemPickerAvailable: true))
        XCTAssertFalse(mediaPickerUsesSystemPicker(isChatAttachment: true, isGlass: true, forCollage: false, photosBanned: false, videosBanned: false, isSystemPickerAvailable: false))
        XCTAssertFalse(mediaPickerUsesSystemPicker(isChatAttachment: false, isGlass: true, forCollage: false, photosBanned: false, videosBanned: false, isSystemPickerAvailable: true))
        XCTAssertFalse(mediaPickerUsesSystemPicker(isChatAttachment: true, isGlass: true, forCollage: true, photosBanned: false, videosBanned: false, isSystemPickerAvailable: true))
        XCTAssertFalse(mediaPickerUsesSystemPicker(isChatAttachment: true, isGlass: false, forCollage: false, photosBanned: false, videosBanned: false, isSystemPickerAvailable: true))
        XCTAssertTrue(mediaPickerUsesSystemPicker(isChatAttachment: false, isStoryCamera: true, isGlass: true, forCollage: false, photosBanned: false, videosBanned: false, isSystemPickerAvailable: true))
        XCTAssertFalse(mediaPickerUsesSystemPicker(isChatAttachment: false, isStoryCamera: true, isGlass: true, forCollage: true, photosBanned: false, videosBanned: false, isSystemPickerAvailable: true))
        XCTAssertFalse(mediaPickerUsesSystemPicker(isChatAttachment: false, isStoryCamera: true, isGlass: true, forCollage: false, photosBanned: false, videosBanned: false, isSystemPickerAvailable: false))
    }

    // Without library access a picked item is loaded by its provider's types: nothing animated or moving goes as a still.
    func testItemKindFromProviderTypes() {
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["com.compuserve.gif"]), .gif)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["public.jpeg", "com.compuserve.gif"]), .gif)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["com.apple.quicktime-movie"]), .video)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["public.mpeg-4"]), .video)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["com.apple.private.live-photo-bundle", "public.heic"]), .livePhoto)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["public.heic", "com.apple.live-photo"]), .livePhoto)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["public.jpeg"]), .photo)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["public.heic"]), .photo)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: ["public.png"]), .photo)
        XCTAssertEqual(mediaPickerSystemItemKind(typeIdentifiers: []), .none)
    }

    // A system camera shot joins our selection under a non-picker key: picker changes keep it in place, and the picker is
    // never asked to deselect or reload for it.
    func testCameraShotIsKeptAcrossPickerChanges() {
        let shot = "\u{1}image:1"
        let current = ["a", shot]
        let items: Set<String> = ["a", "b"]
        let ours = self.apply(mediaPickerSelectionFollowingPicker(current: current, picker: ["a", "b"], pickerItems: items), to: current)
        XCTAssertEqual(ours, ["a", shot, "b"])
        XCTAssertEqual(mediaPickerPickerFollowingSelection(picker: ["a", "b"], current: ours, pickerItems: items), MediaPickerSystemPickerPlan())
        let cleared = self.apply(mediaPickerSelectionFollowingPicker(current: ours, picker: [], pickerItems: items), to: ours)
        XCTAssertEqual(cleared, [shot])
    }

    func testCameraMediaTypesFollowTheChatBans() {
        let available = ["public.image", "public.movie"]
        XCTAssertEqual(mediaPickerSystemCameraMediaTypes(available: available, photosBanned: false, videosBanned: false), ["public.image", "public.movie"])
        XCTAssertEqual(mediaPickerSystemCameraMediaTypes(available: available, photosBanned: true, videosBanned: false), ["public.movie"])
        XCTAssertEqual(mediaPickerSystemCameraMediaTypes(available: available, photosBanned: false, videosBanned: true), ["public.image"])
        XCTAssertEqual(mediaPickerSystemCameraMediaTypes(available: ["public.image"], photosBanned: false, videosBanned: false), ["public.image"])
        XCTAssertEqual(mediaPickerSystemCameraMediaTypes(available: [], photosBanned: false, videosBanned: false), [])
    }
}
