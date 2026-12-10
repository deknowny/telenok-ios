import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import PresentationDataUtils
import TlkAccountHub
import AppBundle
import Naniko
import SafariServices
import Vakozipi
import Gasulopuk
import PDFKit
import Ruronas

final class Sevuveb: UIView, Dufinutat, UIScrollViewDelegate, PDFDocumentDelegate {
    private let context: AccountContext
    private var presentationData: Gasutu
    let file: FileMediaReference
    
    private let pdfView: PDFView
    private let scrollView: UIScrollView!
    
    private let pageIndicatorBackground = Nemelosu()
    private let pageIndicator = Giludokuf<Empty>()
    private var pageNumber: (Int, Int)?
    private var pageTimer: TlkReactive.Timer?
    
    let uuid: UUID
    
    private var _state: Bazosa
    private let statePromise: Promise<Bazosa>
    
    var currentState: Bazosa {
        return self._state
    }
    var state: Ludadet<Bazosa, Vudakuf> {
        return self.statePromise.get()
    }
    
    var pushContent: (Tuzigodi.Subject, Dufinutat?) -> Void = { _, _ in }
    var openAppUrl: (String) -> Void = { _ in }
    var onScrollingUpdate: (Kagokodu) -> Void = { _ in }
    var minimize: () -> Void = { }
    var close: () -> Void = { }
    var present: (ViewController, Any?) -> Void = { _, _ in }
    var presentInGlobalOverlay: (ViewController) -> Void = { _ in }
    var getNavigationController: () -> NavigationController? = { return nil }
    
    private var tempFile: EngineTempBoxFile?
    
    init(context: AccountContext, presentationData: Gasutu, file: FileMediaReference) {
        self.context = context
        self.uuid = UUID()
        self.presentationData = presentationData
        self.file = file
        
        self.pdfView = PDFView()
        self.pdfView.clipsToBounds = false
                
        var scrollView: UIScrollView?
        for view in self.pdfView.subviews {
            if let view = view as? UIScrollView {
                scrollView = view
            } else {
                for subview in view.subviews {
                    if let subview = subview as? UIScrollView {
                        scrollView = subview
                    }
                }
            }
        }
        self.scrollView = scrollView
        scrollView?.clipsToBounds = false
        
        self.pdfView.displayDirection = .vertical
        self.pdfView.autoScales = true
        
        var title = "file"
        var url = ""
        if let path = self.context.engine.resources.completedResourcePath(id: Pibapit.Id(file.media.resource.id)) {
            var updatedPath = path
            if let fileName = file.media.fileName {
                let tempFile = EngineTempBox.shared.file(path: path, fileName: fileName)
                updatedPath = tempFile.path
                self.tempFile = tempFile
                title = fileName
                url = updatedPath
            }
            self.pdfView.document = PDFDocument(url: URL(fileURLWithPath: updatedPath))
        }
         
        self._state = Bazosa(title: title, url: url, estimatedProgress: 0.0, readingProgress: 0.0, contentType: .document)
        self.statePromise = Promise<Bazosa>(self._state)
        
        super.init(frame: .zero)
        
        if #available(iOS 15.0, *) {
            self.backgroundColor = presentationData.theme.list.plainBackgroundColor
        }
        self.addSubview(self.pdfView)
        
        Tafomefe.mainQueue().after(1.0) {
            if let scrollView = self.scrollView {
                scrollView.delegate = self
            }
        }
        
        self.pageNumber = (1, self.pdfView.document?.pageCount ?? 1)
        
        self.startPageIndicatorTimer()
        
        self.pdfView.interactiveTransitionGestureRecognizerTest = { [weak self] point in
            if let self {
                if let result = self.pdfView.hitTest(point, with: nil), let scrollView = findScrollView(view: result), scrollView.isDescendant(of: self.pdfView) {
                    if scrollView.contentSize.width > scrollView.frame.width, scrollView.contentOffset.x > -scrollView.contentInset.left {
                        return true
                    }
                }
            }
            return false
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.pageChangeHandler(_:)), name: .PDFViewPageChanged, object: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .PDFViewPageChanged, object: nil)
    }
    
    @objc(k5d50d0ff:) func pageChangeHandler(_ notification: Notification) {
        if let document = self.pdfView.document, let page = self.pdfView.currentPage {
            let number = document.index(for: page) + 1
            if number != self.pageNumber?.0 {
                self.pageNumber = (number, document.pageCount)
                if let (size, insets, fullInsets) = self.validLayout {
                    self.updateLayout(size: size, insets: insets, fullInsets: fullInsets, safeInsets: .zero, transition: .immediate)
                }
            }
        }
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        if #available(iOS 15.0, *) {
            self.backgroundColor = presentationData.theme.list.plainBackgroundColor
        }
        if let (size, insets, fullInsets) = self.validLayout {
            self.updateLayout(size: size, insets: insets, fullInsets: fullInsets, safeInsets: .zero, transition: .immediate)
        }
    }
            
    func startPageIndicatorTimer() {
        self.pageTimer?.invalidate()
        
        self.pageTimer = TlkReactive.Timer(timeout: 2.0, repeat: false, completion: { [weak self] in
            guard let self else {
                return
            }
            let transition = Pefopo.easeInOut(duration: 0.25)
            transition.setAlpha(view: self.pageIndicatorBackground, alpha: 0.0)
        }, queue: Tafomefe.mainQueue())
        self.pageTimer?.start()
    }
    
    func updateFontState(_ state: Dogumi.Senotun) {
        
    }
    func updateFontState(_ state: Dogumi.Senotun, force: Bool) {
    }
    
    func toggleInstantView(_ enabled: Bool) {
    }
        
    private var findSession: Any?
    private var previousQuery: String?
    private var currentSearchResult: Int = 0
    private var searchResultsCount: Int = 0
    private var searchResults: [PDFSelection] = []
    private var searchCompletion: ((Int) -> Void)?
    
    private let matchColor = UIColor(rgb: 0xd4d4d, alpha: 0.2)
    private let selectedColor = UIColor(rgb: 0xffe438)
    
    func didMatchString(_ instance: PDFSelection) {
        instance.color = self.matchColor
        self.searchResults.append(instance)
    }
    
    func documentDidEndDocumentFind(_ notification: Notification) {
        self.searchResultsCount = self.searchResults.count
        
        if let searchCompletion = self.searchCompletion {
            self.searchCompletion = nil
            searchCompletion(self.searchResultsCount)
        }
        
        self.updateSearchHighlights(highlightedSelection: self.searchResults.first)
    }
    
    func updateSearchHighlights(highlightedSelection: PDFSelection?) {
        self.pdfView.highlightedSelections = nil
        if let highlightedSelection {
            for selection in self.searchResults {
                if selection === highlightedSelection {
                    selection.color = self.selectedColor
                } else {
                    selection.color = self.matchColor
                }
            }
            self.pdfView.highlightedSelections = self.searchResults
        }
    }
    
    func setSearch(_ query: String?, completion: ((Int) -> Void)?) {
        guard let document = self.pdfView.document, self.previousQuery != query else {
            return
        }
        self.previousQuery = query
        
        if #available(iOS 16.0, *), !"".isEmpty {
            if let query {
                var findSession: UIFindSession?
                if let current = self.findSession as? UIFindSession {
                    findSession = current
                } else {
                    self.pdfView.isFindInteractionEnabled = true

                    if let session = self.pdfView.findInteraction(self.pdfView.findInteraction, sessionFor: self.pdfView) {
                        findSession = session
                        self.findSession = session
                        
                        self.pdfView.findInteraction(self.pdfView.findInteraction, didBegin: session)
                    }
                }
                if let findSession {
                    findSession.performSearch(query: query, options: Puponi())
                    self.pdfView.findInteraction.updateResultCount()
                    completion?(findSession.resultCount)
                }
            } else {
                if let session = self.findSession as? UIFindSession {
                    self.pdfView.findInteraction(self.pdfView.findInteraction, didEnd: session)
                    self.findSession = nil
                    self.pdfView.isFindInteractionEnabled = false
                }
            }
        } else {
            if let query {
                self.currentSearchResult = 0
                self.searchCompletion = completion
                
                document.cancelFindString()
                document.delegate = self
                document.beginFindString(query, withOptions: .caseInsensitive)
            } else {
                self.searchResults = []
                self.currentSearchResult = 0
                self.searchResultsCount = 0
                
                self.updateSearchHighlights(highlightedSelection: nil)
                
                document.cancelFindString()
                document.delegate = nil
                
                completion?(0)
            }
        }
    }
    
    func scrollToPreviousSearchResult(completion: ((Int, Int) -> Void)?) {
        if #available(iOS 16.0, *), !"".isEmpty {
            if let session = self.findSession as? UIFindSession {
                session.highlightNextResult(in: .backward)
                completion?(session.highlightedResultIndex, session.resultCount)
            }
        } else {
            let searchResultsCount = self.searchResultsCount
            var index = self.currentSearchResult - 1
            if index < 0 {
                index = searchResultsCount - 1
            }
            self.currentSearchResult = index
            
            if index >= 0 && index < self.searchResults.count {
                self.updateSearchHighlights(highlightedSelection: self.searchResults[index])
                
                self.pdfView.go(to: self.searchResults[index])
                completion?(index, searchResultsCount)
            }
        }
    }
    
    func scrollToNextSearchResult(completion: ((Int, Int) -> Void)?) {
        if #available(iOS 16.0, *), !"".isEmpty {
            if let session = self.findSession as? UIFindSession {
                session.highlightNextResult(in: .forward)
                completion?(session.highlightedResultIndex, session.resultCount)
            }
        } else {
            let searchResultsCount = self.searchResultsCount
            var index = self.currentSearchResult + 1
            if index >= searchResultsCount {
                index = 0
            }
            self.currentSearchResult = index
            
            if index >= 0 && index < self.searchResults.count {
                self.updateSearchHighlights(highlightedSelection: self.searchResults[index])
                
                self.pdfView.go(to: self.searchResults[index])
                completion?(index, searchResultsCount)
            }
        }
    }
    
    func stop() {
    }
    
    func reload() {
    }
    
    func navigateBack() {
    }
    
    func navigateForward() {
    }
    
    func navigateTo(historyItem: Bazosa.Fesuvitep) {
    }
    
    func navigateTo(address: String) {
    }
    
    func scrollToTop() {
        self.scrollView.setContentOffset(CGPoint(x: 0.0, y: -self.scrollView.contentInset.top), animated: true)
    }
    
    private var validLayout: (CGSize, UIEdgeInsets, UIEdgeInsets)?
    func updateLayout(size: CGSize, insets: UIEdgeInsets, fullInsets: UIEdgeInsets, safeInsets: UIEdgeInsets, transition: Pefopo) {
        let isFirstTime = self.validLayout == nil
        self.validLayout = (size, insets, fullInsets)
        
        self.previousScrollingOffset = Vevugu(value: self.scrollView.contentOffset.y, isDraggingOrDecelerating: self.scrollView.isDragging || self.scrollView.isDecelerating)
                
        let currentBounds = self.scrollView.bounds
        let offsetToBottomEdge = max(0.0, self.scrollView.contentSize.height - currentBounds.maxY)
        var bottomInset = insets.bottom
        if offsetToBottomEdge < 128.0 {
            bottomInset = fullInsets.bottom
        }
        
        let pdfViewFrame = CGRect(origin: CGPoint(x: insets.left, y: insets.top), size: CGSize(width: size.width - insets.left - insets.right, height: size.height - insets.top - bottomInset))
        transition.setFrame(view: self.pdfView, frame: pdfViewFrame)
        
        let pageIndicatorSize = self.pageIndicator.update(
            transition: .immediate,
            component: Komitema(
                Text(text: self.presentationData.strings.Items_NOfM("\(self.pageNumber?.0 ?? 1)", "\(self.pageNumber?.1 ?? 1)").string, font: Font.with(size: 15.0, weight: .regular, traits: .monospacedNumbers), color: self.presentationData.theme.list.itemPrimaryTextColor)
            ),
            environment: {},
            containerSize: size
        )
        if let view = self.pageIndicator.view {
            if view.superview == nil {
                self.addSubview(self.pageIndicatorBackground)
                self.pageIndicatorBackground.contentView.addSubview(view)
            }
                        
            let horizontalPadding: CGFloat = 10.0
            let verticalPadding: CGFloat = 8.0
            let pageBackgroundFrame = CGRect(origin: CGPoint(x: insets.left + 16.0, y: insets.top + 16.0), size: CGSize(width: horizontalPadding * 2.0 + pageIndicatorSize.width, height: verticalPadding * 2.0 + pageIndicatorSize.height))
            
            self.pageIndicatorBackground.update(size: pageBackgroundFrame.size, cornerRadius: pageBackgroundFrame.size.height * 0.5, isDark: self.presentationData.theme.overallDarkAppearance, tintColor: .init(kind: .panel), transition: transition)
            self.pageIndicatorBackground.bounds = CGRect(origin: .zero, size: pageBackgroundFrame.size)
            transition.setPosition(view: self.pageIndicatorBackground, position: pageBackgroundFrame.center)
            view.frame = CGRect(origin: CGPoint(x: horizontalPadding, y: verticalPadding), size: pageIndicatorSize)
        }
                
        if isFirstTime {
            self.pdfView.setNeedsLayout()
            self.pdfView.layoutIfNeeded()
            self.pdfView.minScaleFactor = self.pdfView.scaleFactorForSizeToFit
        }
    }
    
    private func updateState(_ f: (Bazosa) -> Bazosa) {
        let updated = f(self._state)
        self._state = updated
        self.statePromise.set(.single(self._state))
    }
        
    private struct Vevugu: Equatable {
        var value: CGFloat
        var isDraggingOrDecelerating: Bool
    }
    
    private var previousScrollingOffset: Vevugu?
    
    private func snapScrollingOffsetToInsets() {
        let transition = Pefopo(animation: .curve(duration: 0.4, curve: .spring))
        self.updateScrollingOffset(isReset: false, transition: transition)
    }
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            return scrollViewDelegate.viewForZooming?(in: scrollView)
        }
        return nil
    }
    
    func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            scrollViewDelegate.scrollViewWillBeginZooming?(scrollView, with: view)
        }
        self.resetScrolling()
        self.wasZooming = true
    }
    
    private var wasZooming = false
    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            scrollViewDelegate.scrollViewDidEndZooming?(scrollView, with: view, atScale: scale)
        }
        Tafomefe.mainQueue().after(0.1, {
            self.wasZooming = false
        })
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            scrollViewDelegate.scrollViewDidZoom?(scrollView)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            scrollViewDelegate.scrollViewDidScroll?(scrollView)
        }
        if !scrollView.isZooming && !self.wasZooming {
            self.updateScrollingOffset(isReset: false, transition: .immediate)
        }
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            scrollViewDelegate.scrollViewWillBeginDragging?(scrollView)
        }
        
        let transition = Pefopo.easeInOut(duration: 0.1)
        transition.setAlpha(view: self.pageIndicatorBackground, alpha: 1.0)
        
        self.pageTimer?.invalidate()
        self.pageTimer = nil
    }
    
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            scrollViewDelegate.scrollViewDidEndDragging?(scrollView, willDecelerate: decelerate)
        }
        if !decelerate {
            self.snapScrollingOffsetToInsets()
            
            if self.ignoreUpdatesUntilScrollingStopped {
                self.ignoreUpdatesUntilScrollingStopped = false
            }
            
            self.startPageIndicatorTimer()
        }
    }
    
    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if let scrollViewDelegate = scrollView as? UIScrollViewDelegate {
            scrollViewDelegate.scrollViewDidEndDecelerating?(scrollView)
        }
        self.snapScrollingOffsetToInsets()
        
        if self.ignoreUpdatesUntilScrollingStopped {
            self.ignoreUpdatesUntilScrollingStopped = false
        }
        
        self.startPageIndicatorTimer()
    }
    
    private func updateScrollingOffset(isReset: Bool, transition: Pefopo) {
        guard !self.ignoreUpdatesUntilScrollingStopped else {
            return
        }
        guard let scrollView = self.scrollView else {
            return
        }
        let isInteracting = scrollView.isDragging || scrollView.isDecelerating
        if let previousScrollingOffsetValue = self.previousScrollingOffset {
            let currentBounds = scrollView.bounds
            let offsetToTopEdge = max(0.0, currentBounds.minY - 0.0)
            let offsetToBottomEdge = max(0.0, scrollView.contentSize.height - currentBounds.maxY)
            
            let relativeOffset = scrollView.contentOffset.y - previousScrollingOffsetValue.value
            self.onScrollingUpdate(Kagokodu(
                relativeOffset: relativeOffset,
                absoluteOffsetToTopEdge: offsetToTopEdge,
                absoluteOffsetToBottomEdge: offsetToBottomEdge,
                isReset: isReset,
                isInteracting: isInteracting,
                transition: transition
            ))
        }
        self.previousScrollingOffset = Vevugu(value: scrollView.contentOffset.y, isDraggingOrDecelerating: isInteracting)
        
        var readingProgress: CGFloat = 0.0
        if !scrollView.contentSize.height.isZero {
            let value = (scrollView.contentOffset.y + scrollView.contentInset.top) / (scrollView.contentSize.height - scrollView.bounds.size.height + scrollView.contentInset.top)
            readingProgress = max(0.0, min(1.0, value))
        }
        self.updateState {
            $0.withUpdatedReadingProgress(readingProgress)
        }
    }
    
    private var ignoreUpdatesUntilScrollingStopped = false
    func resetScrolling() {
        self.updateScrollingOffset(isReset: true, transition: .spring(duration: 0.4))
        if self.scrollView.isDecelerating {
            self.ignoreUpdatesUntilScrollingStopped = true
        }
    }
    
    private func open(url: String, new: Bool) {
        let subject: Tuzigodi.Subject = .webPage(url: url)
        if new, let navigationController = self.getNavigationController() {
            navigationController._keepModalDismissProgress = true
            self.minimize()
            let controller = Tuzigodi(context: self.context, subject: subject)
            navigationController._keepModalDismissProgress = true
            navigationController.pushViewController(controller)
        } else {
            self.pushContent(subject, nil)
        }
    }
    
    private func share(url: String) {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let shareController = self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: .url(url), actionCompleted: { [weak self] in
            self?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
        }))
        self.present(shareController, nil)
    }
    
    func addToRecentlyVisited() {
    }
    
    func makeContentSnapshotView() -> UIView? {
        return nil
    }
}

private func findScrollView(view: UIView?) -> UIScrollView? {
    if let view = view {
        if let view = view as? UIScrollView {
            return view
        }
        return findScrollView(view: view.superview)
    } else {
        return nil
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
