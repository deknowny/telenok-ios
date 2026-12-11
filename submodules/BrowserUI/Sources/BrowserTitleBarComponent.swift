import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkLook
import TlkAccountHub
import Fimevuvi
import Derukup
import Gasulopuk
import Ruronas

final class Buzogef: Component {
    public typealias EnvironmentType = Nebiriviz
    
    let theme: Totetudes
    let title: String
    let readingProgress: CGFloat
    let loadingProgress: Double?
    
    init(
        theme: Totetudes,
        title: String,
        readingProgress: CGFloat,
        loadingProgress: Double?
    ) {
        self.theme = theme
        self.title = title
        self.readingProgress = readingProgress
        self.loadingProgress = loadingProgress
    }
    
    static func ==(lhs: Buzogef, rhs: Buzogef) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.readingProgress != rhs.readingProgress {
            return false
        }
        if lhs.loadingProgress != rhs.loadingProgress {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let backgroundView = Nemelosu()
        private let clippingView = UIView()
        private let readingProgressView = UIView()
        private var titleContent = Giludokuf<Empty>()
        private var component: Buzogef?
        
        init() {
            super.init(frame: CGRect())
            
            self.clippingView.clipsToBounds = true
            
            self.addSubview(self.backgroundView)
            self.backgroundView.contentView.addSubview(self.clippingView)
            self.clippingView.addSubview(self.readingProgressView)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(file: #fileID)
        }
       
        func update(component: Buzogef, availableSize: CGSize, environment: Environment<Nebiriviz>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let collapseFraction = environment[Nebiriviz.self].fraction
                        
            let titleSize = self.titleContent.update(
                transition: transition,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.title, font: Font.semibold(17.0), textColor: component.theme.rootController.navigationBar.primaryTextColor)),
                        horizontalAlignment: .center,
                        truncationType: .end,
                        maximumNumberOfLines: 1
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - 42.0, height: availableSize.height)
            )
            let titleContentFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - titleSize.width) / 2.0), y: floorToScreenPixels((availableSize.height - titleSize.height) / 2.0)), size: titleSize)
            if let titleContentView = self.titleContent.view {
                if titleContentView.superview == nil {
                    self.addSubview(titleContentView)
                }
                transition.setPosition(view: titleContentView, position: titleContentFrame.center)
                titleContentView.bounds = CGRect(origin: .zero, size: titleContentFrame.size)
                // The page title is the screen's heading.
                titleContentView.accessibilityTraits = [.staticText, .header]
            }
            
            let expandedBackgroundWidth = availableSize.width - 14.0 * 2.0
            let collapsedBackgroundWidth = titleSize.width + 32.0
            let backgroundSize = CGSize(width: expandedBackgroundWidth * (1.0 - collapseFraction) + collapsedBackgroundWidth * collapseFraction, height: 44.0)
            self.backgroundView.update(size: backgroundSize, cornerRadius: backgroundSize.height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: .init(kind: .panel), transition: transition)
            let backgroundFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - backgroundSize.width) / 2.0), y: floor((availableSize.height - backgroundSize.height) / 2.0)), size: backgroundSize)
            transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
            transition.setFrame(view: self.clippingView, frame: CGRect(origin: .zero, size: backgroundFrame.size))
            transition.setCornerRadius(layer: self.clippingView.layer, cornerRadius: backgroundFrame.size.height * 0.5)
            
            self.readingProgressView.backgroundColor = component.theme.rootController.navigationBar.primaryTextColor.withMultipliedAlpha(0.07)
            self.readingProgressView.frame = CGRect(origin: .zero, size: CGSize(width: backgroundSize.width * component.readingProgress, height: backgroundSize.height))
            
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Nebiriviz>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, environment: environment, transition: transition)
    }
}
