import UIKit

/// The caption input shown under chat media (the attachment caption panel and the story reply panel):
/// the media picker, the chat media editor and the chat camera drive it through this protocol.
/// Replaces LegacyComponents' `TGCaptionPanelView` (plan O3.6, group 13).
public protocol TlkCaptionPanelView: AnyObject {
    var view: UIView { get }
    var additionalInputHeight: CGFloat { get }

    var sendPressed: ((NSAttributedString?) -> Void)? { get set }
    var focusUpdated: ((Bool) -> Void)? { get set }
    var heightUpdated: ((Bool) -> Void)? { get set }
    var timerUpdated: ((NSNumber?) -> Void)? { get set }
    var captionIsAboveUpdated: ((Bool) -> Void)? { get set }

    func setTimeout(_ timeout: Int32, isVideo: Bool, isCaptionAbove: Bool)
    func caption() -> NSAttributedString
    func setCaption(_ caption: NSAttributedString?)
    func activateInput()
    func dismissInput() -> Bool
    func onAnimateOut()

    func updateContainerLayoutSize(_ size: CGSize, safeAreaInset: UIEdgeInsets, bottomInset: CGFloat, keyboardHeight: CGFloat, animated: Bool) -> CGFloat
    func updateLayoutSize(_ size: CGSize, keyboardHeight: CGFloat, sideInset: CGFloat, animated: Bool) -> CGFloat
    func baseHeight() -> CGFloat
}
