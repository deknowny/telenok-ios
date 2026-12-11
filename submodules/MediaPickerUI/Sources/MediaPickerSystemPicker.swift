import Foundation
import UIKit
import Photos
import PhotosUI
import UniformTypeIdentifiers
import TlkReactive
import TlkMediaPick
import Rokisela
import TlkCanvas

// garvis OD-347: the chat attachment Gallery tab is the system PHPicker, embedded under our header. It needs no photo
// library permission: what the user picks reaches us as item providers (or, when the app already has full library access,
// as PHAssets). The selection stays in our ChatMediaPickSelection, so our caption, strip of selected thumbnails, viewer,
// editor and send path work as before; MediaPickerSystemPickerSync.swift keeps the two sides in step.
// Ported from telenok-main 9c25a364c2 / 0cd6be2615 / 516424c772 (MediaPickerSystemPicker.swift over TGMediaSelectionContext)
// onto ChatMediaPickSelection / ChatMediaPickedItem (plan O3.6).
@available(iOS 17.0, *)
final class MediaPickerSystemPicker: NSObject, PHPickerViewControllerDelegate {
    private weak var parent: UIViewController?
    private let selection: ChatMediaPickSelection
    private let edits: ChatMediaPickEdits
    private let filter: PHPickerFilter
    private let selectionLimit: Int

    let containerView: MediaPickerSystemPickerContainerView
    let strip: MediaPickerSelectedStripView
    private(set) var picker: PHPickerViewController

    // The picker's selection in order, as it last reported it or as we changed it.
    private var pickerSelection: [String] = []
    // Loaded items by the picker's asset identifier, and that identifier by the item's uniqueId.
    private var items: [String: ChatMediaPickedItem] = [:]
    private var keyByUniqueId: [String: String] = [:]
    private var loading = Set<String>()
    private var isDark: Bool
    // Fixed for the picker's life: full library access takes picked items from the library (GIF, Live Photo and iCloud
    // originals as our grid had them), anything else (none, limited) from the item providers. PhotoKit is only read with
    // full access, so nothing asks for access.
    private let usesLibrary: Bool

    // Opens our full-screen viewer of the selection focused on the item (thumbnail for the transition when known).
    var openItem: ((ChatMediaPickedItem, UIImage?) -> Void)?
    // The story camera's gallery: a tapped item is handed over at once (to the story editor, as a tap on our grid did)
    // and unchecked again; our selection, strip and viewer are not used. Set only with `picksSingleItem`.
    var picked: ((ChatMediaPickedItem) -> Void)?
    private let picksSingleItem: Bool

    init(selection: ChatMediaPickSelection, edits: ChatMediaPickEdits, filter: PHPickerFilter, isDark: Bool, picksSingleItem: Bool = false) {
        self.selection = selection
        self.edits = edits
        self.filter = filter
        self.picksSingleItem = picksSingleItem
        self.selectionLimit = picksSingleItem ? 1 : max(0, selection.limit)
        self.isDark = isDark
        self.usesLibrary = PHPhotoLibrary.authorizationStatus(for: .readWrite) == .authorized

        self.containerView = MediaPickerSystemPickerContainerView()
        self.containerView.clipsToBounds = true
        self.strip = MediaPickerSelectedStripView()

        var preselected: [String] = []
        for item in selection.selectedItems where !picksSingleItem {
            if let asset = item.phAsset {
                preselected.append(asset.localIdentifier)
            }
        }
        self.picker = MediaPickerSystemPicker.makePicker(filter: filter, selectionLimit: self.selectionLimit, preselected: preselected)

        super.init()

        // Items already selected when the tab opens (only possible with library access) are picker items too.
        for item in selection.selectedItems where !picksSingleItem {
            if let asset = item.phAsset {
                self.register(item, key: asset.localIdentifier)
            }
        }
        self.pickerSelection = preselected

        self.picker.delegate = self
        self.applyAppearance(to: self.picker)
        self.strip.tapped = { [weak self] uniqueId, thumbnail in
            self?.openSelected(uniqueId: uniqueId, thumbnail: thumbnail)
        }
    }

    private static func makePicker(filter: PHPickerFilter, selectionLimit: Int, preselected: [String]) -> PHPickerViewController {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = filter
        configuration.selectionLimit = selectionLimit
        configuration.selection = .continuousAndOrdered
        configuration.mode = .default
        configuration.edgesWithoutContentMargins = .all
        // Our header, caption and send button replace the system bars, search, album navigation and staging area.
        configuration.disabledCapabilities = [.search, .collectionNavigation, .selectionActions, .stagingArea]
        configuration.preferredAssetRepresentationMode = .current
        configuration.preselectedAssetIdentifiers = preselected
        return PHPickerViewController(configuration: configuration)
    }

    // The picker is embedded only once our container is in the window. Out of a window a view has no safe area, so an
    // earlier embed let the remote picker lay out its grid without our header and bottom insets and keep that scroll
    // position when they arrived: the grid started under our header, as if the sheet were expanded (owner hub 16607;
    // every open after a process's first on the iOS 27.2 simulator).
    func attach(to parent: UIViewController) {
        self.parent = parent
        if self.containerView.window != nil {
            self.embed(self.picker, in: parent)
        } else {
            self.containerView.movedToWindow = { [weak self] in
                guard let self, let parent = self.parent, self.picker.parent == nil else {
                    return
                }
                self.containerView.movedToWindow = nil
                self.embed(self.picker, in: parent)
            }
        }
    }

    // Where the picker view starts in our container: below our header, by frame rather than a top safe inset (on a
    // cold open the remote picker drew its grid under our header before the inset reached it, then slid it down).
    private var pickerTopInset: CGFloat = 0.0
    // The picker view's own height, kept independent of the container's. The container is clipped to end at the top of
    // the strip of selected items (so the opaque strip is never a sibling in front of the out-of-process picker's
    // hosted view). Without the strip the view runs past the sheet's visible bottom, hidden by its bottom inset; with
    // the strip it ends where its grid ends (no bottom inset), so the grid area — and with it the column count — is
    // the same either way while most of the view stays visible (MediaPickerScreen.updateSystemPicker).
    private var pickerHeight: CGFloat = 0.0
    // Whether the last layout showed the strip: the layout that shows or hides it changes the geometry in one step.
    var stripShownInLayout = false

    func updatePickerGeometry(topInset: CGFloat, height: CGFloat) {
        if self.pickerTopInset != topInset || self.pickerHeight != height {
            self.pickerTopInset = topInset
            self.pickerHeight = height
            if self.picker.parent != nil {
                self.picker.view.frame = self.pickerFrame()
            }
        }
    }

    private func pickerFrame() -> CGRect {
        return CGRect(x: 0.0, y: self.pickerTopInset, width: self.containerView.bounds.width, height: self.pickerHeight)
    }

    private func embed(_ picker: PHPickerViewController, in parent: UIViewController) {
        parent.addChild(picker)
        picker.view.frame = self.pickerFrame()
        // The height is driven from the layout (updatePickerGeometry), not the clipped container, so autoresizing must
        // never resize the picker view when the container shrinks to the strip — that would re-lay out the grid.
        picker.view.autoresizingMask = [.flexibleWidth]
        self.containerView.addSubview(picker.view)
        picker.didMove(toParent: parent)
    }

    // The picker draws in another process: its colours follow only our traits. The elevated level turns the dark
    // systemBackground into the grey of our sheet (the prototype's bg=3, garvis OD-347).
    private func applyAppearance(to picker: PHPickerViewController) {
        picker.overrideUserInterfaceStyle = self.isDark ? .dark : .light
        picker.traitOverrides.userInterfaceLevel = .elevated
    }

    func updateAppearance(isDark: Bool, sheetColor: UIColor) {
        if self.isDark != isDark {
            self.isDark = isDark
            self.applyAppearance(to: self.picker)
        }
        // Shown until the remote picker draws, so the sheet does not flash black.
        self.picker.view.backgroundColor = sheetColor
        self.containerView.backgroundColor = sheetColor
        self.strip.backgroundColor = sheetColor
    }

    var hasSelection: Bool {
        return !self.selection.isEmpty
    }

    // MARK: Picker → our selection

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        // With continuous selection this comes on every change, with the whole selection in order.
        var identifiers: [String] = []
        var providers: [String: NSItemProvider] = [:]
        for result in results {
            if let identifier = result.assetIdentifier {
                identifiers.append(identifier)
                providers[identifier] = result.itemProvider
            }
        }
        Tafomefe.mainQueue().async { [weak self, weak picker] in
            guard let self, let picker, picker === self.picker else {
                return
            }
            self.pickerSelection = identifiers
            if self.picksSingleItem {
                // One item at a time (selection limit 1): load the tapped one, then hand it over (`loaded`).
                for identifier in identifiers where !self.loading.contains(identifier) {
                    if let provider = providers[identifier] {
                        self.load(identifier, provider: provider)
                    }
                }
                return
            }
            for identifier in identifiers where self.items[identifier] == nil && !self.loading.contains(identifier) {
                if let provider = providers[identifier] {
                    self.load(identifier, provider: provider)
                }
            }
            self.applyPickerSelection()
        }
    }

    private func load(_ identifier: String, provider: NSItemProvider) {
        self.loading.insert(identifier)
        let finish: (ChatMediaPickedItem?) -> Void = { [weak self] item in
            Tafomefe.mainQueue().async {
                self?.loaded(identifier, item: item)
            }
        }
        if self.usesLibrary {
            // Full access: the original from the library, as our grid had it (GIF, Live Photo, iCloud originals).
            finish(ChatMediaPickedItem.libraryAsset(localIdentifier: identifier))
            return
        }
        if self.picksSingleItem, PHPhotoLibrary.authorizationStatus(for: .readWrite) == .limited, let item = ChatMediaPickedItem.libraryAsset(localIdentifier: identifier) {
            // Limited access to an item the user shared with us: its PHAsset, as the story editor got from our grid
            // (fetching asks for nothing with access decided; outside the shared items there is no asset).
            finish(item)
            return
        }
        // No access: the provider's own representation, so nothing animated or moving is sent as a still picture.
        var kind = mediaPickerSystemItemKind(typeIdentifiers: provider.registeredTypeIdentifiers)
        if kind != .gif && kind != .video && provider.canLoadObject(ofClass: PHLivePhoto.self) {
            kind = .livePhoto
        }
        if self.picksSingleItem && (kind == .gif || kind == .livePhoto) {
            // The story editor takes a GIF or a Live Photo as the still picture, as it took such a library asset.
            kind = .photo
        }
        switch kind {
        case .gif:
            let _ = provider.loadFileRepresentation(forTypeIdentifier: UTType.gif.identifier) { url, _ in
                // Read before returning: the file is removed afterwards. Converted like a GIF from the library.
                guard let url, let data = try? Data(contentsOf: url) else {
                    finish(nil)
                    return
                }
                MediaPickerSystemPicker.convertGif(data, completion: finish)
            }
        case .video:
            let _ = provider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { url, _ in
                // The file is removed when this returns: keep a copy for the editor and the send path.
                guard let url, let copy = mediaPickerCopyToTemporaryDirectory(url) else {
                    finish(nil)
                    return
                }
                finish(.video(copy))
            }
        case .livePhoto:
            let _ = provider.loadObject(ofClass: PHLivePhoto.self) { object, _ in
                guard let livePhoto = object as? PHLivePhoto else {
                    finish(nil)
                    return
                }
                MediaPickerSystemPicker.writePairedVideo(of: livePhoto, completion: finish)
            }
        case .photo:
            if provider.canLoadObject(ofClass: UIImage.self) {
                let _ = provider.loadObject(ofClass: UIImage.self) { object, _ in
                    if let image = object as? UIImage {
                        finish(.image(image, id: chatMediaPickedImageId(image)))
                    } else {
                        finish(nil)
                    }
                }
            } else {
                finish(nil)
            }
        case .none:
            finish(nil)
        }
    }

    // An mp4 animation written where ChatMediaSend's GIF converter looks for its result, so the send path takes it as an
    // already converted GIF (the animation preset, sent as a GIF) without reading the library.
    private static func convertGif(_ data: Data, completion: @escaping (ChatMediaPickedItem?) -> Void) {
        let identifier = "system-picker-gif:" + UUID().uuidString
        let outputPath = chatMediaSendConvertedGifPath(identifier: identifier)
        let _ = (chatMediaSendConvertGifData(data, outputPath: outputPath)
        |> take(1)).start(next: { converted in
            guard let converted else {
                completion(nil)
                return
            }
            let url = URL(fileURLWithPath: converted.path)
            MediaPickerSystemPickedGifs.shared.register(path: url.path, identifier: identifier)
            completion(.video(url))
        })
    }

    // A Live Photo picked without library access: its paired video (motion and sound) goes as a video. If it cannot be
    // read the item is dropped rather than sent as a still.
    private static func writePairedVideo(of livePhoto: PHLivePhoto, completion: @escaping (ChatMediaPickedItem?) -> Void) {
        guard let resource = PHAssetResource.assetResources(for: livePhoto).first(where: { $0.type == .pairedVideo || $0.type == .fullSizePairedVideo }) else {
            completion(nil)
            return
        }
        let target = mediaPickerTemporaryFileURL(pathExtension: "mov")
        let options = PHAssetResourceRequestOptions()
        options.isNetworkAccessAllowed = true
        PHAssetResourceManager.default().writeData(for: resource, toFile: target, options: options, completionHandler: { error in
            completion(error == nil ? .video(target) : nil)
        })
    }

    private func loaded(_ identifier: String, item: ChatMediaPickedItem?) {
        self.loading.remove(identifier)
        if self.picksSingleItem {
            // Unchecked at once: the picker stays as it was when the editor is closed and the gallery comes back.
            let wasSelected = self.pickerSelection.contains(identifier)
            if wasSelected {
                self.pickerSelection.removeAll(where: { $0 == identifier })
                self.picker.deselectAssets(withIdentifiers: [identifier])
            }
            if wasSelected, let item {
                self.picked?(item)
            }
            return
        }
        guard let item else {
            // Unreadable: drop it from the picker too, so both sides show the same selection.
            if self.pickerSelection.contains(identifier) {
                self.pickerSelection.removeAll(where: { $0 == identifier })
                self.picker.deselectAssets(withIdentifiers: [identifier])
            }
            return
        }
        self.register(item, key: identifier)
        self.applyPickerSelection()
    }

    private func register(_ item: ChatMediaPickedItem, key: String) {
        self.items[key] = item
        self.keyByUniqueId[item.uniqueId] = key
    }

    // Our selection in order as keys (picker identifiers for picker items, "\u{1}" + uniqueId for the rest, such as a
    // camera shot) and the selected items by key.
    private func currentSelection() -> (keys: [String], items: [String: ChatMediaPickedItem]) {
        var keys: [String] = []
        var itemsByKey: [String: ChatMediaPickedItem] = [:]
        for uniqueId in self.selection.selectedIds {
            guard let item = self.selection.item(for: uniqueId) else {
                continue
            }
            let key = self.keyByUniqueId[uniqueId] ?? "\u{1}" + uniqueId
            keys.append(key)
            itemsByKey[key] = item
        }
        return (keys, itemsByKey)
    }

    private func applyPickerSelection() {
        let current = self.currentSelection()
        let plan = mediaPickerSelectionFollowingPicker(current: current.keys, picker: self.pickerSelection, pickerItems: Set(self.items.keys))
        for key in plan.remove {
            if let item = current.items[key] {
                let _ = self.selection.set(item.uniqueId, item: item, selected: false, animated: true, sender: nil)
            }
        }
        for key in plan.add {
            if let item = self.items[key] {
                let _ = self.selection.set(item.uniqueId, item: item, selected: true, animated: true, sender: nil)
            }
        }
        for move in plan.moves {
            // ChatMediaPickSelection's indices are zero-based, as the plan's.
            if let item = self.items[move.key] ?? current.items[move.key], self.selection.isSelected(item.uniqueId) {
                self.selection.move(item.uniqueId, to: move.index)
            }
        }
    }

    // MARK: Our selection → picker

    // Our selection changed (in the picker's echo, our viewer, a camera shot, or cleared after sending).
    func selectionChanged() {
        let current = self.currentSelection()
        let plan = mediaPickerPickerFollowingSelection(picker: self.pickerSelection, current: current.keys, pickerItems: Set(self.items.keys))
        if !plan.deselect.isEmpty {
            let deselected = Set(plan.deselect)
            self.pickerSelection.removeAll(where: { deselected.contains($0) })
            self.picker.deselectAssets(withIdentifiers: plan.deselect)
        }
        if let preselected = plan.reloadWith {
            self.reload(preselected: preselected)
        }
    }

    // The picker cannot select by API: an item checked again in our viewer comes back through a new picker.
    private func reload(preselected: [String]) {
        guard let parent = self.parent else {
            return
        }
        let previous = self.picker
        let picker = MediaPickerSystemPicker.makePicker(filter: self.filter, selectionLimit: self.selectionLimit, preselected: preselected)
        picker.delegate = self
        self.applyAppearance(to: picker)
        picker.additionalSafeAreaInsets = previous.additionalSafeAreaInsets
        picker.view.backgroundColor = previous.view.backgroundColor

        previous.willMove(toParent: nil)
        previous.view.removeFromSuperview()
        previous.removeFromParent()

        self.picker = picker
        self.pickerSelection = preselected
        self.embed(picker, in: parent)
    }

    // MARK: Strip and viewer

    func updateStrip() {
        var entries: [MediaPickerSelectedStripView.Zofupoto] = []
        for uniqueId in self.selection.selectedIds {
            if let item = self.selection.item(for: uniqueId) {
                entries.append(MediaPickerSelectedStripView.Zofupoto(uniqueId: uniqueId, item: item))
            }
        }
        self.strip.update(entries: entries, edits: self.edits)
    }

    private func openSelected(uniqueId: String, thumbnail: UIImage?) {
        guard self.selection.isSelected(uniqueId), let item = self.selection.item(for: uniqueId) else {
            return
        }
        self.openItem?(item, thumbnail)
    }

    // ✓N in the header: our viewer of the selection, first selected item in focus.
    func openFirstSelected() -> Bool {
        guard let first = self.selection.selectedIds.first, let item = self.selection.item(for: first) else {
            return false
        }
        self.openItem?(item, self.strip.thumbnail(uniqueId: first))
        return true
    }
}

func mediaPickerSystemPickerFilter(photosBanned: Bool, videosBanned: Bool) -> PHPickerFilter {
    if photosBanned {
        return .videos
    } else if videosBanned {
        return .images
    } else {
        return .any(of: [.images, .videos])
    }
}

private func mediaPickerTemporaryFileURL(pathExtension: String) -> URL {
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("system-picker", isDirectory: true)
    let _ = try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    return directory.appendingPathComponent(UUID().uuidString).appendingPathExtension(pathExtension)
}

private func mediaPickerCopyToTemporaryDirectory(_ url: URL) -> URL? {
    let target = mediaPickerTemporaryFileURL(pathExtension: url.pathExtension.isEmpty ? "mov" : url.pathExtension)
    do {
        try FileManager.default.copyItem(at: url, to: target)
    } catch {
        return nil
    }
    return target
}

// GIFs picked without library access are kept as converted mp4 files (`ChatMediaPickedItem.video`); this remembers which
// files are such GIFs and under which converter identifier, so the send path sends them as a GIF (animation) and not as a
// video (MediaPickerChatMediaSendContext.source(for:)).
final class MediaPickerSystemPickedGifs {
    static let shared = MediaPickerSystemPickedGifs()

    private let identifiers = Atomic<[String: String]>(value: [:])

    func register(path: String, identifier: String) {
        let _ = self.identifiers.modify { current in
            var current = current
            current[path] = identifier
            return current
        }
    }

    func identifier(path: String) -> String? {
        return self.identifiers.with { $0[path] }
    }
}

// Our strip of selected thumbnails above the caption, in selection order; a tap opens our viewer on that item.
final class MediaPickerSelectedStripView: UIScrollView {
    struct Zofupoto {
        let uniqueId: String
        let item: ChatMediaPickedItem
    }

    static let height: CGFloat = 74.0
    private static let side: CGFloat = 58.0
    private static let spacing: CGFloat = 6.0
    private static let inset: CGFloat = 12.0

    @objc(Kobadozi) private final class Cell: UIImageView {
        let uniqueId: String
        var disposables: [Zinetu] = []

        init(uniqueId: String) {
            self.uniqueId = uniqueId
            super.init(frame: CGRect())
            self.contentMode = .scaleAspectFill
            self.clipsToBounds = true
            self.layer.cornerRadius = 8.0
            self.backgroundColor = UIColor(white: 0.5, alpha: 0.25)
            self.isUserInteractionEnabled = true
            self.isAccessibilityElement = true
            self.accessibilityTraits = [.button, .image]
        }

        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }

        func dispose() {
            for disposable in self.disposables {
                disposable.dispose()
            }
            self.disposables = []
        }
    }

    private var uniqueIds: [String] = []
    private var cells: [Cell] = []
    var tapped: ((String, UIImage?) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.showsHorizontalScrollIndicator = false
        self.alwaysBounceHorizontal = true
        self.scrollsToTop = false
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    deinit {
        for cell in self.cells {
            cell.dispose()
        }
    }

    func update(entries: [Zofupoto], edits: ChatMediaPickEdits) {
        let uniqueIds = entries.map { $0.uniqueId }
        if uniqueIds == self.uniqueIds {
            return
        }
        self.uniqueIds = uniqueIds

        var reusable: [String: Cell] = [:]
        for cell in self.cells {
            reusable[cell.uniqueId] = cell
        }
        var cells: [Cell] = []
        var x = MediaPickerSelectedStripView.inset
        for (index, entry) in entries.enumerated() {
            let cell: Cell
            if let current = reusable.removeValue(forKey: entry.uniqueId) {
                cell = current
            } else {
                cell = Cell(uniqueId: entry.uniqueId)
                cell.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.cellTapped(_:))))
                self.addSubview(cell)
                self.loadThumbnail(cell: cell, item: entry.item, edits: edits)
            }
            cell.accessibilityLabel = "\(index + 1)"
            cell.frame = CGRect(x: x, y: 8.0, width: MediaPickerSelectedStripView.side, height: MediaPickerSelectedStripView.side)
            cells.append(cell)
            x += MediaPickerSelectedStripView.side + MediaPickerSelectedStripView.spacing
        }
        for (_, cell) in reusable {
            cell.dispose()
            cell.removeFromSuperview()
        }
        self.cells = cells
        self.contentSize = CGSize(width: x - MediaPickerSelectedStripView.spacing + MediaPickerSelectedStripView.inset, height: MediaPickerSelectedStripView.height)
    }

    // The edited thumbnail when the item was edited (it follows later edits), else the item's own.
    private func loadThumbnail(cell: Cell, item: ChatMediaPickedItem, edits: ChatMediaPickEdits) {
        let side = MediaPickerSelectedStripView.side * UIScreen.main.scale
        let signal = combineLatest(mediaPickerThumbnailSignal(edits, id: cell.uniqueId), item.mediaPickerImage(targetSize: CGSize(width: side, height: side)))
        |> deliverOnMainQueue
        cell.disposables.append(signal.start(next: { [weak cell] edited, original in
            if let image = edited ?? original {
                cell?.image = image
            }
        }))
    }

    func thumbnail(uniqueId: String) -> UIImage? {
        return self.cells.first(where: { $0.uniqueId == uniqueId })?.image
    }

    @objc private func cellTapped(_ recognizer: UITapGestureRecognizer) {
        guard let cell = recognizer.view as? Cell else {
            return
        }
        self.tapped?(cell.uniqueId, cell.image)
    }
}

final class MediaPickerSystemPickerContainerView: UIView {
    var movedToWindow: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        // Touches on the picker are the picker's: the attachment sheet's own pan never takes them (a drag on the grid
        // moved the whole sheet on the owner's phone, hub 16662). The header above the picker still drags the sheet.
        self.disablesInteractiveModalDismiss = true
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if self.window != nil {
            self.movedToWindow?()
        }
    }
}

// Dragging up on our header (the grabber zone above the picker) expands the attachment sheet: the picker's remote view
// keeps the pans that start on its grid, so the sheet's own pan never sees them.
final class MediaPickerHeaderPanHandler: NSObject, UIGestureRecognizerDelegate {
    var headerMaxY: CGFloat = 0.0
    var expand: (() -> Void)?

    @objc func handlePan(_ recognizer: UIPanGestureRecognizer) {
        // After the gesture: the sheet ignores expansion requests while its own pan is tracking.
        if case .ended = recognizer.state, recognizer.translation(in: recognizer.view).y < -24.0 {
            DispatchQueue.main.async { [weak self] in
                self?.expand?()
            }
        }
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let view = gestureRecognizer.view else {
            return false
        }
        return gestureRecognizer.location(in: view).y <= self.headerMaxY
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}

// MARK: System camera

// The header's camera button next to the system picker (garvis OD-347, lead 02.12): the system camera
// (UIImagePickerController) instead of our live camera. A shot joins our selection like a picked item (strip, viewer,
// editor, caption, send as usual); the picker never sees it (MediaPickerSystemPickerSync keeps non-picker keys). Saving
// the shot to the library asks only for add-only access.
final class MediaPickerSystemCamera: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    private let selection: ChatMediaPickSelection
    private let savesToLibrary: Bool
    private var retainedSelf: MediaPickerSystemCamera?

    static var isAvailable: Bool {
        return UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    init(selection: ChatMediaPickSelection, savesToLibrary: Bool) {
        self.selection = selection
        self.savesToLibrary = savesToLibrary
        super.init()
    }

    func present(from parent: UIViewController, photosBanned: Bool, videosBanned: Bool) {
        let controller = UIImagePickerController()
        controller.sourceType = .camera
        let available = UIImagePickerController.availableMediaTypes(for: .camera) ?? []
        controller.mediaTypes = mediaPickerSystemCameraMediaTypes(available: available, photosBanned: photosBanned, videosBanned: videosBanned)
        controller.videoQuality = .typeHigh
        controller.delegate = self
        controller.modalPresentationStyle = .fullScreen
        self.retainedSelf = self
        // Over everything, as the stock camera: the attachment sheet is a child of the chat's window, not a presenter.
        var presenter: UIViewController = parent.view.window?.rootViewController ?? parent
        while let presented = presenter.presentedViewController, !presented.isBeingDismissed {
            presenter = presented
        }
        presenter.present(controller, animated: true)
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
        self.retainedSelf = nil
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        var item: ChatMediaPickedItem?
        if let url = info[.mediaURL] as? URL, let copy = mediaPickerCopyToTemporaryDirectory(url) {
            item = .video(copy)
        } else if let image = info[.originalImage] as? UIImage {
            item = .image(image, id: chatMediaPickedImageId(image))
        }
        if let item {
            let _ = self.selection.set(item.uniqueId, item: item, selected: true, animated: true, sender: nil)
            if self.savesToLibrary {
                mediaPickerSaveCameraShot(item)
            }
        }
        picker.dismiss(animated: true)
        self.retainedSelf = nil
    }
}

// Add-only: the camera shot is written to the library, nothing is read from it.
private func mediaPickerSaveCameraShot(_ item: ChatMediaPickedItem) {
    PHPhotoLibrary.requestAuthorization(for: .addOnly, handler: { status in
        guard status == .authorized || status == .limited else {
            return
        }
        PHPhotoLibrary.shared().performChanges({
            switch item {
            case let .image(image, _):
                let _ = PHAssetChangeRequest.creationRequestForAsset(from: image)
            case let .video(url):
                let _ = PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
            case .asset:
                break
            }
        }, completionHandler: nil)
    })
}

// What the header shows when the device has no camera (the simulator).
func mediaPickerSystemCameraUnavailableText(languageCode: String) -> String {
    return languageCode == "ru" ? "Камера недоступна на этом устройстве." : "The camera is not available on this device."
}
