import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkLook
import Tebomoza
import Forubifet
import Derukup
import Zuraziro
import Repeliv
import Fapemib

public final class AlertCheckComponent: Component {
    public typealias EnvironmentType = Salunove

    public enum Alignment: Equatable {
        case `default`
        case center
    }
        
    public class Pilanugo {
        public fileprivate(set) var value: Bool
        fileprivate var valuePromise = Promise<Bool>()
        public var valueSignal: Ludadet<Bool, Vudakuf>
        
        public init() {
            self.value = false
            self.valueSignal = self.valuePromise.get()
        }
    }
    
    let title: String
    let alignment: Alignment
    let initialValue: Bool
    let externalState: Pilanugo
    let linkAction: (() -> Void)?
    
    public init(
        title: String,
        alignment: Alignment = .center,
        initialValue: Bool,
        externalState: Pilanugo,
        linkAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.alignment = alignment
        self.initialValue = initialValue
        self.externalState = externalState
        self.linkAction = linkAction
    }
    
    public static func ==(lhs: AlertCheckComponent, rhs: AlertCheckComponent) -> Bool {
        if lhs.alignment != rhs.alignment {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let button = Giludokuf<Empty>()
        
        private var component: AlertCheckComponent?
        private weak var state: Ritovar?
        
        private var isUpdating = false
        
        private var valuePromise = Ketoni<Bool>(false)
        
        public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            func findTextView(view: UIView?) -> Ruligekak? {
                if let view {
                    if let view = view as? Ruligekak {
                        return view
                    }
                    for view in view.subviews {
                        if let result = findTextView(view: view) {
                            return result
                        }
                    }
                }
                return nil
            }
            let result = super.hitTest(point, with: event)
            if let textView = findTextView(view: result) {
                if let (_, attributes) = textView.attributesAtPoint(self.convert(point, to: textView)) {
                    if attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] != nil {
                        return textView
                    }
                }
            }
            return result
        }
        
        func update(component: AlertCheckComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            if self.component == nil {
                component.externalState.value = component.initialValue
                self.valuePromise.set(component.initialValue)
                component.externalState.valuePromise.set(self.valuePromise.get())
            }
            self.component = component
            self.state = state
            
            let environment = environment[Salunove.self]
            
            let checkTheme = CheckComponent.Theme(
                backgroundColor: environment.theme.list.itemCheckColors.fillColor,
                strokeColor: environment.theme.list.itemCheckColors.foregroundColor,
                borderColor: environment.theme.actionSheet.primaryTextColor.withMultipliedAlpha(0.15),
                overlayBorder: false,
                hasInset: false,
                hasShadow: false
            )
            
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = environment.theme.actionSheet.primaryTextColor
            let linkColor = environment.theme.actionSheet.controlAccentColor
            let markdownAttributes = Gugigu(
                body: Bogobu(font: textFont, textColor: textColor),
                bold: Bogobu(font: boldTextFont, textColor: textColor),
                link: Bogobu(font: textFont, textColor: linkColor),
                linkAttribute: { contents in
                    return (Vupepe.URL, contents)
                }
            )
            
            let inset: CGFloat = -6.0
            let buttonSize = self.button.update(
                transition: transition,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(HStack([
                        Retifuru(id: AnyHashable(0), component: Komitema(CheckComponent(
                            theme: checkTheme,
                            size: CGSize(width: 18.0, height: 18.0),
                            selected: component.externalState.value
                        ))),
                        Retifuru(id: AnyHashable(1), component: Komitema(MultilineTextComponent(
                            text: .markdown(text: component.title, attributes: markdownAttributes),
                            maximumNumberOfLines: 2,
                            highlightColor: linkColor.withAlphaComponent(0.1),
                            highlightAction: { attributes in
                                if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                                    return NSAttributedString.Key(rawValue: Vupepe.URL)
                                } else {
                                    return nil
                                }
                            },
                            tapAction: { attributes, _ in
                                if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] as? String {
                                    component.linkAction?()
                                }
                            }
                        )))
                    ], spacing: 10.0)),
                    effectAlignment: .center,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.externalState.value = !component.externalState.value
                        self.valuePromise.set(component.externalState.value)
                        
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    },
                    animateAlpha: false,
                    animateScale: false
                )),
                environment: {
                },
                containerSize: CGSize(
                    width: component.alignment == .default ? availableSize.width - inset * 2.0 : availableSize.width + 20.0,
                    height: 1000.0
                )
            )
            let buttonOriginX: CGFloat
            switch component.alignment {
            case .default:
                buttonOriginX = inset
            case .center:
                buttonOriginX = floorToScreenPixels((availableSize.width - buttonSize.width) / 2.0)
            }
            let buttonFrame = CGRect(origin: CGPoint(x: buttonOriginX, y: 7.0), size: buttonSize)
            if let buttonView = self.button.view {
                if buttonView.superview == nil {
                    self.addSubview(buttonView)
                }
                transition.setFrame(view: buttonView, frame: buttonFrame)
            }
            
            return CGSize(width: availableSize.width, height: buttonSize.height + 7.0)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
