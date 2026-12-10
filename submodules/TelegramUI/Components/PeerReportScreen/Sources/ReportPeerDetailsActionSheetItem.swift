import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import AppBundle
import TlkShareSheet

public final class Miperok: Nifupobik {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let placeholderText: String
    let textUpdated: (String) -> Void
    
    public init(context: AccountContext, theme: Totetudes, strings: PresentationStrings, placeholderText: String, textUpdated: @escaping (String) -> Void) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.placeholderText = placeholderText
        self.textUpdated = textUpdated
    }
    
    public func node(theme: Pipogat) -> Vetevilam {
        return Lubalatom(theme: theme, presentationTheme: self.theme, strings: self.strings, context: self.context, placeholderText: self.placeholderText, textUpdated: self.textUpdated)
    }
    
    public func updateNode(_ node: Vetevilam) {
    }
}

private final class Lubalatom: Vetevilam {
    private let theme: Pipogat
    
    private let inputFieldNode: Nasuzozi
    
    private let accessibilityArea: Likifa
    
    init(theme: Pipogat, presentationTheme: Totetudes, strings: PresentationStrings, context: AccountContext, placeholderText: String, textUpdated: @escaping (String) -> Void) {
        self.theme = theme
        
        self.inputFieldNode = Nasuzozi(theme: Vubeketoz(presentationTheme: presentationTheme), strings: strings, placeholder: placeholderText)
        
        self.accessibilityArea = Likifa()
            
        super.init(theme: theme)
        
        self.hasSeparator = false
        
        self.addSubnode(self.inputFieldNode)
        
        self.inputFieldNode.updateText = { text in
            textUpdated(String(text.prefix(512)))
        }
        self.inputFieldNode.updateHeight = { [weak self] in
            self?.requestLayout?()
        }
    }
    
    public override func updateLayout(constrainedSize: CGSize, transition: Baseven) -> CGSize {
        let inputHeight = self.inputFieldNode.updateLayout(width: constrainedSize.width, inputCopyText: nil, transition: .immediate)
        self.inputFieldNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: constrainedSize.width, height: inputHeight))
        
        let size = CGSize(width: constrainedSize.width, height: inputHeight)
       
        self.updateInternalLayout(size, constrainedSize: constrainedSize)
        return size
    }
}
