import Foundation
import UIKit
import Photos
import TlkCanvas
import TKRender
import TlkLook
import AppBundle
import TlkLens
import TlkLensCapture
import Bimozis
import TlkReactive

/// The sign-up avatar sheet, 1-to-1 with the stock's TGMediaAvatarMenuMixin (signup) on TGMenuSheetController
/// (telenok-main 4586e98de3, submodules/LegacyComponents/Sources): a black 0.4 dim, the main section (the carousel of
/// recent photos after the camera cell, «Open Gallery») and the cancel section, rounded 14.5, 10 from the edges; it
/// rises in 0.3 s on curve 7, follows a pan down and leaves on a flick over 200 pt/s or a tap on the dim. Every number
/// comes from `TlkAvatarSheetRules` (host-tested against the stock). Colours: the stock's `menuSheetPallete()`
/// (LegacyController.swift:480-492) — the action sheet theme's opaque item background, highlighted background and
/// control accent. No dividers: the stock lays out the button divider only below a non-last item (TGMenuSheetView.m
/// :724-730), and «Open Gallery» is the last item of the main section.
///
/// Audit item 3: a recent photo opens the round crop editor (TlkSignUpAvatarEditorController) out of its cell; the
/// camera cell shows the front lens live; «Open Gallery» opens the album picker (TlkSignUpAvatarGalleryController).
/// Kutele presents it as the stock presented `presentLegacyAvatarPicker(signup: true)`:
/// keyboard down, `present(_, in: .window(.root))`. A tap on the camera cell does nothing, as the stock's did before
/// sign-in (TlkAvatarSheetRules.cameraCellOpensCamera).
final class TlkSignUpAvatarSheet: ViewController {
    private let presentationData: Gasutu
    /// The camera cell was tapped; the view is the cell, for the transition into the camera.
    var openCamera: ((UIView) -> Void)?
    /// The round crop editor's result (TGMediaAvatarMenuMixin `didFinishWithImage`); the sheet then leaves at once.
    var finishedWithImage: ((UIImage) -> Void)?
    /// Shows the editor over everything (the stock's TGOverlayControllerWindow, TGAttachmentCarouselItemView.m:1022).
    var presentEditor: ((UIViewController) -> Void)?
    /// Shows a Display controller (the editor's discard menu) in the window.
    var presentInWindow: ((ViewController) -> Void)?
    /// «Open Gallery» was pressed (the gallery is shown through `presentEditor`); for the caller's bookkeeping.
    var openGallery: (() -> Void)?
    /// The sheet is gone (cancel, dim tap or swipe); `manual` as the stock's `didDismiss(manual)`.
    var dismissed: ((Bool) -> Void)?

    private var sheetView: TlkSignUpAvatarSheetView {
        return (self.displayNode as! TlkSignUpAvatarSheetNode).sheetView
    }

    init(presentationData: Gasutu) {
        self.presentationData = presentationData
        super.init(navigationBarPresentationData: nil)
        self.statusBar.statusBarStyle = .Ignore
    }

    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func loadDisplayNode() {
        let theme = self.presentationData.theme.actionSheet
        let node = TlkSignUpAvatarSheetNode(sheetView: TlkSignUpAvatarSheetView(
            theme: theme,
            galleryTitle: self.presentationData.strings.ProfilePhoto_OpenGallery,
            cancelTitle: self.presentationData.strings.Common_Cancel
        ))
        self.displayNode = node
        self.displayNodeDidLoad()

        let sheetView = node.sheetView
        sheetView.openCamera = { [weak self] view in
            self?.openCamera?(view)
        }
        sheetView.openAsset = { [weak self] asset, view in
            self?.openEditor(asset: asset, fromView: view)
        }
        sheetView.openGallery = { [weak self] in
            self?.openGalleryPressed()
        }
        sheetView.dismissedBlock = { [weak self] manual in
            guard let self else {
                return
            }
            self.dismissed?(manual)
            // `didDismiss` → `legacyController?.dismiss()` (LegacyAvatarPicker.swift @ telenok-main 4586e98de3): the
            // sheet is a window presentation (`present(_, in: .window(.root))`), not a UIKit modal.
            self.dismiss()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.sheetView.presentIfNeeded()
    }

    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        self.sheetView.update(size: layout.size, safeInsets: layout.safeInsets, regularSizeClass: layout.metrics.widthClass == .regular)
    }

    /// The stock's `dismissAnimated:` from outside (the picker finished).
    func dismissSheet(manual: Bool) {
        self.sheetView.dismiss(manual: manual, velocity: 0.0, fast: false)
    }

    /// «Open Gallery» (TGMediaAvatarMenuMixin.m:182-193): the menu leaves animated and the gallery comes up at once
    /// (TlkSignUpAvatarGalleryController, `_displayMediaPicker`); when undetermined access is asked first and the
    /// picker opens whatever the answer; without access it opens empty, no alert (before sign-in the stock's access
    /// checker had no context: TlkAvatarGalleryRules.pickerOpensWithoutAccess).
    private func openGalleryPressed() {
        self.openGallery?()
        self.dismissSheet(manual: false)
        let present: () -> Void = { [weak self] in
            guard let self else {
                return
            }
            let gallery = TlkSignUpAvatarGalleryController(presentationData: self.presentationData)
            let finishedWithImage = self.finishedWithImage
            gallery.finishedWithImage = { image in
                finishedWithImage?(image)
            }
            let presentInWindow = self.presentInWindow
            gallery.presentInWindow = { controller in
                presentInWindow?(controller)
            }
            self.presentEditor?(gallery)
        }
        if TlkAvatarGalleryRules.pickerAsksWhenUndetermined && PHPhotoLibrary.authorizationStatus(for: .readWrite) == .notDetermined {
            PHPhotoLibrary.requestAuthorization(for: .readWrite, handler: { _ in
                DispatchQueue.main.async {
                    present()
                }
            })
        } else {
            present()
        }
    }

    /// A recent photo was tapped: TGAttachmentCarouselItemView's `openEditor` branch (:904-1062) — the round crop
    /// editor flies out of the cell, the cell hides until the way back.
    private func openEditor(asset: PHAsset, fromView: UIView) {
        let identifier = asset.localIdentifier
        let sheetView = self.sheetView
        let editor = TlkSignUpAvatarEditorController(item: .asset(asset), presentationData: self.presentationData, fromView: fromView, referenceFrame: { [weak sheetView] in
            // `referenceViewForAsset(asset)` in window coordinates, asked at each use (the cell may be reused).
            guard let view = sheetView?.transitionView(assetIdentifier: identifier) ?? Optional(fromView), let superview = view.superview else {
                return CGRect()
            }
            return superview.convert(view.frame, to: nil)
        })
        editor.setReferenceHidden = { [weak sheetView] hidden in
            sheetView?.setHiddenAsset(hidden ? identifier : nil, animated: !hidden)
        }
        editor.presentInWindow = { [weak self] controller in
            self?.presentInWindow?(controller)
        }
        editor.completion = { [weak self] image in
            // TGMediaAvatarMenuMixin.m:144-150: didFinishWithImage, commit (the editor slides away), the menu at once.
            guard let self else {
                return
            }
            self.finishedWithImage?(image)
            self.sheetView.dismissImmediately()
        }
        self.presentEditor?(editor)
    }
}

private final class TlkSignUpAvatarSheetNode: TKDisplayNode {
    let sheetView: TlkSignUpAvatarSheetView

    init(sheetView: TlkSignUpAvatarSheetView) {
        self.sheetView = sheetView
        super.init()
    }

    override func didLoad() {
        super.didLoad()
        self.view.addSubview(self.sheetView)
    }

    override func layout() {
        super.layout()
        self.sheetView.frame = self.bounds
    }
}

private final class TlkSignUpAvatarSheetView: UIView, UIGestureRecognizerDelegate {
    var openCamera: ((UIView) -> Void)?
    var openAsset: ((PHAsset, UIView) -> Void)?
    var openGallery: (() -> Void)?
    var dismissedBlock: ((Bool) -> Void)?

    private let dimView = UIControl()
    private let containerView = UIView()
    private let mainSection = UIView()
    private let footerSection = UIView()
    private let carousel: TlkSignUpAvatarCarousel
    private let galleryButton: TlkSignUpAvatarSheetButton
    private let cancelButton: TlkSignUpAvatarSheetButton

    private var size = CGSize()
    private var safeInsets = UIEdgeInsets()
    private var regularSizeClass = false
    private var menuHeight: CGFloat = 0.0
    private var presented = false
    private var dismissing = false
    private var gestureStart: CGFloat = 0.0

    init(theme: Posofok, galleryTitle: String, cancelTitle: String) {
        self.carousel = TlkSignUpAvatarCarousel(theme: theme)
        self.galleryButton = TlkSignUpAvatarSheetButton(title: galleryTitle, isCancel: false, theme: theme)
        self.cancelButton = TlkSignUpAvatarSheetButton(title: cancelTitle, isCancel: true, theme: theme)
        super.init(frame: CGRect())

        // TGMenuSheetDimView.backgroundColor (:245-248).
        self.dimView.backgroundColor = UIColor(white: 0.0, alpha: TlkAvatarSheetRules.dimAlpha)
        self.dimView.alpha = 0.0
        self.dimView.accessibilityIgnoresInvertColors = true
        self.dimView.addTarget(self, action: #selector(self.dimPressed), for: .touchUpInside)
        self.addSubview(self.dimView)
        self.addSubview(self.containerView)

        for section in [self.mainSection, self.footerSection] {
            section.backgroundColor = theme.opaqueItemBackgroundColor
            section.layer.cornerRadius = TlkAvatarSheetRules.cornerRadius
            section.clipsToBounds = true
            self.containerView.addSubview(section)
        }
        self.mainSection.addSubview(self.carousel)
        self.mainSection.addSubview(self.galleryButton)
        self.footerSection.addSubview(self.cancelButton)

        self.carousel.openCamera = { [weak self] view in
            self?.openCamera?(view)
        }
        self.carousel.openAsset = { [weak self] asset, view in
            self?.openAsset?(asset, view)
        }
        self.galleryButton.action = { [weak self] in
            self?.openGallery?()
        }
        self.cancelButton.action = { [weak self] in
            self?.dismiss(manual: true, velocity: 0.0, fast: false)
        }

        // `hasSwipeGesture = true` (TGMediaAvatarMenuMixin.m:82).
        let pan = UIPanGestureRecognizer(target: self, action: #selector(self.handlePan(_:)))
        pan.delegate = self
        self.containerView.addGestureRecognizer(pan)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(size: CGSize, safeInsets: UIEdgeInsets, regularSizeClass: Bool) {
        self.size = size
        self.safeInsets = safeInsets
        self.regularSizeClass = regularSizeClass
        self.layoutSheet()
    }

    private var menuWidth: CGFloat {
        return self.regularSizeClass ? TlkAvatarSheetRules.padMenuWidth : self.size.width
    }

    private func layoutSheet() {
        guard self.size.width > 0.0 else {
            return
        }
        self.dimView.frame = CGRect(origin: CGPoint(), size: self.size)

        let inset = TlkAvatarSheetRules.edgeInset(regularSizeClass: self.regularSizeClass)
        // `layoutSubviews` (TGMenuSheetView.m:697-701): the side insets give way to a larger safe area.
        let left = max(inset, self.regularSizeClass ? 0.0 : self.safeInsets.left)
        let right = max(inset, self.regularSizeClass ? 0.0 : self.safeInsets.right)
        let width = self.menuWidth - left - right
        let carouselHeight = TlkAvatarSheetRules.carouselHeight
        self.menuHeight = TlkAvatarSheetRules.menuHeight(carouselHeight: carouselHeight, regularSizeClass: self.regularSizeClass, screenHeight: self.size.height)

        let sheetFrame = TlkAvatarSheetRules.sheetFrame(containerSize: self.size, menuWidth: self.menuWidth, menuHeight: self.menuHeight, safeAreaBottom: self.safeInsets.bottom)
        let buttonHeight = TlkAvatarSheetRules.buttonHeight
        let mainHeight = carouselHeight + buttonHeight
        self.mainSection.frame = CGRect(x: sheetFrame.minX + left, y: sheetFrame.minY + inset, width: width, height: mainHeight)
        self.carousel.frame = CGRect(x: 0.0, y: 0.0, width: width, height: carouselHeight)
        self.galleryButton.frame = CGRect(x: 0.0, y: carouselHeight, width: width, height: buttonHeight)
        self.footerSection.frame = CGRect(x: sheetFrame.minX + left, y: self.mainSection.frame.maxY + TlkAvatarSheetRules.interSectionSpacing, width: width, height: buttonHeight)
        self.cancelButton.frame = self.footerSection.bounds

        if !self.presented {
            self.containerView.frame = CGRect(x: 0.0, y: TlkAvatarSheetRules.hiddenOffset(menuHeight: self.menuHeight, safeAreaBottom: self.safeInsets.bottom), width: self.size.width, height: self.size.height)
        } else if !self.dismissing {
            self.containerView.frame = CGRect(origin: CGPoint(x: 0.0, y: self.containerView.frame.minY), size: self.size)
        }
    }

    func setHiddenAsset(_ identifier: String?, animated: Bool) {
        self.carousel.setHiddenAsset(identifier, animated: animated)
    }

    func transitionView(assetIdentifier: String) -> UIView? {
        return self.carousel.transitionView(assetIdentifier: assetIdentifier)
    }

    /// `dismissAnimated:false` (TGMediaAvatarMenuMixin.m:142).
    func dismissImmediately() {
        if self.dismissing {
            return
        }
        self.dismissing = true
        self.carousel.stopCameraPreview()
        self.dimView.alpha = 0.0
        self.containerView.isHidden = true
        self.dismissedBlock?(false)
    }

    func presentIfNeeded() {
        guard !self.presented, self.size.width > 0.0 else {
            return
        }
        self.presented = true
        self.carousel.load()
        self.setDimHidden(false)
        self.animateContainer(to: 0.0, curve: TlkAvatarSheetRules.present, completion: nil)
    }

    func dismiss(manual: Bool, velocity: CGFloat, fast: Bool) {
        guard !self.dismissing else {
            return
        }
        self.dismissing = true
        self.carousel.stopCameraPreview()
        self.isUserInteractionEnabled = false
        self.setDimHidden(true)
        let target = TlkAvatarSheetRules.hiddenOffset(menuHeight: self.menuHeight, safeAreaBottom: self.safeInsets.bottom)
        let curve = TlkAvatarSheetRules.dismiss(fast: fast, velocity: velocity, position: target, currentOffset: self.containerView.frame.minY)
        self.animateContainer(to: target, curve: curve, completion: { [weak self] in
            self?.dismissedBlock?(manual)
        })
    }

    /// `setDimViewHidden:animated:` (TGMenuSheetController.m:1043-1052).
    private func setDimHidden(_ hidden: Bool) {
        UIView.animate(withDuration: TlkAvatarSheetRules.dimFadeDuration, animations: {
            self.dimView.alpha = hidden ? 0.0 : 1.0
        })
    }

    /// `animateSheetViewToPosition:velocity:type:completion:` (TGMenuSheetController.m:646-690).
    private func animateContainer(to position: CGFloat, curve: TlkAvatarSheetRules.Curve, completion: (() -> Void)?) {
        let change = {
            self.containerView.frame = CGRect(origin: CGPoint(x: 0.0, y: position), size: self.containerView.frame.size)
        }
        let curveOptions = UIView.AnimationOptions(rawValue: curve.curveOption << 16)
        if let damping = curve.damping {
            UIView.animate(withDuration: curve.duration, delay: curve.delay, usingSpringWithDamping: damping, initialSpringVelocity: curve.initialVelocity, options: [curveOptions, .allowAnimatedContent], animations: change, completion: { _ in
                completion?()
            })
        } else {
            UIView.animate(withDuration: curve.duration, delay: curve.delay, options: [curveOptions, .allowUserInteraction, .allowAnimatedContent], animations: change, completion: { _ in
                completion?()
            })
        }
    }

    @objc(ka7a7f03a) private func dimPressed() {
        // `dismissesByOutsideTap = true` (TGMediaAvatarMenuMixin.m:81) → `dismissAnimated:true manual:true`.
        self.dismiss(manual: true, velocity: 0.0, fast: false)
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        let location = recognizer.location(in: self).y
        switch recognizer.state {
        case .began:
            self.gestureStart = location
        case .changed:
            let offset = TlkAvatarSheetRules.swipeOffset(location - self.gestureStart)
            self.containerView.frame = CGRect(origin: CGPoint(x: 0.0, y: offset), size: self.containerView.frame.size)
        case .ended:
            let velocity = recognizer.velocity(in: self).y
            if velocity > TlkAvatarSheetRules.dismissVelocity {
                self.dismiss(manual: true, velocity: velocity, fast: false)
            } else {
                self.snapBack()
            }
        case .cancelled, .failed:
            self.snapBack()
        default:
            break
        }
    }

    /// `TGMenuSheetAnimationChange` back to 0 (:830, :837): the dismiss spring without velocity.
    private func snapBack() {
        self.animateContainer(to: 0.0, curve: TlkAvatarSheetRules.dismiss(fast: false, velocity: 0.0, position: 0.0, currentOffset: self.containerView.frame.minY), completion: nil)
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer else {
            return true
        }
        // TGMenuSheetController.m:1155-1170: a vertical pan moves the sheet, a horizontal one is the carousel's.
        let velocity = pan.velocity(in: self)
        return abs(velocity.y) > abs(velocity.x)
    }
}

/// TGMenuSheetButtonItemView (TGMenuSheetButtonItemView.m) on TGModernButton: 57 high, system 20 (medium for cancel),
/// accent title shrinking to 0.7, the highlighted background appearing at once and fading in 0.2 s.
final class TlkSignUpAvatarSheetButton: UIControl {
    var action: (() -> Void)?
    private let highlightView = UIView()
    private let titleLabel = UILabel()

    init(title: String, isCancel: Bool, theme: Posofok) {
        super.init(frame: CGRect())
        self.highlightView.backgroundColor = theme.opaqueItemHighlightedBackgroundColor
        self.highlightView.alpha = 0.0
        self.highlightView.isUserInteractionEnabled = false
        self.addSubview(self.highlightView)

        let size = TlkAvatarSheetRules.buttonFontSize
        self.titleLabel.font = TlkAvatarSheetRules.buttonUsesMediumWeight(isCancel: isCancel) ? UIFont.systemFont(ofSize: size, weight: .medium) : UIFont.systemFont(ofSize: size)
        self.titleLabel.textColor = theme.controlAccentColor
        self.titleLabel.textAlignment = .center
        self.titleLabel.adjustsFontSizeToFitWidth = true
        self.titleLabel.minimumScaleFactor = TlkAvatarSheetRules.buttonMinimumScaleFactor
        self.titleLabel.text = title
        self.addSubview(self.titleLabel)

        self.isExclusiveTouch = true
        self.isAccessibilityElement = true
        self.accessibilityLabel = title
        self.accessibilityTraits = .button
        self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override var isHighlighted: Bool {
        didSet {
            guard oldValue != self.isHighlighted else {
                return
            }
            // TGModernButton: on at once on touch down, faded on end/move/cancel (:53-71, :174-193).
            if self.isHighlighted {
                self.highlightView.alpha = 1.0
            } else {
                UIView.animate(withDuration: TlkAvatarSheetRules.highlightFadeDuration, animations: {
                    self.highlightView.alpha = 0.0
                })
            }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.highlightView.frame = self.bounds
        self.titleLabel.frame = self.bounds
    }

    @objc private func pressed() {
        self.action?()
    }
}

/// TGAttachmentCarouselItemView for the signup avatar: the camera cell first, then the camera roll's photos newest
/// first (at most 500), 84×84 rounded 5.5, 8 apart; no selection, no zoom; a tap opens the editor.
private final class TlkSignUpAvatarCarousel: UIView, UICollectionViewDataSource, UICollectionViewDelegate {
    var openCamera: ((UIView) -> Void)?
    var openAsset: ((PHAsset, UIView) -> Void)?

    private let collectionView: UICollectionView
    private let cameraCell = TlkSignUpAvatarCameraCell()
    /// Whether another account is signed in (the stock's `legacyContext`); the sign-up screen does not know it, so the
    /// fresh-install case: no camera.
    var hasSignedInAccount = false
    private let imageManager = PHCachingImageManager()
    private var fetchResult: PHFetchResult<PHAsset>?
    private var changeObserver: TlkSignUpAvatarLibraryObserver?
    /// `_hiddenItem`: the photo open in the editor.
    private var hiddenAssetIdentifier: String?

    init(theme: Posofok) {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = TlkAvatarSheetRules.carouselEdgeInset
        layout.itemSize = CGSize(width: TlkAvatarSheetRules.cellSide, height: TlkAvatarSheetRules.cellSide)
        let inset = TlkAvatarSheetRules.carouselEdgeInset
        layout.sectionInset = UIEdgeInsets(top: inset, left: TlkAvatarSheetRules.sectionLeftInset(hasCamera: true), bottom: inset, right: inset)
        self.collectionView = UICollectionView(frame: CGRect(), collectionViewLayout: layout)
        super.init(frame: CGRect())

        self.collectionView.backgroundColor = .clear
        self.collectionView.showsHorizontalScrollIndicator = false
        self.collectionView.alwaysBounceHorizontal = true
        self.collectionView.contentInsetAdjustmentBehavior = .never
        self.collectionView.dataSource = self
        self.collectionView.delegate = self
        self.collectionView.register(TlkSignUpAvatarAssetCell.self, forCellWithReuseIdentifier: "a")
        if TlkAvatarSheetRules.carouselForcesLeftToRight {
            // TGAttachmentCarouselItemView.m:262-263: the camera cell and the photos never flip in a right-to-left
            // language (the camera cell is placed by frame, the flow layout would mirror only the photos).
            self.collectionView.semanticContentAttribute = .forceLeftToRight
        }
        self.addSubview(self.collectionView)
        // The camera cell scrolls with the photos (TGAttachmentCarouselItemView.m:234: a subview of the collection).
        self.collectionView.addSubview(self.cameraCell)
        self.cameraCell.tapped = { [weak self] in
            guard let self, TlkAvatarSheetRules.cameraCellOpensCamera(hasSignedInAccount: self.hasSignedInAccount) else {
                return
            }
            self.openCamera?(self.cameraCell)
        }
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        if let changeObserver = self.changeObserver {
            PHPhotoLibrary.shared().unregisterChangeObserver(changeObserver)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.collectionView.frame = self.bounds
        var cameraFrame = TlkAvatarSheetRules.cameraCellFrame
        cameraFrame.origin.y = TlkAvatarSheetRules.carouselEdgeInset
        self.cameraCell.frame = cameraFrame
    }

    /// `authorizationStatusSignal` → the camera roll, reversed; anything but access leaves only the camera cell.
    func load() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            self.fetch()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite, handler: { [weak self] status in
                DispatchQueue.main.async {
                    if status == .authorized || status == .limited {
                        self?.fetch()
                    }
                }
            })
        default:
            break
        }
    }

    private func fetch() {
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.fetchLimit = TlkAvatarSheetRules.displayedAssetLimit
        self.fetchResult = PHAsset.fetchAssets(with: options)
        if self.changeObserver == nil {
            let changeObserver = TlkSignUpAvatarLibraryObserver(changed: { [weak self] change in
                self?.libraryChanged(change)
            })
            self.changeObserver = changeObserver
            PHPhotoLibrary.shared().register(changeObserver)
        }
        self.collectionView.reloadData()
    }

    private func libraryChanged(_ change: PHChange) {
        guard let fetchResult = self.fetchResult, let details = change.changeDetails(for: fetchResult) else {
            return
        }
        self.fetchResult = details.fetchResultAfterChanges
        self.collectionView.reloadData()
    }

    /// `updateHiddenCellAnimated:` (TGAttachmentCarouselItemView.m:1139-1143): the visible cells only.
    func setHiddenAsset(_ identifier: String?, animated: Bool) {
        self.hiddenAssetIdentifier = identifier
        for case let cell as TlkSignUpAvatarAssetCell in self.collectionView.visibleCells {
            cell.setImageHidden(identifier != nil && cell.assetIdentifier == identifier, animated: animated)
        }
    }

    /// `menuView:willDisappearAnimated:` → `[_cameraView stopPreview]` (TGAttachmentCarouselItemView.m:1249-1255).
    func stopCameraPreview() {
        self.cameraCell.stopPreview()
    }

    func transitionView(assetIdentifier: String) -> UIView? {
        for case let cell as TlkSignUpAvatarAssetCell in self.collectionView.visibleCells where cell.assetIdentifier == assetIdentifier {
            return cell.transitionView
        }
        return nil
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return min(self.fetchResult?.count ?? 0, TlkAvatarSheetRules.displayedAssetLimit)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "a", for: indexPath) as! TlkSignUpAvatarAssetCell
        if let asset = self.fetchResult?.object(at: indexPath.item) {
            let scale = self.window?.screen.scale ?? UIScreen.main.scale
            let side = TlkAvatarSheetRules.cellSide * scale
            cell.setAsset(asset, manager: self.imageManager, targetSize: CGSize(width: side, height: side))
        }
        if let hiddenAssetIdentifier = self.hiddenAssetIdentifier {
            cell.setImageHidden(cell.assetIdentifier == hiddenAssetIdentifier, animated: false)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let asset = self.fetchResult?.object(at: indexPath.item), let cell = collectionView.cellForItem(at: indexPath) as? TlkSignUpAvatarAssetCell else {
            return
        }
        self.openAsset?(asset, cell.transitionView)
    }
}

/// The camera roll's change feed, delivered on the main queue (PHPhotoLibrary calls it on its own queue).
private final class TlkSignUpAvatarLibraryObserver: NSObject, PHPhotoLibraryChangeObserver {
    private let changed: (PHChange) -> Void

    init(changed: @escaping (PHChange) -> Void) {
        self.changed = changed
        super.init()
    }

    func photoLibraryDidChange(_ changeInstance: PHChange) {
        let changed = self.changed
        DispatchQueue.main.async {
            changed(changeInstance)
        }
    }
}

/// TGAttachmentAssetCell without the check button and the video gradient (signup shows photos only).
private final class TlkSignUpAvatarAssetCell: UICollectionViewCell {
    private let imageView = UIImageView()
    private var requestId: PHImageRequestID?
    private weak var manager: PHImageManager?
    private(set) var assetIdentifier: String?

    /// TGAttachmentAssetCell's image view: the editor's transition source (TGModernGalleryTransitionView).
    var transitionView: UIView {
        return self.imageView
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.imageView.contentMode = .scaleAspectFill
        self.imageView.clipsToBounds = true
        self.imageView.layer.cornerRadius = TlkAvatarSheetRules.cellCornerRadius
        // TGAttachmentAssetCell.m:62-64.
        self.imageView.accessibilityIgnoresInvertColors = true
        self.contentView.addSubview(self.imageView)
        self.isAccessibilityElement = true
        self.accessibilityTraits = [.image, .button]
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.imageView.frame = self.contentView.bounds
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        if let requestId = self.requestId {
            self.manager?.cancelImageRequest(requestId)
        }
        self.requestId = nil
        self.imageView.image = nil
        self.imageView.isHidden = false
    }

    /// `setHidden:animated:` (TGAttachmentAssetCell.m:154-187): the image hides; on the way back the cell's other views
    /// fade in over 0.2 s — the sign-up cell has none (no check button, no video gradient), so only the image returns.
    func setImageHidden(_ hidden: Bool, animated: Bool) {
        if hidden == self.imageView.isHidden {
            return
        }
        self.imageView.isHidden = hidden
    }

    func setAsset(_ asset: PHAsset, manager: PHImageManager, targetSize: CGSize) {
        self.manager = manager
        self.assetIdentifier = asset.localIdentifier
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true
        let identifier = asset.localIdentifier
        self.requestId = manager.requestImage(for: asset, targetSize: targetSize, contentMode: .aspectFill, options: options, resultHandler: { [weak self] image, _ in
            guard let self, self.assetIdentifier == identifier else {
                return
            }
            self.imageView.image = image
        })
    }
}

/// TGAttachmentCameraView (telenok-main 4586e98de3) for the signup: the front lens's live picture in an 84×84 cell
/// rounded 5.5, under the stock's start image until capture starts (then a 0.4 s ease-in-out fade), the
/// «Chat/Attach Menu/Camera» icon 3 from the top-right corner. Capture starts with the cell (`startPreview` right after
/// `initForSelfPortrait:`, TGAttachmentCarouselItemView.m:233-235) and stops when the sheet goes (`stopPreview`, :1249-1255).
/// Without a camera (the simulator, `PGCamera.cameraAvailable` false) the start image stays. The picture is kept
/// upright by the preview's connection (TlkLensPreviewView.syncOrientation) where the stock turned its wrapper view.
private final class TlkSignUpAvatarCameraCell: UIView {
    var tapped: (() -> Void)?
    private let previewView: Sezonina
    private let startImageView = UIImageView()
    private let iconView = UIImageView()
    private var camera: Gikodog?
    private var previewingDisposable: Zinetu?

    init() {
        let cameraImpl = TlkLensCamera.shared
        self.previewView = cameraImpl.makeCameraSimplePreviewView(frame: CGRect(), main: true, roundVideo: false)
        super.init(frame: CGRect())
        self.backgroundColor = .black
        self.layer.cornerRadius = TlkAvatarSheetRules.cellCornerRadius
        self.clipsToBounds = true
        self.previewView.accessibilityIgnoresInvertColors = true
        self.addSubview(self.previewView)
        self.startImageView.image = UIImage(bundleImageName: TlkAvatarSheetRules.cameraStartImageName)
        self.startImageView.contentMode = .scaleAspectFill
        self.startImageView.clipsToBounds = true
        self.startImageView.accessibilityIgnoresInvertColors = true
        self.addSubview(self.startImageView)
        self.iconView.image = UIImage(bundleImageName: "Chat/Attach Menu/fwct6j32za")
        self.iconView.accessibilityIgnoresInvertColors = true
        self.addSubview(self.iconView)
        self.isAccessibilityElement = true
        self.accessibilityTraits = .button
        self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tap)))

        #if targetEnvironment(simulator)
        let isSimulator = true
        #else
        let isSimulator = false
        #endif
        if TlkAvatarSheetRules.cameraCaptures(isSimulator: isSimulator, cameraSourceAvailable: UIImagePickerController.isSourceTypeAvailable(.camera)) {
            let camera = cameraImpl.makeCamera(
                configuration: Camera.Configuration(
                    preset: .photo,
                    position: TlkAvatarSheetRules.cameraUsesFrontLens ? .front : .back,
                    isDualEnabled: false,
                    audio: false,
                    photo: true,
                    metadata: false,
                    captureMode: .photo
                ),
                previewView: self.previewView,
                secondaryPreviewView: nil
            )
            self.camera = camera
            self.previewingDisposable = (self.previewView.isPreviewing
            |> filter { $0 }
            |> take(1)
            |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                self?.fadeStartImage()
            })
            camera.startCapture()
        }
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.previewingDisposable?.dispose()
        self.camera?.stopCapture(invalidate: true)
    }

    /// `stopPreview` (TGAttachmentCameraView.m:203-208): the sheet is going; the camera is released.
    func stopPreview() {
        self.previewingDisposable?.dispose()
        self.previewingDisposable = nil
        self.camera?.stopCapture(invalidate: true)
        self.camera = nil
    }

    /// `endTransitionAnimated:true` (TGCameraPreviewView.m:247-262).
    private func fadeStartImage() {
        let curve = TlkAvatarSheetRules.cameraStartImageFade
        let startImageView = self.startImageView
        UIView.animate(withDuration: curve.duration, delay: curve.delay, options: [UIView.AnimationOptions(rawValue: curve.curveOption << 16), .beginFromCurrentState], animations: {
            startImageView.alpha = 0.0
        }, completion: { _ in
            startImageView.removeFromSuperview()
        })
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.previewView.frame = self.bounds
        self.startImageView.frame = self.bounds
        let iconSize = self.iconView.image?.size ?? CGSize()
        let origin = TlkAvatarSheetRules.cameraIconOrigin(cellWidth: self.bounds.width, iconSize: iconSize, screenPixel: UIScreenPixel)
        self.iconView.frame = CGRect(origin: origin, size: iconSize)
    }

    @objc private func tap() {
        self.tapped?()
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
