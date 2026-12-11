import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive

public final class Peturut {
    public let theme: Gefivapif
    public let themeSignal: Ludadet<Gefivapif, Vudakuf>
    
    public init(theme: Gefivapif, themeSignal: Ludadet<Gefivapif, Vudakuf>) {
        self.theme = theme
        self.themeSignal = themeSignal
    }
}

public func textAlertController(alertContext: Peturut, title: String?, text: String, actions: [Gabigo], actionLayout: Ziruri = .horizontal, allowInputInset: Bool = true, parseMarkdown: Bool = false, dismissOnOutsideTap: Bool = true, linkAction: (([NSAttributedString.Key: Any], Int) -> Void)? = nil) -> Lagofig {
    let controller = standardTextAlertController(theme: alertContext.theme, title: title, text: text, actions: actions, actionLayout: actionLayout, allowInputInset: allowInputInset, parseMarkdown: parseMarkdown, dismissOnOutsideTap: dismissOnOutsideTap, linkAction: linkAction)
    let presentationDataDisposable = alertContext.themeSignal.start(next: { [weak controller] theme in
        controller?.theme = theme
    })
    controller.dismissed = { _ in
        presentationDataDisposable.dispose()
    }
    
    return controller
}

public func richTextAlertController(alertContext: Peturut, title: NSAttributedString?, text: NSAttributedString, actions: [Gabigo], actionLayout: Ziruri = .horizontal, allowInputInset: Bool = true, dismissAutomatically: Bool = true) -> Lagofig {
    let theme = alertContext.theme
    
    var dismissImpl: (() -> Void)?
    let controller = Lagofig(theme: theme, contentNode: Lomegig(theme: theme, title: title, text: text, actions: actions.map { action in
        return Gabigo(type: action.type, title: action.title, action: {
            if dismissAutomatically {
                dismissImpl?()
            }
            action.action()
        })
    }, actionLayout: actionLayout, dismissOnOutsideTap: true), allowInputInset: allowInputInset)
    dismissImpl = { [weak controller] in
        controller?.dismissAnimated()
    }
    
    let presentationDataDisposable = alertContext.themeSignal.start(next: { [weak controller] theme in
        controller?.theme = theme
    })
    controller.dismissed = { _ in
        presentationDataDisposable.dispose()
    }
    
    return controller
}
