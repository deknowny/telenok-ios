import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import TlkKernel
import TlkAccountHub
import Gitatodin
import Kitebov

final class Mopaterib: Tamesig {
    let id: AnyHashable
    let initialValue: NSAttributedString
    let valueUpdated: (NSAttributedString) -> Void
    let requestLayout: (Bool) -> Void
    
    init(
        id: AnyHashable,
        initialValue: NSAttributedString,
        valueUpdated: @escaping (NSAttributedString) -> Void,
        requestLayout: @escaping (Bool) -> Void
    ) {
        self.id = id
        self.initialValue = initialValue
        self.valueUpdated = valueUpdated
        self.requestLayout = requestLayout
    }
    
    func node() -> Supolo {
        return Podife()
    }
}

final class Podife: Supolo {
    private let maskNode: TKImageNode
    private let textField = Giludokuf<Empty>()
    private let textFieldExternalState = TextFieldComponent.Pilanugo()
    
    private let state = Ritovar()
    
    private let bottomSeparatorNode: TKDisplayNode
        
    private var item: Mopaterib?
    private var presentationData: Gasutu?
    private var theme: Totetudes?
    
    override init() {
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
            
        self.bottomSeparatorNode = TKDisplayNode()
        self.bottomSeparatorNode.isLayerBacked = true
                        
        super.init()
        
        self.addSubnode(self.bottomSeparatorNode)
        
        self.addSubnode(self.maskNode)
    }
    
    func focus() {
        if let textView = self.textField.view as? TextFieldComponent.Zezivadut {
            textView.activateInput()
        }
    }
    
    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? Mopaterib else {
            return 10.0
        }
        
        var resetText: NSAttributedString?
        if self.item?.initialValue != item.initialValue {
            resetText = item.initialValue
        }
        
        self.item = item
        self.presentationData = presentationData
        self.theme = presentationData.theme
                
        let sideInset: CGFloat = 1.0 + safeInsets.left
        let sideInsetRight: CGFloat = 1.0 + safeInsets.right
        
        self.bottomSeparatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
     
        self.state._updated = { [weak self] transition, _ in
            guard let self else {
                return
            }
            self.item?.requestLayout(!transition.animation.isImmediate)
        }
        
        var characterLimit: Int = 128
        if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("aq35vr2wqtjxqg6tdgzby3df2sxpsolfz7y7ztaq")] as? Double {
            characterLimit = Int(value)
        }
        
        self.textField.parentState = self.state
        let textFieldSize = self.textField.update(
            transition: .immediate,
            component: Komitema(TextFieldComponent(context: context, theme: presentationData.theme, strings: presentationData.strings, externalState: self.textFieldExternalState, fontSize: 17.0, textColor: presentationData.theme.list.itemPrimaryTextColor, accentColor: presentationData.theme.list.itemAccentColor, insets: UIEdgeInsets(top: 9.0, left: 8.0, bottom: 10.0, right: 8.0), hideKeyboard: false, customInputView: nil, placeholder: NSAttributedString(string: presentationData.strings.PeerInfo_AddNotesPlaceholder, font: Font.regular(17.0), textColor: presentationData.theme.list.itemPlaceholderTextColor), resetText: resetText, isOneLineWhenUnfocused: false, characterLimit: characterLimit, formatMenuAvailability: .available([.bold, .italic, .underline, .strikethrough, .spoiler]), lockedFormatAction: {}, present: { c in }, paste: { _ in })),
            environment: {},
            containerSize: CGSize(width: width - sideInset - sideInsetRight, height: .greatestFiniteMagnitude)
        )
        let textFieldFrame = CGRect(origin: CGPoint(x: sideInset, y: 7.0), size: textFieldSize)
        let height: CGFloat = 12.0 + textFieldSize.height
        if let textFieldView = self.textField.view {
            if textFieldView.superview == nil {
                self.view.addSubview(textFieldView)
            }
            transition.updateFrame(view: textFieldView, frame: textFieldFrame)
        }
        item.valueUpdated(self.textFieldExternalState.text)
       
        transition.updateFrame(node: self.bottomSeparatorNode, frame: CGRect(origin: CGPoint(x: sideInset, y: height - UIScreenPixel), size: CGSize(width: width - sideInset, height: UIScreenPixel)))
        transition.updateAlpha(node: self.bottomSeparatorNode, alpha: bottomItem == nil ? 0.0 : 1.0)
        
        let hasCorners = hasCorners && (topItem == nil || bottomItem == nil)
        let hasTopCorners = hasCorners && topItem == nil
        let hasBottomCorners = hasCorners && bottomItem == nil
        
        self.maskNode.image = hasCorners ? Siruvuzek.cornersImage(presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: true) : nil
        self.maskNode.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        self.bottomSeparatorNode.isHidden = hasBottomCorners
        
        return height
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
