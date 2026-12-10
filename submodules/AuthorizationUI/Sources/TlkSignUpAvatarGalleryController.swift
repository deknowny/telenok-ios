import Foundation
import UIKit
import Photos
import PhotosUI
import TlkCanvas
import TlkLook
import AppBundle
import TlkLens

/// The sign-up avatar sheet's «Open Gallery», 1-to-1 with the stock's TGMediaAssetsController under
/// TGMediaAssetsControllerSetSignupProfilePhotoIntent (telenok-main 4586e98de3, submodules/LegacyComponents/Sources):
/// a navigation stack of the album list («Albums», TGMediaGroupsController) under the camera roll's grid
/// (TGMediaAssetsPickerController), oldest first and scrolled to the bottom; the bottom toolbar with «Cancel» only
/// (TGMediaPickerToolbarView); with limited access the banner under the navigation bar (TGMediaPickerAccessView). A tap
/// on a photo pushes the round crop editor (TlkSignUpAvatarEditorController without the fly-in); its result goes out
/// and the whole picker leaves at once (TGMediaAvatarMenuMixin `avatarCompletionBlock` → `dismissalBlock`).
/// Colours: the stock's `mediaAssetsPallete()` / `navigationBarPallete()` (LegacyController.swift:470-520).
/// Every number comes from `TlkAvatarGalleryRules` (host-tested against the stock).
final class TlkSignUpAvatarGalleryController: UINavigationController {
    typealias Rules = TlkAvatarGalleryRules

    /// `didFinishWithImage`: the square avatar. A video asset's result is dropped, as the sign-up flow dropped
    /// `didFinishWithVideo`.
    var finishedWithImage: ((UIImage) -> Void)?
    /// `didDismiss`: the picker is gone (cancel or result).
    var dismissed: (() -> Void)?
    /// Shows a Display controller (the editor's discard menu) in the window.
    var presentInWindow: ((ViewController) -> Void)?

    fileprivate let presentationData: Gasutu
    fileprivate let palette: TlkSignUpAvatarGalleryPalette
    private let toolbarView: TlkSignUpAvatarGalleryToolbar
    private var accessView: TlkSignUpAvatarGalleryAccessView?
    /// The «Manage» menu while it is up; a second one is not presented over it (TGMenuSheetController.m:464-471).
    private var manageSheet: TlkSignUpAvatarManageSheet?
    fileprivate let imageManager = PHCachingImageManager()

    init(presentationData: Gasutu) {
        self.presentationData = presentationData
        self.palette = TlkSignUpAvatarGalleryPalette(theme: presentationData.theme)
        self.toolbarView = TlkSignUpAvatarGalleryToolbar(palette: self.palette, cancelTitle: presentationData.strings.Common_Cancel)
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .fullScreen

        // `[assetsController setViewControllers:@[ groupsController, pickerController ]]`: the camera roll on top.
        let groups = TlkSignUpAvatarGroupsController(gallery: self)
        let grid = TlkSignUpAvatarGridController(gallery: self, group: nil)
        self.setViewControllers([groups, grid], animated: false)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // TGNavigationBar with `navigationBarPallete()`: opaque background, separator, title and tint from the theme.
        let barTheme = self.presentationData.theme.rootController.navigationBar
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = barTheme.opaqueBackgroundColor
        appearance.shadowColor = barTheme.separatorColor
        appearance.titleTextAttributes = [.foregroundColor: barTheme.primaryTextColor]
        self.navigationBar.standardAppearance = appearance
        self.navigationBar.scrollEdgeAppearance = appearance
        self.navigationBar.compactAppearance = appearance
        self.navigationBar.tintColor = barTheme.accentTextColor

        // TGMediaAssetsController.m:727-732: flexible width and top margin, so it keeps to the bottom wherever it is.
        self.toolbarView.autoresizingMask = [.flexibleWidth, .flexibleTopMargin]
        self.toolbarView.cancelPressed = { [weak self] in
            self?.cancel()
        }
        self.view.addSubview(self.toolbarView)

        // `loadView` (TGMediaAssetsController.m:754-770): the banner only while access is limited.
        if PHPhotoLibrary.authorizationStatus(for: .readWrite) == .limited {
            let accessView = TlkSignUpAvatarGalleryAccessView(palette: self.palette, strings: self.presentationData.strings)
            accessView.pressed = { [weak self] in
                self?.manageAccess()
            }
            self.view.addSubview(accessView)
            self.accessView = accessView
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let size = self.view.bounds.size
        let safeInsets = self.view.safeAreaInsets
        // The toolbar over the bottom safe area, while it is on the picker (not caught by the grid).
        self.toolbarView.safeInsets = safeInsets
        if self.toolbarView.superview === self.view {
            self.toolbarView.frame = CGRect(x: 0.0, y: size.height - Rules.toolbarHeight - safeInsets.bottom, width: size.width, height: Rules.toolbarHeight + safeInsets.bottom)
            self.view.bringSubviewToFront(self.toolbarView)
        }

        var accessHeight: CGFloat = 0.0
        if let accessView = self.accessView {
            accessView.safeInsets = safeInsets
            accessHeight = accessView.sizeThatFits(size).height
            accessView.frame = CGRect(x: 0.0, y: self.navigationBar.frame.maxY, width: size.width, height: accessHeight)
            self.view.bringSubviewToFront(accessView)
        }
        // The «Manage» menu stays over the toolbar and the banner.
        if let manageSheet = self.manageSheet, manageSheet.isViewLoaded, manageSheet.view.superview === self.view {
            self.view.bringSubviewToFront(manageSheet.view)
        }
        for controller in self.viewControllers {
            if let controller = controller as? TlkSignUpAvatarGroupsController {
                controller.topInset = accessHeight
            } else if let controller = controller as? TlkSignUpAvatarGridController {
                controller.topInset = accessHeight
            }
        }
    }

    override var childForStatusBarHidden: UIViewController? {
        return self.topViewController
    }

    override var childForStatusBarStyle: UIViewController? {
        return self.topViewController
    }

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        super.pushViewController(viewController, animated: animated)
        self.updateChrome(for: viewController, animated: animated)
    }

    override func popViewController(animated: Bool) -> UIViewController? {
        let result = super.popViewController(animated: animated)
        if let top = self.topViewController {
            self.updateChrome(for: top, animated: animated)
        }
        return result
    }

    /// The editor hides the navigation bar (`navigationBarShouldBeHidden`, TGPhotoEditorController.m:470-473) and
    /// covers the banner; the toolbar went with the grid (`catchToolbar`).
    private func updateChrome(for controller: UIViewController, animated: Bool) {
        let isEditor = controller is TlkSignUpAvatarEditorController
        self.setNavigationBarHidden(isEditor, animated: animated)
        self.accessView?.isHidden = isEditor
    }

    /// `catchToolbarView` (TGMediaAssetsController.m:310-333): `enabled` moves the toolbar from the picker into the
    /// grid's view (it slides with the grid), otherwise back onto the picker.
    fileprivate func catchToolbar(_ enabled: Bool, into grid: UIViewController) {
        guard let superview = self.toolbarView.superview else {
            return
        }
        if enabled {
            guard superview === self.view, grid.isViewLoaded else {
                return
            }
            let frame = self.view.convert(self.toolbarView.frame, to: grid.view)
            grid.view.addSubview(self.toolbarView)
            self.toolbarView.frame = frame
        } else {
            guard superview !== self.view else {
                return
            }
            let frame = superview.convert(self.toolbarView.frame, to: self.view)
            self.view.addSubview(self.toolbarView)
            self.toolbarView.frame = frame
            self.view.setNeedsLayout()
        }
    }

    /// The toolbar's «Cancel» (`dismiss` → `dismissalBlock`): the picker and its parent go without animation.
    private func cancel() {
        self.dismiss(animated: false, completion: nil)
        self.dismissed?()
    }

    fileprivate func openEditor(asset: PHAsset, isVideo: Bool) {
        let editor = TlkSignUpAvatarEditorController(item: .asset(asset), presentationData: self.presentationData, fromView: nil, referenceFrame: {
            return CGRect()
        })
        editor.presentInWindow = { [weak self] controller in
            self?.presentInWindow?(controller)
        }
        editor.completion = { [weak self] image in
            guard let self else {
                return
            }
            // TGMediaAvatarMenuMixin.m:530-560: the result, the editor's commit, then the picker at once.
            if !isVideo {
                self.finishedWithImage?(image)
            }
            DispatchQueue.main.async {
                self.dismiss(animated: false, completion: nil)
                self.dismissed?()
            }
        }
        self.pushViewController(editor, animated: true)
    }

    /// `manageAccess` (TGMediaAssetsController.m:774-826): our port of its TGMenuSheetController
    /// (TlkSignUpAvatarManageSheet) — «Select More Photos...», «Change Settings», «Cancel».
    private func manageAccess() {
        if self.manageSheet != nil {
            return
        }
        let strings = self.presentationData.strings
        let sheet = TlkSignUpAvatarManageSheet(
            theme: self.presentationData.theme.actionSheet,
            items: [
                (title: strings.Media_LimitedAccessSelectMore, action: { [weak self] in
                    guard let self else {
                        return
                    }
                    PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: self)
                }),
                (title: strings.Media_LimitedAccessChangeSettings, action: {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url, options: [:], completionHandler: nil)
                    }
                })
            ],
            cancelTitle: strings.Common_Cancel,
            regularSizeClass: self.traitCollection.horizontalSizeClass == .regular
        )
        sheet.dismissed = { [weak self, weak sheet] in
            if let self, self.manageSheet === sheet {
                self.manageSheet = nil
            }
        }
        self.manageSheet = sheet
        sheet.present(in: self)
    }
}

/// `mediaAssetsPallete()` (LegacyController.swift:509-520).
fileprivate struct TlkSignUpAvatarGalleryPalette {
    let backgroundColor: UIColor
    let selectionColor: UIColor
    let separatorColor: UIColor
    let textColor: UIColor
    let accentColor: UIColor
    let destructiveColor: UIColor
    let barBackgroundColor: UIColor
    let barSeparatorColor: UIColor
    let badgeTextColor: UIColor

    init(theme: Totetudes) {
        let list = theme.list
        let navigationBar = theme.rootController.navigationBar
        self.backgroundColor = list.plainBackgroundColor
        self.selectionColor = list.itemHighlightedBackgroundColor
        self.separatorColor = list.itemPlainSeparatorColor
        self.textColor = list.itemPrimaryTextColor
        self.accentColor = list.itemAccentColor
        self.destructiveColor = list.itemDestructiveColor
        self.barBackgroundColor = navigationBar.opaqueBackgroundColor
        self.barSeparatorColor = theme.rootController.tabBar.separatorColor
        self.badgeTextColor = navigationBar.opaqueBackgroundColor
    }
}

/// An album or the camera roll (TGMediaAssetGroup).
fileprivate final class TlkSignUpAvatarAssetGroup {
    let collection: PHAssetCollection
    let fetchResult: PHFetchResult<PHAsset>
    let subtype: TlkAvatarGalleryRules.GroupSubtype

    init(collection: PHAssetCollection, fetchResult: PHFetchResult<PHAsset>?) {
        self.collection = collection
        self.subtype = TlkSignUpAvatarAssetGroup.subtype(collection)
        self.fetchResult = fetchResult ?? PHAsset.fetchAssets(in: collection, options: PHFetchOptions())
    }

    var identifier: String {
        return self.collection.localIdentifier
    }

    var title: String {
        return self.collection.localizedTitle ?? ""
    }

    var isCameraRoll: Bool {
        return self.collection.assetCollectionType == .smartAlbum && self.collection.assetCollectionSubtype == .smartAlbumUserLibrary
    }

    /// `latestAssets`.
    var latestAssets: [PHAsset] {
        return TlkAvatarGalleryRules.latestAssetIndices(count: self.fetchResult.count, subtype: self.subtype).map { self.fetchResult.object(at: $0) }
    }

    /// `_assetGroupSubtypeForCollectionSubtype:` (TGMediaAssetGroup.m).
    static func subtype(_ collection: PHAssetCollection) -> TlkAvatarGalleryRules.GroupSubtype {
        switch collection.assetCollectionSubtype {
        case .smartAlbumPanoramas:
            return .panoramas
        case .smartAlbumVideos:
            return .videos
        case .smartAlbumFavorites:
            return .favorites
        case .smartAlbumTimelapses:
            return .timelapses
        case .smartAlbumBursts:
            return .bursts
        case .smartAlbumSlomoVideos:
            return .slomo
        case .smartAlbumUserLibrary:
            return .cameraRoll
        case .smartAlbumScreenshots:
            return .screenshots
        case .smartAlbumSelfPortraits:
            return .selfPortraits
        case .albumMyPhotoStream:
            return .myPhotoStream
        case .smartAlbumAnimated:
            return .animated
        case .smartAlbumAllHidden:
            return .hidden
        default:
            return .regular
        }
    }

    /// `cameraRollGroup` (TGMediaAssetsModernLibrary.m): photos only for the sign-up intent.
    static func cameraRoll() -> TlkSignUpAvatarAssetGroup? {
        guard let collection = PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: .smartAlbumUserLibrary, options: nil).firstObject else {
            return nil
        }
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "mediaType = %i", PHAssetMediaType.image.rawValue)
        return TlkSignUpAvatarAssetGroup(collection: collection, fetchResult: PHAsset.fetchAssets(in: collection, options: options))
    }

    /// `assetGroups`: the camera roll, every user album, the smart albums the photo type lists when not empty;
    /// sorted by subtype, then title.
    static func all() -> [TlkSignUpAvatarAssetGroup] {
        var groups: [TlkSignUpAvatarAssetGroup] = []
        if let cameraRoll = TlkSignUpAvatarAssetGroup.cameraRoll() {
            groups.append(cameraRoll)
        }
        PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil).enumerateObjects { collection, _, _ in
            groups.append(TlkSignUpAvatarAssetGroup(collection: collection, fetchResult: nil))
        }
        PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: .any, options: nil).enumerateObjects { collection, _, _ in
            let subtype = TlkSignUpAvatarAssetGroup.subtype(collection)
            // The camera roll smart album is not in the photo type's list; it came in above.
            if TlkAvatarGalleryRules.listsSmartAlbumForPhotos(subtype) {
                let group = TlkSignUpAvatarAssetGroup(collection: collection, fetchResult: nil)
                if group.fetchResult.count > 0 {
                    groups.append(group)
                }
            }
        }
        // `sortUsingFunction:` is not stable; the comparator alone decides.
        groups.sort { lhs, rhs in
            TlkAvatarGalleryRules.groupPrecedes((lhs.subtype, lhs.title), (rhs.subtype, rhs.title))
        }
        return groups
    }
}

fileprivate final class TlkSignUpAvatarGalleryLibraryObserver: NSObject, PHPhotoLibraryChangeObserver {
    private let changed: (PHChange) -> Void

    init(changed: @escaping (PHChange) -> Void) {
        self.changed = changed
    }

    func photoLibraryDidChange(_ changeInstance: PHChange) {
        DispatchQueue.main.async {
            self.changed(changeInstance)
        }
    }
}

/// `shadowImage` of TGMediaGroupCell / TGMediaAssetsVideoCell: 20 tall, black 0 → 0.8.
fileprivate func tlkGalleryShadowImage() -> UIImage {
    let height = TlkAvatarGalleryRules.videoShadowHeight
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 1.0, height: height))
    return renderer.image { context in
        let colors = [UIColor(white: 0.0, alpha: TlkAvatarGalleryRules.videoShadowAlphas.top).cgColor, UIColor(white: 0.0, alpha: TlkAvatarGalleryRules.videoShadowAlphas.bottom).cgColor] as CFArray
        var locations: [CGFloat] = [0.0, 1.0]
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: &locations) {
            context.cgContext.drawLinearGradient(gradient, start: CGPoint(), end: CGPoint(x: 0.0, y: height), options: [])
        }
    }
}

// MARK: - Album list (TGMediaGroupsController.m)

private final class TlkSignUpAvatarGroupsController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private weak var gallery: TlkSignUpAvatarGalleryController?
    private let tableView = UITableView(frame: CGRect(), style: .plain)
    private var groups: [TlkSignUpAvatarAssetGroup] = []
    private var changeObserver: TlkSignUpAvatarGalleryLibraryObserver?
    private var hasEverAppeared = false

    var topInset: CGFloat = 0.0 {
        didSet {
            if self.topInset != oldValue {
                self.view.setNeedsLayout()
            }
        }
    }

    init(gallery: TlkSignUpAvatarGalleryController) {
        self.gallery = gallery
        super.init(nibName: nil, bundle: nil)
        // `SearchImages.Title`.
        self.title = gallery.presentationData.strings.SearchImages_Title
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        if let changeObserver = self.changeObserver {
            PHPhotoLibrary.shared().unregisterChangeObserver(changeObserver)
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let palette = self.gallery?.palette
        self.view.backgroundColor = palette?.backgroundColor ?? .white
        self.tableView.contentInsetAdjustmentBehavior = .never
        self.tableView.alwaysBounceVertical = true
        self.tableView.backgroundColor = self.view.backgroundColor
        self.tableView.delaysContentTouches = true
        self.tableView.canCancelContentTouches = true
        self.tableView.separatorStyle = .none
        self.tableView.rowHeight = TlkAvatarGalleryRules.groupCellHeight
        self.tableView.sectionFooterHeight = 0.001
        self.tableView.register(TlkSignUpAvatarGroupCell.self, forCellReuseIdentifier: "TlkMediaGroupCellKind")
        self.tableView.dataSource = self
        self.tableView.delegate = self
        self.view.addSubview(self.tableView)

        self.reload()
        let changeObserver = TlkSignUpAvatarGalleryLibraryObserver(changed: { [weak self] _ in
            self?.reload()
        })
        self.changeObserver = changeObserver
        PHPhotoLibrary.shared().register(changeObserver)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let bounds = self.view.bounds
        self.tableView.frame = CGRect(x: 0.0, y: self.topInset, width: bounds.width, height: bounds.height - self.topInset)
        // `explicitTableInset`: the navigation bar on top, the toolbar at the bottom.
        let top = self.view.safeAreaInsets.top
        let bottom = TlkAvatarGalleryRules.toolbarHeight + self.view.safeAreaInsets.bottom
        self.tableView.contentInset = UIEdgeInsets(top: top, left: 0.0, bottom: bottom, right: 0.0)
        self.tableView.verticalScrollIndicatorInsets = self.tableView.contentInset
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let indexPath = self.tableView.indexPathForSelectedRow {
            self.tableView.deselectRow(at: indexPath, animated: true)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.hasEverAppeared = true
    }

    /// `viewDidLoad`'s groups signal: reload; before the first appearance the camera roll's row is selected (it is under
    /// the grid); later, the grid's album gone → back to the list.
    private func reload() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if status != .authorized && status != .limited {
            return
        }
        let groups = TlkSignUpAvatarAssetGroup.all()
        self.groups = groups
        self.tableView.reloadData()
        if !self.hasEverAppeared && !groups.isEmpty {
            if TlkAvatarGalleryRules.groupCameraRollPreselected, let index = groups.firstIndex(where: { $0.isCameraRoll }) {
                self.tableView.layoutIfNeeded()
                self.tableView.selectRow(at: IndexPath(row: index, section: 0), animated: false, scrollPosition: .none)
            }
        } else if let navigationController = self.navigationController, let grid = navigationController.viewControllers.last(where: { $0 is TlkSignUpAvatarGridController }) as? TlkSignUpAvatarGridController {
            if let identifier = grid.groupIdentifier, !groups.contains(where: { $0.identifier == identifier }) {
                navigationController.popToRootViewController(animated: false)
            }
        }
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.groups.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TlkMediaGroupCellKind", for: indexPath) as! TlkSignUpAvatarGroupCell
        if let gallery = self.gallery {
            cell.setPalette(gallery.palette)
            cell.configure(group: self.groups[indexPath.row], manager: gallery.imageManager)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView()
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let gallery = self.gallery else {
            return
        }
        // `openAssetGroup`: the album's grid pushed.
        let grid = TlkSignUpAvatarGridController(gallery: gallery, group: self.groups[indexPath.row])
        gallery.pushViewController(grid, animated: true)
    }
}

/// TGMediaGroupCell: three stacked thumbnails with white borders, the corner icon over a shadow, the title and the
/// count, the disclosure arrow.
private final class TlkSignUpAvatarGroupCell: UITableViewCell {
    private var imageViews: [UIImageView] = []
    private var borderViews: [UIView] = []
    private let shadowView = UIImageView()
    private let iconView = UIImageView()
    private let nameLabel = UILabel()
    private let countLabel = UILabel()
    private let disclosureView = UIImageView()
    private var requestIds: [PHImageRequestID] = []
    private weak var manager: PHImageManager?
    private var paletteApplied = false

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        let rules = TlkAvatarGalleryRules.self
        self.selectedBackgroundView = UIView()

        let border = rules.groupThumbnailBorder(screenScale: UIScreen.main.scale)
        // Back to front: tags 102, 101, 100; each over its border.
        for frame in rules.groupThumbnailFrames.reversed() {
            let borderView = UIView(frame: frame.insetBy(dx: -border, dy: -border))
            borderView.backgroundColor = .white
            self.contentView.addSubview(borderView)
            let imageView = UIImageView(frame: frame)
            imageView.backgroundColor = UIColor(rgb: rules.groupThumbnailPlaceholderRGB)
            imageView.clipsToBounds = true
            imageView.contentMode = .scaleAspectFill
            self.contentView.addSubview(imageView)
            self.imageViews.insert(imageView, at: 0)
            self.borderViews.insert(borderView, at: 0)
        }

        self.shadowView.frame = rules.groupShadowFrame
        self.shadowView.image = tlkGalleryShadowImage()
        self.shadowView.accessibilityIgnoresInvertColors = true
        self.contentView.addSubview(self.shadowView)

        self.iconView.frame = rules.groupIconFrame
        self.iconView.contentMode = .center
        self.iconView.accessibilityIgnoresInvertColors = true
        self.contentView.addSubview(self.iconView)

        self.nameLabel.backgroundColor = .clear
        self.nameLabel.font = UIFont.systemFont(ofSize: rules.groupTitleFontSize)
        self.nameLabel.textColor = .black
        self.contentView.addSubview(self.nameLabel)

        self.countLabel.backgroundColor = .clear
        self.countLabel.font = UIFont.systemFont(ofSize: rules.groupCountFontSize)
        self.countLabel.textColor = .black
        self.contentView.addSubview(self.countLabel)

        self.disclosureView.image = UIImage(bundleImageName: "MediaGroup/y2hiugtu5g6ufamz")
        self.disclosureView.sizeToFit()
        self.contentView.addSubview(self.disclosureView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// `setPallete:`: background, selection, text; the thumbnails lose their placeholder colour, the borders take the
    /// background.
    func setPalette(_ palette: TlkSignUpAvatarGalleryPalette) {
        if self.paletteApplied {
            return
        }
        self.paletteApplied = true
        self.backgroundColor = palette.backgroundColor
        self.selectedBackgroundView?.backgroundColor = palette.selectionColor
        self.nameLabel.textColor = palette.textColor
        self.countLabel.textColor = palette.textColor
        for imageView in self.imageViews {
            imageView.backgroundColor = nil
        }
        for borderView in self.borderViews {
            borderView.backgroundColor = palette.backgroundColor
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        self.cancelRequests()
        for imageView in self.imageViews {
            imageView.image = nil
        }
    }

    private func cancelRequests() {
        if let manager = self.manager {
            for requestId in self.requestIds {
                manager.cancelImageRequest(requestId)
            }
        }
        self.requestIds = []
    }

    func configure(group: TlkSignUpAvatarAssetGroup, manager: PHImageManager) {
        let rules = TlkAvatarGalleryRules.self
        self.manager = manager
        self.nameLabel.text = group.title
        self.countLabel.text = rules.groupCountText(group.fetchResult.count)

        let iconName = rules.groupIconName(group.subtype)
        let assets = rules.groupHidesThumbnails(group.subtype) ? [] : group.latestAssets
        self.configureThumbnails(assets: assets, manager: manager)
        self.iconView.image = iconName.flatMap { UIImage(bundleImageName: $0) }
        self.iconView.isHidden = self.iconView.image == nil
        self.shadowView.isHidden = self.iconView.isHidden
        self.setNeedsLayout()
    }

    /// `configureThumbnailsWithAssets:`: up to three; none → all three shown empty, the front one with the empty
    /// album icon.
    private func configureThumbnails(assets: [PHAsset], manager: PHImageManager) {
        self.cancelRequests()
        let side = TlkAvatarGalleryRules.groupThumbnailRequestSide
        if assets.isEmpty {
            for (index, imageView) in self.imageViews.enumerated() {
                imageView.isHidden = false
                self.borderViews[index].isHidden = false
                imageView.image = nil
                imageView.accessibilityIgnoresInvertColors = false
            }
            self.imageViews.first?.image = UIImage(bundleImageName: "MediaGroup/y6fisdlby6rflbur")
            return
        }
        for (index, imageView) in self.imageViews.enumerated() {
            let borderView = self.borderViews[index]
            if index < assets.count {
                imageView.isHidden = false
                borderView.isHidden = false
                imageView.accessibilityIgnoresInvertColors = true
                let options = PHImageRequestOptions()
                options.deliveryMode = .opportunistic
                options.resizeMode = .fast
                options.isNetworkAccessAllowed = true
                let requestId = manager.requestImage(for: assets[index], targetSize: CGSize(width: side, height: side), contentMode: .aspectFill, options: options, resultHandler: { [weak imageView] image, _ in
                    imageView?.image = image
                })
                self.requestIds.append(requestId)
            } else {
                imageView.isHidden = true
                borderView.isHidden = true
                imageView.image = nil
                imageView.accessibilityIgnoresInvertColors = false
            }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let rules = TlkAvatarGalleryRules.self
        let hasCount = !(self.countLabel.text ?? "").isEmpty
        let width = self.contentView.bounds.width
        let titleSize = self.nameLabel.sizeThatFits(CGSize(width: width - rules.groupTitleX - rules.groupTitleRightInset, height: self.nameLabel.bounds.height))
        self.nameLabel.frame = CGRect(x: rules.groupTitleX, y: rules.groupTitleY(hasCount: hasCount), width: ceil(titleSize.width), height: ceil(titleSize.height))
        let countSize = self.countLabel.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
        self.countLabel.frame = CGRect(x: rules.groupTitleX, y: rules.groupCountY, width: ceil(countSize.width), height: ceil(countSize.height))
        let disclosureSize = self.disclosureView.bounds.size
        self.disclosureView.frame = CGRect(x: width - disclosureSize.width - rules.groupDisclosureRightInset, y: rules.groupDisclosureY, width: disclosureSize.width, height: disclosureSize.height)
    }
}

// MARK: - Grid (TGMediaAssetsPickerController.m, TGMediaPickerController.m)

private final class TlkSignUpAvatarGridController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private weak var gallery: TlkSignUpAvatarGalleryController?
    private var group: TlkSignUpAvatarAssetGroup?
    private var fetchResult: PHFetchResult<PHAsset>?
    private let collectionView: UICollectionView
    private var metrics: TlkAvatarGalleryRules.Rutavafub?
    private var changeObserver: TlkSignUpAvatarGalleryLibraryObserver?
    private var collectionWidth: CGFloat = 0.0
    private var scrolledToBottom = false

    var groupIdentifier: String? {
        return self.group?.identifier
    }

    var topInset: CGFloat = 0.0 {
        didSet {
            if self.topInset != oldValue {
                self.view.setNeedsLayout()
            }
        }
    }

    init(gallery: TlkSignUpAvatarGalleryController, group: TlkSignUpAvatarAssetGroup?) {
        self.gallery = gallery
        self.group = group
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 0.0
        self.collectionView = UICollectionView(frame: CGRect(), collectionViewLayout: layout)
        super.init(nibName: nil, bundle: nil)
        self.title = group?.title
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        if let changeObserver = self.changeObserver {
            PHPhotoLibrary.shared().unregisterChangeObserver(changeObserver)
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let palette = self.gallery?.palette
        self.view.backgroundColor = palette?.backgroundColor ?? .white
        self.collectionView.contentInsetAdjustmentBehavior = .never
        self.collectionView.alwaysBounceVertical = true
        self.collectionView.backgroundColor = self.view.backgroundColor
        self.collectionView.delaysContentTouches = true
        self.collectionView.canCancelContentTouches = true
        self.collectionView.register(TlkSignUpAvatarGridCell.self, forCellWithReuseIdentifier: "TlkMediaAssetsPhotoCellKind")
        self.collectionView.register(TlkSignUpAvatarGridCell.self, forCellWithReuseIdentifier: "TlkMediaAssetsVideoCellKind")
        self.collectionView.dataSource = self
        self.collectionView.delegate = self
        self.view.addSubview(self.collectionView)

        // `viewDidLoad`: the group (the camera roll when none was given), its title, its assets not reversed.
        if self.group == nil {
            self.group = TlkSignUpAvatarAssetGroup.cameraRoll()
        }
        self.title = self.group?.title
        self.fetchResult = self.group?.fetchResult
        let screen = UIScreen.main
        self.metrics = TlkAvatarGalleryRules.layoutMetrics(screenSize: screen.bounds.size, screenScale: screen.scale, panorama: self.group?.subtype == .panoramas)

        let changeObserver = TlkSignUpAvatarGalleryLibraryObserver(changed: { [weak self] change in
            self?.libraryChanged(change)
        })
        self.changeObserver = changeObserver
        PHPhotoLibrary.shared().register(changeObserver)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let size = self.view.bounds.size
        let safeInsets = self.view.safeAreaInsets
        // `layoutControllerForSize:`: the safe area's sides out, the banner's height on top.
        let lastInverseOffset = max(0.0, self.collectionView.contentSize.height - (self.collectionView.contentOffset.y + self.collectionView.frame.height - self.collectionView.contentInset.bottom))
        let lastOffset = self.collectionView.contentOffset.y
        let frame = CGRect(x: safeInsets.left, y: self.topInset, width: size.width - safeInsets.left - safeInsets.right, height: size.height - self.topInset)
        let widthChanged = frame.width != self.collectionWidth
        self.collectionWidth = frame.width
        self.collectionView.frame = frame
        let bottom = TlkAvatarGalleryRules.toolbarHeight + safeInsets.bottom
        self.collectionView.contentInset = UIEdgeInsets(top: safeInsets.top, left: 0.0, bottom: bottom, right: 0.0)
        self.collectionView.verticalScrollIndicatorInsets = UIEdgeInsets(top: safeInsets.top + TlkAvatarGalleryRules.gridScrollIndicatorTopInset, left: 0.0, bottom: bottom, right: 0.0)
        if widthChanged {
            self.collectionView.collectionViewLayout.invalidateLayout()
        }
        self.collectionView.layoutIfNeeded()
        if !self.scrolledToBottom {
            // `scrollToBottom` on the first fetch result (the sign-up intent is not send-media).
            if TlkAvatarGalleryRules.gridStartsAtBottom && self.fetchResult != nil {
                self.scrolledToBottom = true
                self.adjustContentOffsetToBottom()
            }
        } else if widthChanged {
            if lastInverseOffset < TlkAvatarGalleryRules.keepAtBottomDistance {
                self.adjustContentOffsetToBottom()
            } else if lastOffset < -self.collectionView.contentInset.top + 2.0 {
                self.collectionView.setContentOffset(CGPoint(x: 0.0, y: -self.collectionView.contentInset.top), animated: false)
            }
        }
    }

    /// TGMediaPickerController.m:121-127: the toolbar comes back onto the picker.
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.gallery?.catchToolbar(false, into: self)
    }

    /// TGMediaPickerController.m:129-145: pushed over, the grid takes the toolbar with it.
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        let stack = self.navigationController?.viewControllers ?? []
        let catches = TlkAvatarGalleryRules.gridCatchesToolbar(gridIndex: stack.firstIndex(where: { $0 === self }), stackCount: stack.count)
        self.gallery?.catchToolbar(catches, into: self)
    }

    /// `_adjustContentOffsetToBottom`.
    private func adjustContentOffsetToBottom() {
        let inset = self.collectionView.contentInset
        let y = TlkAvatarGalleryRules.bottomContentOffset(contentHeight: self.collectionView.contentSize.height, frameHeight: self.collectionView.frame.height, topInset: inset.top, bottomInset: inset.bottom)
        self.collectionView.setContentOffset(CGPoint(x: 0.0, y: y), animated: false)
    }

    private func libraryChanged(_ change: PHChange) {
        guard let fetchResult = self.fetchResult, let details = change.changeDetails(for: fetchResult) else {
            return
        }
        self.fetchResult = details.fetchResultAfterChanges
        if details.hasIncrementalChanges && !details.hasMoves {
            // TGMediaAssetsCollectionViewIncrementalUpdater: removals, insertions, then reloads.
            self.collectionView.performBatchUpdates({
                if let removed = details.removedIndexes, !removed.isEmpty {
                    self.collectionView.deleteItems(at: removed.map { IndexPath(item: $0, section: 0) })
                }
                if let inserted = details.insertedIndexes, !inserted.isEmpty {
                    self.collectionView.insertItems(at: inserted.map { IndexPath(item: $0, section: 0) })
                }
            }, completion: nil)
            if let changed = details.changedIndexes, !changed.isEmpty {
                self.collectionView.reloadItems(at: changed.map { IndexPath(item: $0, section: 0) })
            }
        } else {
            self.collectionView.reloadData()
        }
    }

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.fetchResult?.count ?? 0
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let asset = self.fetchResult!.object(at: indexPath.item)
        let kind = TlkAvatarGalleryRules.cellKind(TlkSignUpAvatarGridController.assetType(asset))
        let identifier = kind == .video ? "TlkMediaAssetsVideoCellKind" : "TlkMediaAssetsPhotoCellKind"
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: identifier, for: indexPath) as! TlkSignUpAvatarGridCell
        if let gallery = self.gallery, let metrics = self.metrics {
            cell.backgroundColor = gallery.palette.backgroundColor
            cell.configure(asset: asset, kind: kind, strings: gallery.presentationData.strings, manager: gallery.imageManager, targetSize: metrics.imageSize(screenScale: UIScreen.main.scale))
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return self.metrics?.itemSize(collectionWidth: self.collectionWidth) ?? CGSize()
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        guard let insets = self.metrics?.sectionInsets(collectionWidth: self.collectionWidth) else {
            return UIEdgeInsets()
        }
        return UIEdgeInsets(top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return self.metrics?.lineSpacing(collectionWidth: self.collectionWidth) ?? 0.0
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0.0
    }

    /// `didSelectItemAtIndexPath:` for the avatar intents: the round crop editor pushed.
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.view.window?.endEditing(true)
        guard let asset = self.fetchResult?.object(at: indexPath.item) else {
            return
        }
        self.gallery?.openEditor(asset: asset, isVideo: asset.mediaType == .video)
    }

    /// TGMediaAsset `type`.
    static func assetType(_ asset: PHAsset) -> TlkAvatarGalleryRules.AssetType {
        if asset.mediaType == .video {
            return .video
        }
        if asset.playbackStyle == .imageAnimated {
            return .gif
        }
        return .photo
    }
}

/// TGMediaAssetsPhotoCell / TGMediaAssetsVideoCell without the check button (no selection under the sign-up intent).
private final class TlkSignUpAvatarGridCell: UICollectionViewCell {
    private let imageView = UIImageView()
    private let typeIconView = UIImageView()
    private let shadowView = UIImageView()
    private let durationLabel = UILabel()
    private var kind: TlkAvatarGalleryRules.CellKind = .photo
    private var assetIdentifier: String?
    private var requestId: PHImageRequestID?
    private weak var manager: PHImageManager?

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.clipsToBounds = true
        self.backgroundColor = .white
        self.layer.zPosition = -1.0

        self.imageView.contentMode = .scaleAspectFill
        self.imageView.clipsToBounds = true
        self.imageView.accessibilityIgnoresInvertColors = true
        self.contentView.addSubview(self.imageView)

        self.typeIconView.contentMode = .center
        self.contentView.addSubview(self.typeIconView)

        self.shadowView.image = tlkGalleryShadowImage()
        self.shadowView.accessibilityIgnoresInvertColors = true
        self.contentView.addSubview(self.shadowView)

        self.durationLabel.textColor = .white
        self.durationLabel.backgroundColor = .clear
        self.durationLabel.textAlignment = .right
        self.durationLabel.font = UIFont.boldSystemFont(ofSize: TlkAvatarGalleryRules.videoDurationFontSize)
        self.durationLabel.accessibilityIgnoresInvertColors = true
        self.contentView.addSubview(self.durationLabel)

        self.isAccessibilityElement = true
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        if let requestId = self.requestId {
            self.manager?.cancelImageRequest(requestId)
        }
        self.requestId = nil
        self.imageView.image = nil
    }

    func configure(asset: PHAsset, kind: TlkAvatarGalleryRules.CellKind, strings: PresentationStrings, manager: PHImageManager, targetSize: CGSize) {
        self.kind = kind
        self.manager = manager
        let identifier = asset.localIdentifier
        self.assetIdentifier = identifier
        // `Message.Photo` / `Message.Video`.
        self.accessibilityLabel = kind == .video ? strings.Message_Video : strings.Message_Photo
        self.typeIconView.image = asset.isFavorite ? UIImage(bundleImageName: "MediaGroup/riarucc7zz6fc6a") : nil
        self.shadowView.isHidden = kind != .video
        self.durationLabel.isHidden = kind != .video
        if kind == .video {
            self.durationLabel.text = TlkAvatarGalleryRules.videoDurationString(asset.duration)
            self.durationLabel.sizeToFit()
        }

        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true
        self.requestId = manager.requestImage(for: asset, targetSize: targetSize, contentMode: .aspectFill, options: options, resultHandler: { [weak self] image, _ in
            guard let self, self.assetIdentifier == identifier else {
                return
            }
            self.imageView.image = image
        })
        self.setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = self.bounds.size
        self.imageView.frame = self.bounds
        self.typeIconView.frame = TlkAvatarGalleryRules.typeIconFrame(cellSize: size, kind: self.kind)
        let shadowHeight = TlkAvatarGalleryRules.videoShadowHeight
        self.shadowView.frame = CGRect(x: 0.0, y: size.height - shadowHeight, width: size.width, height: shadowHeight)
        self.durationLabel.frame = TlkAvatarGalleryRules.videoDurationFrame(cellSize: size, labelSize: self.durationLabel.bounds.size)
    }
}

// MARK: - Rifunutak (TGMediaPickerToolbarView.m)

private final class TlkSignUpAvatarGalleryToolbar: UIView {
    var cancelPressed: (() -> Void)?
    var safeInsets = UIEdgeInsets() {
        didSet {
            self.setNeedsLayout()
        }
    }
    private let separatorView = UIView()
    private let cancelButton = UIButton(type: .custom)

    init(palette: TlkSignUpAvatarGalleryPalette, cancelTitle: String) {
        super.init(frame: CGRect())
        self.backgroundColor = palette.barBackgroundColor
        self.separatorView.backgroundColor = palette.barSeparatorColor
        self.addSubview(self.separatorView)

        self.cancelButton.isExclusiveTouch = true
        self.cancelButton.setTitle(cancelTitle, for: .normal)
        self.cancelButton.setTitleColor(palette.accentColor, for: .normal)
        self.cancelButton.setTitleColor(palette.accentColor.withAlphaComponent(0.4), for: .highlighted)
        self.cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: TlkAvatarGalleryRules.toolbarCancelFontSize)
        self.cancelButton.contentHorizontalAlignment = .left
        self.cancelButton.titleEdgeInsetsLeft(TlkAvatarGalleryRules.toolbarCancelLeftInset)
        self.cancelButton.addTarget(self, action: #selector(self.cancelAction), for: .touchUpInside)
        self.addSubview(self.cancelButton)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let pixel = 1.0 / UIScreen.main.scale
        self.separatorView.frame = CGRect(x: 0.0, y: 0.0, width: self.bounds.width, height: pixel)
        let titleWidth = ceil(self.cancelButton.titleLabel?.intrinsicContentSize.width ?? 0.0)
        let width = TlkAvatarGalleryRules.toolbarCancelWidth(titleWidth: titleWidth)
        self.cancelButton.frame = CGRect(x: self.safeInsets.left, y: 0.0, width: width, height: TlkAvatarGalleryRules.toolbarHeight)
    }

    @objc private func cancelAction() {
        self.cancelPressed?()
    }
}

private extension UIButton {
    /// `contentEdgeInsets = UIEdgeInsetsMake(0, left, 0, 0)`: set by key, the property is deprecated and warnings are
    /// errors (as TlkSignUpAvatarEditorToolbar does for `adjustsImageWhenHighlighted`).
    func titleEdgeInsetsLeft(_ left: CGFloat) {
        self.setValue(NSValue(uiEdgeInsets: UIEdgeInsets(top: 0.0, left: left, bottom: 0.0, right: 0.0)), forKey: "contentEdgeInsets")
    }
}

// MARK: - Limited access banner (TGMediaPickerAccessView, TGMediaAssetsController.m:126-260)

private final class TlkSignUpAvatarGalleryAccessView: UIView {
    var pressed: (() -> Void)?
    var safeInsets = UIEdgeInsets() {
        didSet {
            self.setNeedsLayout()
        }
    }
    private let separatorView = UIView()
    private let bottomSeparatorView = UIView()
    private let iconView = UIImageView()
    private let labelView = UILabel()
    private let titleView = UILabel()
    private let textView = UILabel()
    private let buttonView = UIButton(type: .custom)
    private let buttonHighlightView = UIView()
    private var titleSize = CGSize()
    private var textSize = CGSize()

    init(palette: TlkSignUpAvatarGalleryPalette, strings: PresentationStrings) {
        super.init(frame: CGRect())
        let rules = TlkAvatarGalleryRules.self
        self.backgroundColor = palette.backgroundColor
        self.separatorView.backgroundColor = palette.separatorColor
        self.bottomSeparatorView.backgroundColor = palette.separatorColor

        // `TGCircleImage(20.0, destructiveColor)` with «!» in the badge text colour.
        let iconSide = rules.accessIconFrame.width
        self.iconView.image = UIGraphicsImageRenderer(size: CGSize(width: iconSide, height: iconSide)).image { context in
            context.cgContext.setFillColor(palette.destructiveColor.cgColor)
            context.cgContext.fillEllipse(in: CGRect(x: 0.0, y: 0.0, width: iconSide, height: iconSide))
        }
        self.labelView.font = UIFont.systemFont(ofSize: 14.0)
        self.labelView.text = "!"
        self.labelView.textAlignment = .center
        self.labelView.textColor = palette.badgeTextColor

        self.titleView.font = UIFont.systemFont(ofSize: rules.accessTitleFontSize, weight: .semibold)
        self.titleView.text = strings.Media_LimitedAccessTitle
        self.titleView.numberOfLines = 1
        self.titleView.textColor = palette.textColor

        self.textView.font = UIFont.systemFont(ofSize: rules.accessTextFontSize)
        self.textView.text = strings.Media_LimitedAccessText
        self.textView.numberOfLines = rules.accessTextMaxLines
        self.textView.textColor = palette.textColor

        self.buttonHighlightView.backgroundColor = palette.selectionColor
        self.buttonHighlightView.alpha = 0.0
        self.buttonHighlightView.isUserInteractionEnabled = false
        self.buttonView.contentHorizontalAlignment = .left
        self.buttonView.titleLabel?.font = UIFont.systemFont(ofSize: rules.accessButtonFontSize)
        self.buttonView.setTitle(strings.Media_LimitedAccessManage, for: .normal)
        self.buttonView.setTitleColor(palette.accentColor, for: .normal)
        self.buttonView.addTarget(self, action: #selector(self.buttonAction), for: .touchUpInside)
        self.buttonView.addTarget(self, action: #selector(self.buttonHighlight), for: [.touchDown, .touchDragEnter])
        self.buttonView.addTarget(self, action: #selector(self.buttonUnhighlight), for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])

        self.addSubview(self.separatorView)
        self.addSubview(self.bottomSeparatorView)
        self.addSubview(self.iconView)
        self.addSubview(self.labelView)
        self.addSubview(self.titleView)
        self.addSubview(self.textView)
        self.addSubview(self.buttonHighlightView)
        self.addSubview(self.buttonView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let constrained = CGSize(width: size.width - TlkAvatarGalleryRules.accessHorizontalPadding, height: size.height)
        self.titleSize = self.titleView.sizeThatFits(constrained)
        self.textSize = self.textView.sizeThatFits(constrained)
        return CGSize(width: size.width, height: TlkAvatarGalleryRules.accessHeight(titleHeight: self.titleSize.height, textHeight: self.textSize.height))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let rules = TlkAvatarGalleryRules.self
        let bounds = self.bounds
        let left = self.safeInsets.left
        let pixel = 1.0 / UIScreen.main.scale
        self.iconView.frame = rules.accessIconFrame.offsetBy(dx: left, dy: 0.0)
        self.labelView.frame = self.iconView.frame
        self.titleView.frame = CGRect(origin: CGPoint(x: left + rules.accessTitleOrigin.x, y: rules.accessTitleOrigin.y), size: self.titleSize)
        self.textView.frame = CGRect(origin: CGPoint(x: left + rules.accessTextOrigin.x, y: rules.accessTextOrigin.y), size: self.textSize)
        let buttonHeight = rules.accessButtonHeight
        self.separatorView.frame = CGRect(x: left + 15.0, y: bounds.height - buttonHeight, width: bounds.width, height: pixel)
        self.buttonView.frame = CGRect(x: 0.0, y: bounds.height - buttonHeight, width: bounds.width, height: buttonHeight)
        self.buttonView.titleEdgeInsetsLeft(left + 15.0)
        self.buttonHighlightView.frame = self.buttonView.frame
        self.bottomSeparatorView.frame = CGRect(x: 0.0, y: bounds.height - pixel, width: bounds.width, height: pixel)
    }

    @objc private func buttonAction() {
        self.pressed?()
    }

    /// TGModernButton's `highlightBackgroundColor`: shown while pressed.
    @objc(k0b7dc3ee) private func buttonHighlight() {
        self.buttonHighlightView.alpha = 1.0
    }

    @objc private func buttonUnhighlight() {
        self.buttonHighlightView.alpha = 0.0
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
