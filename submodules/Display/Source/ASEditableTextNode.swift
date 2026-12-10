import Foundation
import UIKit
import TKRender
import TlkUtils

// The editable text node in Swift: UITextView over our TextKit stack, replacing AsyncDisplayKit's Objective-C++
// TKEditableTextNode, ASTextKitComponents, ASTextNodeWordKerner, ASTextKitContext and ASLayoutManager
// (submodules/AsyncDisplayKit/Source/TKEditableTextNode.mm and the rest @591d0d8f40 telenok-main). Same names and
// behaviour so Feraket and the screens keep working; the arithmetic is TlkEditableTextRules (host-tested).

public final class TKEditableTextNodeTargetForAction: NSObject {
    public let target: Any?

    public init(target: Any?) {
        self.target = target
        super.init()
    }
}

@objc public protocol ASEditableTextNodeDelegate: NSObjectProtocol {
    @objc optional func editableTextNodeShouldBeginEditing(_ editableTextNode: TKEditableTextNode) -> Bool
    @objc optional func editableTextNodeDidBeginEditing(_ editableTextNode: TKEditableTextNode)
    @objc optional func editableTextNode(_ editableTextNode: TKEditableTextNode, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool
    @objc optional func editableTextNodeDidChangeSelection(_ editableTextNode: TKEditableTextNode, fromSelectedRange: NSRange, toSelectedRange: NSRange, dueToEditing: Bool)
    @objc optional func editableTextNodeDidUpdateText(_ editableTextNode: TKEditableTextNode)
    @objc optional func editableTextNodeDidFinishEditing(_ editableTextNode: TKEditableTextNode)
    @objc optional func editableTextNodeShouldCopy(_ editableTextNode: TKEditableTextNode) -> Bool
    @objc optional func editableTextNodeShouldPaste(_ editableTextNode: TKEditableTextNode) -> Bool
    @objc optional func editableTextNodeTarget(forAction action: Selector) -> TKEditableTextNodeTargetForAction?
    @objc optional func editableTextNodeShouldReturn(_ editableTextNode: TKEditableTextNode) -> Bool
    @objc optional func editableTextNodeBackspaceWhileEmpty(_ editableTextNode: TKEditableTextNode)
    @available(iOS 16.0, *)
    @objc optional func editableTextNodeMenu(_ editableTextNode: TKEditableTextNode, forTextRange textRange: NSRange, suggestedActions: [UIMenuElement]) -> UIMenu
}

// MARK: - TextKit stack

/// ASCustomTextContainer: the first line of a block quote is 100 pt narrower (room for the quote's decoration).
private final class EditableTextContainer: NSTextContainer {
    override var isSimpleRectangularTextContainer: Bool {
        return false
    }

    override func lineFragmentRect(forProposedRect proposedRect: CGRect, at characterIndex: Int, writingDirection baseWritingDirection: NSWritingDirection, remaining remainingRect: UnsafeMutablePointer<CGRect>?) -> CGRect {
        var result = super.lineFragmentRect(forProposedRect: proposedRect, at: characterIndex, writingDirection: baseWritingDirection, remaining: remainingRect)
        guard let textStorage = self.layoutManager?.textStorage else {
            return result
        }
        let quoteKey = NSAttributedString.Key(tlkLit("kwvf4bljqc36iwda7rd6mcttkiwhpyiela"))
        if characterIndex >= 0 && characterIndex < textStorage.length {
            guard let blockQuote = textStorage.attribute(quoteKey, at: characterIndex, effectiveRange: nil) as? NSObject else {
                return result
            }
            var previousIsQuoted = false
            var sameQuoteAsPrevious = false
            if characterIndex != 0 {
                if let previous = textStorage.attribute(quoteKey, at: characterIndex - 1, effectiveRange: nil) as? NSObject {
                    previousIsQuoted = true
                    sameQuoteAsPrevious = blockQuote.isEqual(previous)
                }
            }
            if TlkEditableTextRules.isBlockquoteFirstLine(characterIndex: characterIndex, previousIsQuoted: previousIsQuoted, sameQuoteAsPrevious: sameQuoteAsPrevious) {
                result.size.width -= TlkEditableTextRules.blockquoteFirstLineInset
            }
        }
        return result
    }
}

/// ASCustomLayoutManager: custom emoji are drawn by their own layers, so their glyphs are not drawn.
private final class EditableLayoutManager: NSLayoutManager {
    override func showCGGlyphs(_ glyphs: UnsafePointer<CGGlyph>, positions: UnsafePointer<CGPoint>, count glyphCount: Int, font: UIFont, textMatrix: CGAffineTransform, attributes: [NSAttributedString.Key: Any] = [:], in context: CGContext) {
        if attributes[NSAttributedString.Key(tlkLit("jjagyddyckfjcwzpqusnan56cbpmv4zbwm3a"))] != nil {
            return
        }
        for i in 0 ..< glyphCount {
            super.showCGGlyphs(glyphs.advanced(by: i), positions: positions.advanced(by: i), count: 1, font: font, textMatrix: textMatrix, attributes: attributes, in: context)
        }
    }
}

/// ASTextKitComponents: storage, layout manager and container wired together, plus the text view showing them.
private final class EditableTextKitComponents {
    let textStorage: NSTextStorage
    let layoutManager: NSLayoutManager
    let textContainer: NSTextContainer
    var textView: EditableTextKitTextView?

    init(attributedSeedString: NSAttributedString?, textContainerSize: CGSize) {
        if let attributedSeedString {
            self.textStorage = NSTextStorage(attributedString: attributedSeedString)
        } else {
            self.textStorage = NSTextStorage()
        }
        self.layoutManager = EditableLayoutManager()
        self.textStorage.addLayoutManager(self.layoutManager)
        self.textContainer = EditableTextContainer(size: textContainerSize)
        // The text is laid out up to the very edges of the text view.
        self.textContainer.lineFragmentPadding = 0.0
        self.layoutManager.addTextContainer(self.textContainer)
    }

    deinit {
        self.textView?.delegate = nil
        self.layoutManager.delegate = nil
    }

    func size(constrainedWidth: CGFloat) -> CGSize {
        // The view's own stack when it already has this width, otherwise a temporary one.
        var components = self
        let insets = self.textView?.textContainerInset ?? .zero
        let viewWidth = self.textView?.threadSafeBounds.width ?? 0.0
        if let containerWidth = TlkEditableTextRules.measuringContainerWidth(viewWidth: viewWidth, constrainedWidth: constrainedWidth, insetLeft: insets.left, insetRight: insets.right) {
            components = EditableTextKitComponents(attributedSeedString: self.textStorage, textContainerSize: CGSize(width: containerWidth, height: CGFloat.greatestFiniteMagnitude))
        }
        components.layoutManager.ensureLayout(for: components.textContainer)
        return components.layoutManager.usedRect(for: components.textContainer).size
    }

    func size(constrainedWidth: CGFloat, maxNumberOfLines: Int) -> CGSize {
        if maxNumberOfLines == 0 {
            return self.size(constrainedWidth: constrainedWidth)
        }
        // Always a temporary stack (threading).
        let components = EditableTextKitComponents(attributedSeedString: self.textStorage, textContainerSize: CGSize(width: constrainedWidth, height: CGFloat.greatestFiniteMagnitude))
        components.layoutManager.ensureLayout(for: components.textContainer)
        let width = components.layoutManager.usedRect(for: components.textContainer).size.width

        let glyphRange = components.layoutManager.glyphRange(for: components.textContainer)
        var lineRects: [CGRect] = []
        var location = 0
        while location < NSMaxRange(glyphRange) {
            var lineRange = NSRange(location: 0, length: 0)
            let rect = components.layoutManager.lineFragmentRect(forGlyphAt: location, effectiveRange: &lineRange)
            lineRects.append(rect)
            let next = NSMaxRange(lineRange)
            if next <= location {
                break
            }
            location = next
        }
        let height = TlkEditableTextRules.heightForMaxLines(lineFragmentRects: lineRects, maxNumberOfLines: maxNumberOfLines)
        return CGSize(width: width, height: height)
    }
}

/// ASTextKitComponentsTextView: bounds readable off the main thread, and no content offset changes while it goes away.
private class EditableTextKitTextView: UITextView {
    private let boundsLock = NSLock()
    private var _threadSafeBounds: CGRect = .zero
    fileprivate var isDeallocating = false

    var threadSafeBounds: CGRect {
        self.boundsLock.lock()
        defer { self.boundsLock.unlock() }
        return self._threadSafeBounds
    }

    private func storeBounds(_ bounds: CGRect) {
        self.boundsLock.lock()
        self._threadSafeBounds = bounds
        self.boundsLock.unlock()
    }

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        self.storeBounds(self.bounds)
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    deinit {
        self.isDeallocating = true
    }

    override var frame: CGRect {
        get {
            return super.frame
        }
        set {
            super.frame = newValue
            self.storeBounds(self.bounds)
        }
    }

    override var bounds: CGRect {
        get {
            return super.bounds
        }
        set {
            super.bounds = newValue
            self.storeBounds(newValue)
        }
    }

    override var contentOffset: CGPoint {
        get {
            return super.contentOffset
        }
        set {
            if self.isDeallocating {
                return
            }
            super.contentOffset = newValue
        }
    }
}

/// ASPanningOverriddenUITextView: keeps computing its content size with scrolling "off" (the pan is blocked instead),
/// and routes copy, paste, return, backspace-on-empty and the edit menu's actions to the node's delegate.
private final class EditableNodeTextView: EditableTextKitTextView {
    private var shouldBlockPanGesture = false

    var shouldCopy: (() -> Bool)?
    var shouldPaste: (() -> Bool)?
    var targetForActionImpl: ((Selector) -> TKEditableTextNodeTargetForAction?)?
    var shouldReturn: (() -> Bool)?
    var backspaceWhileEmpty: (() -> Void)?

    var initialPrimaryLanguage: String?
    var initializedPrimaryInputLanguage = false

    override var isScrollEnabled: Bool {
        get {
            return super.isScrollEnabled
        }
        set {
            self.shouldBlockPanGesture = !newValue
            self.scrollsToTop = newValue
            super.isScrollEnabled = true
        }
    }

    override var contentSize: CGSize {
        get {
            return super.contentSize
        }
        set {
            if self.shouldBlockPanGesture {
                return
            }
            super.contentSize = newValue
        }
    }

    override var contentOffset: CGPoint {
        get {
            return super.contentOffset
        }
        set {
            if self.shouldBlockPanGesture {
                return
            }
            super.contentOffset = newValue
        }
    }

    override func setContentOffset(_ contentOffset: CGPoint, animated: Bool) {
        if self.shouldBlockPanGesture {
            return
        }
        super.setContentOffset(contentOffset, animated: animated)
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        let delegateAnswer = self.targetForActionImpl?(action)
        let decision = TlkEditableTextRules.actionDecision(
            action: NSStringFromSelector(action),
            delegateHasAnswer: delegateAnswer != nil,
            delegateTargetIsSet: delegateAnswer?.target != nil,
            firstMenuItemAction: firstEditMenuItemAction()
        )
        switch decision {
        case .allow:
            return true
        case .deny:
            return false
        case .system:
            return super.canPerformAction(action, withSender: sender)
        }
    }

    override func target(forAction action: Selector, withSender sender: Any?) -> Any? {
        if let result = self.targetForActionImpl?(action) {
            return result.target
        }
        return super.target(forAction: action, withSender: sender)
    }

    override func copy(_ sender: Any?) {
        if self.shouldCopy?() ?? true {
            super.copy(sender)
        }
    }

    override func paste(_ sender: Any?) {
        if self.shouldPaste?() ?? true {
            super.paste(sender)
        }
    }

    override var keyCommands: [UIKeyCommand]? {
        return [UIKeyCommand(input: "\r", modifierFlags: [], action: #selector(self.handlePlainReturn(_:)))]
    }

    @objc(k9c8cca4f:) private func handlePlainReturn(_ sender: Any?) {
        _ = self.shouldReturn?()
    }

    override func deleteBackward() {
        let notify = (self.text ?? "").isEmpty
        super.deleteBackward()
        if notify {
            self.backspaceWhileEmpty?()
        }
    }

    override var textInputMode: UITextInputMode? {
        let alreadyInitialized = self.initializedPrimaryInputLanguage
        self.initializedPrimaryInputLanguage = true
        if !alreadyInitialized {
            let modes = UITextInputMode.activeInputModes
            if let index = TlkEditableTextRules.initialInputModeIndex(activePrimaryLanguages: modes.map { $0.primaryLanguage }, initialPrimaryLanguage: self.initialPrimaryLanguage, alreadyInitialized: false) {
                return modes[index]
            }
        }
        return super.textInputMode
    }

    override func scrollRectToVisible(_ rect: CGRect, animated: Bool) {
        super.scrollRectToVisible(rect, animated: false)
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        // Our pans never begin while scrolling is "off".
        if self.shouldBlockPanGesture && gestureRecognizer === self.panGestureRecognizer {
            return false
        }
        return super.gestureRecognizerShouldBegin(gestureRecognizer)
    }
}

/// The first item's action of the shared edit menu (the formatting menu starts with `toggleBoldface:`).
private func firstEditMenuItemAction() -> String? {
    guard let action = UIMenuController.shared.menuItems?.first?.action else {
        return nil
    }
    return NSStringFromSelector(action)
}

/// `+[UITextInputMode currentInputMode]` (deprecated since iOS 7, still what the stock asked), called through its
/// implementation: Display builds with warnings as errors.
private func currentInputModePrimaryLanguage() -> String? {
    let modeClass: AnyClass = UITextInputMode.self
    let selector = NSSelectorFromString(tlkLit("bguqyglxuyewo6tu3zz77oor6q"))
    guard let method = class_getClassMethod(modeClass, selector) else {
        return nil
    }
    typealias CurrentInputMode = @convention(c) (AnyClass, Selector) -> UITextInputMode?
    let function = unsafeBitCast(method_getImplementation(method), to: CurrentInputMode.self)
    return function(modeClass, selector)?.primaryLanguage
}

/// The word kerner's cache of a font's plain space width.
private final class SpaceWidthCache: @unchecked Sendable {
    static let shared = SpaceWidthCache()

    private let lock = NSLock()
    private var widths: [UIFont: CGFloat] = [:]

    func width(font: UIFont?) -> CGFloat {
        guard let font else {
            return (" " as NSString).size(withAttributes: nil).width
        }
        self.lock.lock()
        if let width = self.widths[font] {
            self.lock.unlock()
            return width
        }
        self.lock.unlock()
        let width = (" " as NSString).size(withAttributes: [.font: font]).width
        self.lock.lock()
        self.widths[font] = width
        self.lock.unlock()
        return width
    }
}

private let wordKerningAttribute = NSAttributedString.Key(tlkLit("j332saer5j6q7i3wx2pyffsl7cjbqxvmhtld3u7vzqzevui"))
private let spaceCharacter: unichar = 0x20

// MARK: - Node

/// Implements a node that supports text editing (view-backed only).
open class TKEditableTextNode: TKDisplayNode, UITextViewDelegate, NSLayoutManagerDelegate, UIGestureRecognizerDelegate {
    public weak var delegate: ASEditableTextNodeDelegate?

    private let textKitComponents: EditableTextKitComponents
    private let placeholderTextKitComponents: EditableTextKitComponents
    private let textKitLock = NSRecursiveLock()

    private struct PendingTraits {
        var autocapitalizationType: UITextAutocapitalizationType = .sentences
        var autocorrectionType: UITextAutocorrectionType = .default
        var spellCheckingType: UITextSpellCheckingType = .default
        var keyboardAppearance: UIKeyboardAppearance = .default
        var keyboardType: UIKeyboardType = .default
        var returnKeyType: UIReturnKeyType = .default
        var enablesReturnKeyAutomatically: Bool = false
        var isSecureTextEntry: Bool = false
    }
    private var pendingTraits = PendingTraits()
    private var hasPendingTraits = true

    private var displayingPlaceholder = true
    private var isPreservingSelection = false
    private var isPreservingText = false
    private var selectionChangedForEditedText = false
    private var previousSelectedRange = NSRange(location: 0, length: 0)
    private var delegateDidUpdateEnqueued = false

    private var _scrollEnabled = true
    private var _typingAttributes: [String: Any]?
    private var _textContainerInset: UIEdgeInsets = .zero
    private var _initialPrimaryLanguage: String?

    public var baseFont: UIFont?

    override public init() {
        self.textKitComponents = EditableTextKitComponents(attributedSeedString: nil, textContainerSize: .zero)
        self.placeholderTextKitComponents = EditableTextKitComponents(attributedSeedString: nil, textContainerSize: .zero)
        super.init()
        self.textKitComponents.layoutManager.delegate = self
        self.placeholderTextKitComponents.layoutManager.delegate = self
    }

    // MARK: TKDisplayNode

    override open func didLoad() {
        super.didLoad()

        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }

        let placeholderTextView = EditableTextKitTextView(frame: .zero, textContainer: self.placeholderTextKitComponents.textContainer)
        placeholderTextView.isUserInteractionEnabled = false
        placeholderTextView.accessibilityElementsHidden = true
        placeholderTextView.scrollsToTop = false
        self.placeholderTextKitComponents.textView = placeholderTextView
        self.configureTextView(placeholderTextView)

        let textView = EditableNodeTextView(frame: .zero, textContainer: self.textKitComponents.textContainer)
        textView.initialPrimaryLanguage = self._initialPrimaryLanguage
        textView.shouldCopy = { [weak self] in
            guard let self else {
                return true
            }
            return self.delegate?.editableTextNodeShouldCopy?(self) ?? true
        }
        textView.shouldPaste = { [weak self] in
            guard let self else {
                return true
            }
            return self.delegate?.editableTextNodeShouldPaste?(self) ?? true
        }
        textView.targetForActionImpl = { [weak self] action in
            guard let self, let delegate = self.delegate else {
                return nil
            }
            if let result = delegate.editableTextNodeTarget?(forAction: action) {
                return result
            }
            return nil
        }
        textView.shouldReturn = { [weak self] in
            guard let self else {
                return true
            }
            return self.delegate?.editableTextNodeShouldReturn?(self) ?? true
        }
        textView.backspaceWhileEmpty = { [weak self] in
            guard let self else {
                return
            }
            self.delegate?.editableTextNodeBackspaceWhileEmpty?(self)
        }
        self.textKitComponents.textView = textView
        textView.isScrollEnabled = self._scrollEnabled
        textView.delegate = self
        textView.isEditable = true
        textView.typingAttributes = typingAttributesForTextView(self._typingAttributes)
        textView.accessibilityHint = self.placeholderTextKitComponents.textStorage.string
        self.configureTextView(textView)

        self.updateDisplayingPlaceholder()

        // Once the view is loaded, the traits are set on it directly.
        self.hasPendingTraits = false

        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:)))
        tapRecognizer.cancelsTouchesInView = false
        tapRecognizer.delaysTouchesBegan = false
        tapRecognizer.delaysTouchesEnded = false
        tapRecognizer.delegate = self
        self.view.addGestureRecognizer(tapRecognizer)
    }

    private func configureTextView(_ textView: UITextView) {
        let isEditableView = textView === self.textKitComponents.textView
        if !self.displayingPlaceholder || !isEditableView {
            textView.backgroundColor = self.backgroundColor
            textView.isOpaque = self.isOpaque
        } else {
            // Over the placeholder the editable view stays clear, or it would hide the placeholder.
            textView.backgroundColor = nil
            textView.isOpaque = false
        }
        textView.textContainerInset = self._textContainerInset
        textView.scrollsToTop = false

        if self.hasPendingTraits {
            let traits = self.pendingTraits
            textView.autocapitalizationType = traits.autocapitalizationType
            textView.autocorrectionType = traits.autocorrectionType
            textView.spellCheckingType = traits.spellCheckingType
            textView.keyboardType = traits.keyboardType
            textView.keyboardAppearance = traits.keyboardAppearance
            textView.returnKeyType = traits.returnKeyType
            textView.enablesReturnKeyAutomatically = traits.enablesReturnKeyAutomatically
            textView.isSecureTextEntry = traits.isSecureTextEntry
        }

        self.view.addSubview(textView)
    }

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }

    @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
        // Tapping the inline autocorrection prompt drops the correction.
        if recognizer.state == .ended {
            let promptClass: AnyClass? = NSClassFromString("UI" + tlkLit("h5gemly4l4rxmjcfjibivyphmtz7p7ueqdrhi"))
            if let result = self.hitTest(recognizer.location(in: self.view), with: nil), let promptClass, type(of: result) == promptClass {
                self.dropAutocorrection()
            }
        }
    }

    override open func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        let components = self.displayingPlaceholder ? self.placeholderTextKitComponents : self.textKitComponents
        let textSize: CGSize
        if self.maximumLinesToDisplay > 0 {
            textSize = components.size(constrainedWidth: constrainedSize.width, maxNumberOfLines: Int(self.maximumLinesToDisplay))
        } else {
            textSize = components.size(constrainedWidth: constrainedSize.width)
        }
        return TlkEditableTextRules.nodeSize(constrainedSize: constrainedSize, textHeight: textSize.height, insetTop: self._textContainerInset.top, insetBottom: self._textContainerInset.bottom)
    }

    override open func layout() {
        super.layout()
        self.layoutTextView()
    }

    override open var backgroundColor: UIColor? {
        get {
            return super.backgroundColor
        }
        set {
            super.backgroundColor = newValue
            self.textKitLock.lock()
            if !self.displayingPlaceholder {
                self.textKitComponents.textView?.backgroundColor = newValue
            }
            self.placeholderTextKitComponents.textView?.backgroundColor = newValue
            self.textKitLock.unlock()
        }
    }

    override open var isOpaque: Bool {
        get {
            return super.isOpaque
        }
        set {
            super.isOpaque = newValue
            self.textKitLock.lock()
            if !self.displayingPlaceholder {
                self.textKitComponents.textView?.isOpaque = newValue
            }
            self.placeholderTextKitComponents.textView?.isOpaque = newValue
            self.textKitLock.unlock()
        }
    }

    override open var supportsLayerBacking: Bool {
        return false
    }

    // MARK: Configuration

    /// Scrolling of the text view (default true); off, the view still measures its content.
    public var scrollEnabled: Bool {
        get {
            return self._scrollEnabled
        }
        set {
            self.textKitLock.lock()
            self._scrollEnabled = newValue
            self.textKitComponents.textView?.isScrollEnabled = newValue
            self.textKitLock.unlock()
        }
    }

    /// The underlying text view; main thread, loads the view.
    public var textView: UITextView {
        _ = self.view
        guard let textView = self.textKitComponents.textView else {
            preconditionFailure("ASEditableTextNode: the text view is created in didLoad", file: #fileID)
        }
        return textView
    }

    public var maximumLinesToDisplay: UInt = 0 {
        didSet {
            self.setNeedsLayout()
        }
    }

    /// The attributes of newly typed text (string keys, as the stock's NSDictionary).
    public var typingAttributes: [String: Any]? {
        get {
            return self._typingAttributes
        }
        set {
            if let current = self._typingAttributes, let newValue, NSDictionary(dictionary: current).isEqual(to: newValue) {
                return
            }
            if self._typingAttributes == nil && newValue == nil {
                return
            }
            self._typingAttributes = newValue
            self.textKitLock.lock()
            self.textKitComponents.textView?.typingAttributes = typingAttributesForTextView(newValue)
            self.textKitLock.unlock()
        }
    }

    public var selectedRange: NSRange {
        get {
            self.textKitLock.lock()
            defer { self.textKitLock.unlock() }
            return self.textKitComponents.textView?.selectedRange ?? NSRange(location: 0, length: 0)
        }
        set {
            self.textKitLock.lock()
            self.textKitComponents.textView?.selectedRange = newValue
            self.textKitLock.unlock()
        }
    }

    public var selectionRect: CGRect {
        guard let textView = self.textKitComponents.textView else {
            return .zero
        }
        if let range = textView.selectedTextRange {
            return textView.firstRect(for: range)
        } else {
            return textView.bounds
        }
    }

    // MARK: Placeholder

    public func isDisplayingPlaceholder() -> Bool {
        return self.displayingPlaceholder
    }

    public var attributedPlaceholderText: NSAttributedString? {
        get {
            self.textKitLock.lock()
            defer { self.textKitLock.unlock() }
            return NSAttributedString(attributedString: self.placeholderTextKitComponents.textStorage)
        }
        set {
            self.textKitLock.lock()
            defer { self.textKitLock.unlock() }
            if let newValue, self.placeholderTextKitComponents.textStorage.isEqual(to: newValue) {
                return
            }
            self.placeholderTextKitComponents.textStorage.setAttributedString(newValue ?? NSAttributedString(string: ""))
            self.textKitComponents.textView?.accessibilityHint = newValue?.string
        }
    }

    // MARK: Text

    /// The user's text; nil while the placeholder shows.
    public var attributedText: NSAttributedString? {
        get {
            if self.displayingPlaceholder {
                return nil
            }
            self.textKitLock.lock()
            defer { self.textKitLock.unlock() }
            return NSAttributedString(attributedString: self.textKitComponents.textStorage)
        }
        set {
            self.textKitLock.lock()
            defer { self.textKitLock.unlock() }

            // While the text view exists it is updated directly (its storage may be mid-update).
            let current: NSAttributedString = self.textKitComponents.textView?.attributedText ?? self.textKitComponents.textStorage
            if let newValue, current.isEqual(to: newValue) {
                return
            }

            let selectedRange = self.textKitComponents.textView?.selectedRange ?? NSRange(location: 0, length: 0)
            let preserveSelectedRange = TlkEditableTextRules.preservesSelection(selectedRange: selectedRange, textLength: self.textKitComponents.textStorage.length)

            // An empty string still carries the typing attributes, so the insertion point follows them.
            let toDisplay = newValue ?? NSAttributedString(string: "", attributes: typingAttributesForTextView(self._typingAttributes))

            if let textView = self.textKitComponents.textView {
                textView.attributedText = toDisplay
            } else {
                self.textKitComponents.textStorage.setAttributedString(toDisplay)
            }

            self.setNeedsLayout()
            self.updateDisplayingPlaceholder()

            if preserveSelectedRange {
                self.isPreservingSelection = true
                self.textKitComponents.textView?.selectedRange = selectedRange
                self.isPreservingSelection = false
            }
        }
    }

    public var initialPrimaryLanguage: String? {
        get {
            return self._initialPrimaryLanguage
        }
        set {
            self._initialPrimaryLanguage = newValue
            (self.textKitComponents.textView as? EditableNodeTextView)?.initialPrimaryLanguage = newValue
        }
    }

    public func resetInitialPrimaryLanguage() {
        (self.textKitComponents.textView as? EditableNodeTextView)?.initializedPrimaryInputLanguage = false
    }

    public func dropAutocorrection() {
        guard let textView = self.textKitComponents.textView else {
            return
        }
        self.isPreservingSelection = true
        self.isPreservingText = true

        let rangeCopy = textView.selectedRange
        textView.unmarkText()
        textView.selectedRange = TlkEditableTextRules.autocorrectionDropRange(rangeCopy)
        textView.selectedRange = rangeCopy

        self.isPreservingSelection = false
        self.isPreservingText = false
    }

    public func isCurrentlyEmoji() -> Bool {
        return TlkEditableTextRules.isEmojiInputLanguage(currentInputModePrimaryLanguage())
    }

    // MARK: Core

    private func updateDisplayingPlaceholder() {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }

        self.displayingPlaceholder = self.textKitComponents.textStorage.length == 0
        self.placeholderTextKitComponents.textView?.isHidden = !self.displayingPlaceholder

        // With the placeholder hidden the editable view takes the node's background (no blending).
        if !self.displayingPlaceholder {
            self.textKitComponents.textView?.isOpaque = self.isOpaque
            self.textKitComponents.textView?.backgroundColor = self.backgroundColor
        } else {
            self.textKitComponents.textView?.isOpaque = false
            self.textKitComponents.textView?.backgroundColor = nil
        }
    }

    private func layoutTextView() {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }

        let bounds = self.bounds
        self.textKitComponents.textView?.frame = bounds
        self.placeholderTextKitComponents.textView?.frame = bounds

        // UITextView does not invalidate its layout when its frame changes on its own.
        let length = self.textKitComponents.textStorage.length
        self.textKitComponents.layoutManager.invalidateLayout(forCharacterRange: NSRange(location: 0, length: length), actualCharacterRange: nil)

        // Typing past the bounds scrolls a line down; the text stays at the top.
        self.textKitComponents.textView?.setContentOffset(.zero, animated: false)
        self.textKitComponents.layoutManager.ensureGlyphs(forCharacterRange: NSRange(location: 0, length: length))

        guard let textView = self.textKitComponents.textView else {
            return
        }
        let caretIndex = TlkEditableTextRules.caretCharacterIndex(selectedRange: textView.selectedRange)
        if let caretPosition = textView.position(from: textView.beginningOfDocument, offset: caretIndex) {
            let caretRect = textView.caretRect(for: caretPosition)
            let scrollRect = TlkEditableTextRules.caretScrollRect(caretRect: caretRect, contentInsetTop: textView.contentInset.top, contentInsetBottom: textView.contentInset.bottom)
            textView.scrollRectToVisible(scrollRect, animated: false)
        }
    }

    // MARK: Desigo

    public var textInputMode: UITextInputMode? {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }
        return self.textKitComponents.textView?.textInputMode
    }

    public var textContainerInset: UIEdgeInsets {
        get {
            return self._textContainerInset
        }
        set {
            self.textKitLock.lock()
            self._textContainerInset = newValue
            self.textKitComponents.textView?.textContainerInset = newValue
            self.placeholderTextKitComponents.textView?.textContainerInset = newValue
            self.textKitLock.unlock()
        }
    }

    override open func isFirstResponder() -> Bool {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }
        return self.textKitComponents.textView?.isFirstResponder ?? false
    }

    override open func canBecomeFirstResponder() -> Bool {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }
        return self.textKitComponents.textView?.canBecomeFirstResponder ?? false
    }

    @discardableResult
    override open func becomeFirstResponder() -> Bool {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }
        return self.textKitComponents.textView?.becomeFirstResponder() ?? false
    }

    override open func canResignFirstResponder() -> Bool {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }
        return self.textKitComponents.textView?.canResignFirstResponder ?? true
    }

    @discardableResult
    override open func resignFirstResponder() -> Bool {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }
        return self.textKitComponents.textView?.resignFirstResponder() ?? false
    }

    // MARK: UITextInputTraits (kept until the view loads, then set on the text view)

    public var autocapitalizationType: UITextAutocapitalizationType {
        get { return self.isNodeLoaded ? self.textView.autocapitalizationType : self.pendingTraits.autocapitalizationType }
        set {
            if self.isNodeLoaded { self.textView.autocapitalizationType = newValue } else { self.pendingTraits.autocapitalizationType = newValue }
        }
    }

    public var autocorrectionType: UITextAutocorrectionType {
        get { return self.isNodeLoaded ? self.textView.autocorrectionType : self.pendingTraits.autocorrectionType }
        set {
            if self.isNodeLoaded { self.textView.autocorrectionType = newValue } else { self.pendingTraits.autocorrectionType = newValue }
        }
    }

    public var spellCheckingType: UITextSpellCheckingType {
        get { return self.isNodeLoaded ? self.textView.spellCheckingType : self.pendingTraits.spellCheckingType }
        set {
            if self.isNodeLoaded { self.textView.spellCheckingType = newValue } else { self.pendingTraits.spellCheckingType = newValue }
        }
    }

    public var enablesReturnKeyAutomatically: Bool {
        get { return self.isNodeLoaded ? self.textView.enablesReturnKeyAutomatically : self.pendingTraits.enablesReturnKeyAutomatically }
        set {
            if self.isNodeLoaded { self.textView.enablesReturnKeyAutomatically = newValue } else { self.pendingTraits.enablesReturnKeyAutomatically = newValue }
        }
    }

    open var keyboardAppearance: UIKeyboardAppearance {
        get { return self.isNodeLoaded ? self.textView.keyboardAppearance : self.pendingTraits.keyboardAppearance }
        set {
            if self.isNodeLoaded { self.textView.keyboardAppearance = newValue } else { self.pendingTraits.keyboardAppearance = newValue }
        }
    }

    public var keyboardType: UIKeyboardType {
        get { return self.isNodeLoaded ? self.textView.keyboardType : self.pendingTraits.keyboardType }
        set {
            if self.isNodeLoaded { self.textView.keyboardType = newValue } else { self.pendingTraits.keyboardType = newValue }
        }
    }

    public var returnKeyType: UIReturnKeyType {
        get { return self.isNodeLoaded ? self.textView.returnKeyType : self.pendingTraits.returnKeyType }
        set {
            if self.isNodeLoaded { self.textView.returnKeyType = newValue } else { self.pendingTraits.returnKeyType = newValue }
        }
    }

    public var isSecureTextEntry: Bool {
        get { return self.isNodeLoaded ? self.textView.isSecureTextEntry : self.pendingTraits.isSecureTextEntry }
        set {
            if self.isNodeLoaded { self.textView.isSecureTextEntry = newValue } else { self.pendingTraits.isSecureTextEntry = newValue }
        }
    }

    // MARK: UITextViewDelegate

    public func textViewShouldBeginEditing(_ textView: UITextView) -> Bool {
        return self.delegate?.editableTextNodeShouldBeginEditing?(self) ?? true
    }

    public func textViewDidBeginEditing(_ textView: UITextView) {
        self.delegate?.editableTextNodeDidBeginEditing?(self)
    }

    public func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if self.isPreservingText {
            return false
        }
        return self.delegate?.editableTextNode?(self, shouldChangeTextIn: range, replacementText: text) ?? true
    }

    public func textViewDidChange(_ textView: UITextView) {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }

        // Tells a selection change that follows from this edit apart from a pure selection change.
        self.selectionChangedForEditedText = true
        self.updateDisplayingPlaceholder()
        // The calculated size depends on the text.
        self.invalidateCalculatedLayout()
        self.delegateDidUpdateText()
    }

    public func textViewDidChangeSelection(_ textView: UITextView) {
        // Typing attributes are reset on a selection change; put them back.
        self.textKitComponents.textView?.typingAttributes = typingAttributesForTextView(self._typingAttributes)

        if self.isPreservingSelection {
            return
        }
        self.selectionChangedForEditedText = false

        let fromSelectedRange = self.previousSelectedRange
        let toSelectedRange = self.selectedRange
        self.previousSelectedRange = toSelectedRange

        // On the next main loop turn: UITextView is mid-processing now, and textViewDidChange may still come.
        DispatchQueue.main.async { [weak self] in
            guard let self else {
                return
            }
            self.delegate?.editableTextNodeDidChangeSelection?(self, fromSelectedRange: fromSelectedRange, toSelectedRange: toSelectedRange, dueToEditing: self.selectionChangedForEditedText)
        }
    }

    public func textViewDidEndEditing(_ textView: UITextView) {
        self.delegate?.editableTextNodeDidFinishEditing?(self)
    }

    @available(iOS 16.0, *)
    public func textView(_ textView: UITextView, editMenuForTextIn range: NSRange, suggestedActions: [UIMenuElement]) -> UIMenu? {
        if let menu = self.delegate?.editableTextNodeMenu?(self, forTextRange: range, suggestedActions: suggestedActions) {
            return menu
        }
        return UIMenu(children: suggestedActions)
    }

    private func delegateDidUpdateText() {
        // One pending call at most: the delegate reads the current state, and a second call would discard
        // autocorrections and spelling suggestions (double space → «.»).
        if self.delegateDidUpdateEnqueued {
            return
        }
        self.delegateDidUpdateEnqueued = true
        DispatchQueue.main.async { [weak self] in
            guard let self else {
                return
            }
            self.delegateDidUpdateEnqueued = false
            self.delegate?.editableTextNodeDidUpdateText?(self)
        }
    }

    // MARK: NSLayoutManagerDelegate (word kerning and line height)

    public func layoutManager(_ layoutManager: NSLayoutManager, shouldGenerateGlyphs glyphs: UnsafePointer<CGGlyph>, properties props: UnsafePointer<NSLayoutManager.GlyphProperty>, characterIndexes charIndexes: UnsafePointer<Int>, font aFont: UIFont, forGlyphRange glyphRange: NSRange) -> Int {
        guard let textStorage = layoutManager.textStorage else {
            return 0
        }
        let string = textStorage.string as NSString
        let glyphCount = glyphRange.length
        var newProperties: [NSLayoutManager.GlyphProperty]?
        var usesWordKerning = false

        // Spaces become whitespace control characters so their width can be set (boundingBoxForControlGlyphAt).
        for arrayIndex in 0 ..< glyphCount {
            let characterIndex = charIndexes[arrayIndex]
            if string.character(at: characterIndex) != spaceCharacter {
                continue
            }
            if props[arrayIndex] == .controlCharacter {
                usesWordKerning = true
                continue
            }
            if newProperties == nil {
                newProperties = Array(UnsafeBufferPointer(start: props, count: glyphCount))
            }
            newProperties?[arrayIndex] = .controlCharacter
        }

        guard let newProperties else {
            if usesWordKerning {
                // The glyph count must be returned or the layout manager ignores the kerning.
                layoutManager.setGlyphs(glyphs, properties: props, characterIndexes: charIndexes, font: aFont, forGlyphRange: glyphRange)
                return glyphCount
            }
            return 0
        }
        newProperties.withUnsafeBufferPointer { buffer in
            if let base = buffer.baseAddress {
                layoutManager.setGlyphs(glyphs, properties: base, characterIndexes: charIndexes, font: aFont, forGlyphRange: glyphRange)
            }
        }
        return glyphCount
    }

    public func layoutManager(_ layoutManager: NSLayoutManager, shouldUse action: NSLayoutManager.ControlCharacterAction, forControlCharacterAt charIndex: Int) -> NSLayoutManager.ControlCharacterAction {
        if let string = layoutManager.textStorage?.string as NSString?, string.character(at: charIndex) == spaceCharacter {
            return .whitespace
        }
        return action
    }

    public func layoutManager(_ layoutManager: NSLayoutManager, boundingBoxForControlGlyphAt glyphIndex: Int, for textContainer: NSTextContainer, proposedLineFragment proposedRect: CGRect, glyphPosition: CGPoint, characterIndex charIndex: Int) -> CGRect {
        let textStorage = layoutManager.textStorage
        let font = textStorage?.attribute(.font, at: charIndex, effectiveRange: nil) as? UIFont
        let kerning = (textStorage?.attribute(wordKerningAttribute, at: charIndex, effectiveRange: nil) as? NSNumber).flatMap { CGFloat($0.floatValue) } ?? 0.0
        let width = TlkEditableTextRules.kernedSpaceWidth(ordinarySpaceWidth: SpaceWidthCache.shared.width(font: font), kerning: kerning, glyphX: glyphPosition.x, containerWidth: textContainer.size.width)
        return CGRect(x: glyphPosition.x, y: glyphPosition.y, width: width, height: proposedRect.height)
    }

    public func layoutManager(_ layoutManager: NSLayoutManager, shouldSetLineFragmentRect lineFragmentRect: UnsafeMutablePointer<CGRect>, lineFragmentUsedRect: UnsafeMutablePointer<CGRect>, baselineOffset: UnsafeMutablePointer<CGFloat>, in textContainer: NSTextContainer, forGlyphRange glyphRange: NSRange) -> Bool {
        var font = self.baseFont
        if let typingFont = self._typingAttributes?[NSAttributedString.Key.font.rawValue] as? UIFont {
            font = typingFont
        }
        let result = TlkEditableTextRules.lineFragment(
            TlkEditableTextRules.LineFragment(rect: lineFragmentRect.pointee, usedRect: lineFragmentUsedRect.pointee, baselineOffset: baselineOffset.pointee),
            fontMetrics: font.flatMap { (ascender: $0.ascender, descender: $0.descender) }
        )
        lineFragmentRect.pointee = result.rect
        lineFragmentUsedRect.pointee = result.usedRect
        baselineOffset.pointee = result.baselineOffset
        return true
    }

    // MARK: Geometry

    /// The bounding box of the characters in `textRange`, in the node's coordinates.
    public func frame(forTextRange textRange: NSRange) -> CGRect {
        self.textKitLock.lock()
        defer { self.textKitLock.unlock() }

        if NSMaxRange(textRange) > self.textKitComponents.textStorage.length {
            return .zero
        }
        let layoutManager = self.textKitComponents.layoutManager
        layoutManager.ensureLayout(for: self.textKitComponents.textContainer)
        let glyphRange = layoutManager.glyphRange(forCharacterRange: textRange, actualCharacterRange: nil)
        let textRect = layoutManager.boundingRect(forGlyphRange: glyphRange, in: self.textKitComponents.textContainer)
        guard let textView = self.textKitComponents.textView else {
            return textRect
        }
        return textView.convert(textRect, to: self.view)
    }

    // MARK: Accessibility (the text view is the one element)

    override open func accessibilityElementCount() -> Int {
        return self.isNodeLoaded ? 1 : 0
    }

    override open var accessibilityElements: [Any]? {
        get {
            if !self.isNodeLoaded {
                return []
            }
            return [self.textView]
        }
        set {
            super.accessibilityElements = newValue
        }
    }

    override open func accessibilityElement(at index: Int) -> Any? {
        if !self.isNodeLoaded {
            return nil
        }
        return self.textView
    }

    override open func index(ofAccessibilityElement element: Any) -> Int {
        return 0
    }
}

/// The stock kept typing attributes with string keys; UITextView takes NSAttributedString.Key.
private func typingAttributesForTextView(_ attributes: [String: Any]?) -> [NSAttributedString.Key: Any] {
    guard let attributes else {
        return [:]
    }
    var result: [NSAttributedString.Key: Any] = [:]
    for (key, value) in attributes {
        result[NSAttributedString.Key(key)] = value
    }
    return result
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
