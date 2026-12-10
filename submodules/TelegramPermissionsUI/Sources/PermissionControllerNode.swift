import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Vimovimo
import AppBundle

public struct Moguke: Equatable {
    let light: UIImage?
    let dark: UIImage?
    
    public init(light: UIImage?, dark: UIImage?) {
        self.light = light
        self.dark = dark
    }
}

public enum Lumili: Equatable {
    case permission(Numetelu?)
    case custom(icon: Mubivela, title: String, subtitle: String?, text: String, buttonTitle: String, secondaryButtonTitle: String?, footerText: String?)
}

private struct Komafut: Equatable {
    var state: Lumili?
}

private struct Bovubaz: Equatable {
    let layout: Vilenilo
    let navigationHeight: CGFloat
}

private struct Midepuf: Equatable {
    var layout: Bovubaz?
    var data: Komafut
}

private struct Nizese: Equatable {
    var layout: Bovubaz
    var data: Komafut
}

extension Nizese {
    init?(_ state: Midepuf) {
        guard let layout = state.layout else {
            return nil
        }
        self.init(layout: layout, data: state.data)
    }
}

private func localizedString(for key: String, strings: PresentationStrings, fallback: String = "") -> String {
    if let string = strings.primaryComponent.dict[key] {
        return string
    } else if let string = strings.secondaryComponent?.dict[key] {
        return string
    } else {
        return fallback
    }
}

final class Pebobevo: TKDisplayNode {
    private let context: AccountContext
    private var presentationData: Gasutu
    private let splitTest: Gefivesal?
    
    private var innerState: Midepuf
    
    private var contentNode: Lapagugib?
    
    var allow: (() -> Void)?
    var openPrivacyPolicy: (() -> Void)?
    var dismiss: (() -> Void)?
    
    init(context: AccountContext, splitTest: Gefivesal?) {
        self.context = context
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.splitTest = splitTest
        self.innerState = Midepuf(layout: nil, data: Komafut(state: nil))
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.updatePresentationData(self.presentationData)
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        
        self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.contentNode?.updatePresentationData(self.presentationData)
    }
    
    func animateIn(completion: (() -> Void)? = nil) {
        self.layer.animatePosition(from: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), to: self.layer.position, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring)
    }
    
    func animateOut(completion: (() -> Void)? = nil) {
        self.layer.animatePosition(from: self.layer.position, to: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, completion: { _ in
            completion?()
        })
    }
    
    public func setState(_ state: Lumili, transition: Baseven) {
        self.updateState({ currentState -> Midepuf in
            return Midepuf(layout: currentState.layout, data: Komafut(state: state))
        }, transition: transition)
    }
    
    private func updateState(_ f: (Midepuf) -> Midepuf, transition: Baseven) {
        let updatedState = f(self.innerState)
        if updatedState != self.innerState {
            self.innerState = updatedState
            if let state = Nizese(updatedState) {
                self.transition(state: state, transition: transition)
            }
        }
    }
    
    private func transition(state: Nizese, transition: Baseven) {
        var insets = state.layout.layout.insets(options: [.statusBar])
        if state.layout.layout.safeInsets.left != state.layout.layout.safeInsets.right {
            // Beside iPhone Duo's side strip the content keeps to the band between the side insets; equal insets keep
            // the full width as before.
            insets.left = state.layout.layout.safeInsets.left
            insets.right = state.layout.layout.safeInsets.right
        }
        let contentFrame = CGRect(origin: CGPoint(x: 0.0, y: state.layout.navigationHeight), size: CGSize(width: state.layout.layout.size.width, height: state.layout.layout.size.height))
        
        if let state = state.data.state {
            switch state {
                case let .permission(permission):
                    if permission?.kind.rawValue != self.contentNode?.kind {
                        if let dataState = permission {
                            let icon: UIImage?
                            let title: String
                            let text: String
                            let buttonTitle: String
                            let hasPrivacyPolicy: Bool
                            
                            switch dataState {
                                case let .contacts(status):
                                    icon = UIImage(bundleImageName: "Settings/Permissions/kkh4crojxr5p4")
                                    if let splitTest = self.splitTest, case let .modal(titleKey, textKey, allowTitleKey, allowInSettingsTitleKey) = splitTest.configuration.contacts {
                                        title = localizedString(for: titleKey, strings: self.presentationData.strings)
                                        text = localizedString(for: textKey, strings: self.presentationData.strings)
                                        if status == .denied {
                                            buttonTitle = localizedString(for: allowInSettingsTitleKey, strings: self.presentationData.strings)
                                        } else {
                                            buttonTitle = localizedString(for: allowTitleKey, strings: self.presentationData.strings)
                                        }
                                    } else {
                                        title = self.presentationData.strings.Permissions_ContactsTitle_v0
                                        text = self.presentationData.strings.Permissions_ContactsText_v0
                                        if status == .denied {
                                            buttonTitle = self.presentationData.strings.Permissions_ContactsAllowInSettings_v0
                                        } else {
                                            buttonTitle = self.presentationData.strings.Permissions_ContactsAllow_v0
                                        }
                                    }
                                    hasPrivacyPolicy = true
                                case let .notifications(status):
                                    icon = UIImage(bundleImageName: "Settings/Permissions/g62mgdkxkiiwpi5h65osm")
                                    if let splitTest = self.splitTest, case let .modal(titleKey, textKey, allowTitleKey, allowInSettingsTitleKey) = splitTest.configuration.notifications {
                                        title = localizedString(for: titleKey, strings: self.presentationData.strings, fallback: self.presentationData.strings.Permissions_NotificationsTitle_v0)
                                        text = localizedString(for: textKey, strings: self.presentationData.strings, fallback: self.presentationData.strings.Permissions_NotificationsText_v0)
                                        if status == .denied {
                                            buttonTitle = localizedString(for: allowInSettingsTitleKey, strings: self.presentationData.strings, fallback: self.presentationData.strings.Permissions_NotificationsAllowInSettings_v0)
                                        } else {
                                            buttonTitle = localizedString(for: allowTitleKey, strings: self.presentationData.strings, fallback: self.presentationData.strings.Permissions_NotificationsAllow_v0)
                                        }
                                    } else {
                                        title = self.presentationData.strings.Permissions_NotificationsTitle_v0
                                        text = self.presentationData.strings.Permissions_NotificationsText_v0
                                        if status == .denied {
                                            buttonTitle = self.presentationData.strings.Permissions_NotificationsAllowInSettings_v0
                                        } else {
                                            buttonTitle = self.presentationData.strings.Permissions_NotificationsAllow_v0
                                        }
                                    }
                                    hasPrivacyPolicy = false
                                case let .siri(status):
                                    icon = UIImage(bundleImageName: tlkLit("gq64br26rhafiwxmbcss42ltzgqoep2jrtf7rvyn"))
                                    title = self.presentationData.strings.Permissions_SiriTitle_v0
                                    text = self.presentationData.strings.Permissions_SiriText_v0
                                    if status == .denied {
                                        buttonTitle = self.presentationData.strings.Permissions_SiriAllowInSettings_v0
                                    } else {
                                        buttonTitle = self.presentationData.strings.Permissions_SiriAllow_v0
                                    }
                                    hasPrivacyPolicy = false
                                case .cellularData:
                                    icon = UIImage(bundleImageName: "Settings/Permissions/iq6joahu3dn5sli2cogq")
                                    title = self.presentationData.strings.Permissions_CellularDataTitle_v0
                                    text = self.presentationData.strings.Permissions_CellularDataText_v0
                                    buttonTitle = self.presentationData.strings.Permissions_CellularDataAllowInSettings_v0
                                    hasPrivacyPolicy = false
                            }
                            
                            let contentNode = Lapagugib(context: self.context, theme: self.presentationData.theme, strings: self.presentationData.strings, kind: dataState.kind.rawValue, icon: .image(icon), title: title, text: text, buttonTitle: buttonTitle, secondaryButtonTitle: nil, buttonAction: { [weak self] in
                                self?.allow?()
                                }, openPrivacyPolicy: hasPrivacyPolicy ? self.openPrivacyPolicy : nil)
                            self.insertSubnode(contentNode, at: 0)
                            contentNode.updateLayout(size: contentFrame.size, insets: insets, transition: .immediate)
                            contentNode.frame = contentFrame
                            if let currentContentNode = self.contentNode {
                                transition.updatePosition(node: currentContentNode, position: CGPoint(x: -contentFrame.size.width / 2.0, y: contentFrame.midY), completion: { [weak currentContentNode] _ in
                                    currentContentNode?.removeFromSupernode()
                                })
                                transition.animateHorizontalOffsetAdditive(node: contentNode, offset: -contentFrame.width)
                            } else if transition.isAnimated {
                                contentNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
                            }
                            self.contentNode = contentNode
                        } else if let currentContentNode = self.contentNode {
                            transition.updateAlpha(node: currentContentNode, alpha: 0.0, completion: { [weak currentContentNode] _ in
                                currentContentNode?.removeFromSupernode()
                            })
                            self.contentNode = nil
                        }
                    } else if let contentNode = self.contentNode {
                        transition.updateFrame(node: contentNode, frame: contentFrame)
                        contentNode.updateLayout(size: contentFrame.size, insets: insets, transition: transition)
                    }
                case let .custom(icon, title, subtitle, text, buttonTitle, secondaryButtonTitle, footerText):
                    if let contentNode = self.contentNode {
                        transition.updateFrame(node: contentNode, frame: contentFrame)
                        contentNode.updateLayout(size: contentFrame.size, insets: insets, transition: transition)
                    } else {                        
                        let contentNode = Lapagugib(context: self.context, theme: self.presentationData.theme, strings: self.presentationData.strings, kind: 0, icon: icon, title: title, subtitle: subtitle, text: text, buttonTitle: buttonTitle, secondaryButtonTitle: secondaryButtonTitle, footerText: footerText, buttonAction: { [weak self] in
                            self?.allow?()
                        }, openPrivacyPolicy: secondaryButtonTitle != nil ? { [weak self] in
                            self?.dismiss?()
                        } : nil)
                        self.insertSubnode(contentNode, at: 0)
                        contentNode.updateLayout(size: contentFrame.size, insets: insets, transition: .immediate)
                        contentNode.frame = contentFrame
                        self.contentNode = contentNode
                    }
            }
        }
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.updateState({ state in
            var state = state
            state.layout = Bovubaz(layout: layout, navigationHeight: navigationBarHeight)
            return state
        }, transition: transition)
    }
    
    @objc(k4e406100) func privacyPolicyPressed() {
        self.openPrivacyPolicy?()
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
