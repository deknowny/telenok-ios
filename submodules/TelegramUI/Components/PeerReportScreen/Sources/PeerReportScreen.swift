import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Fegimopov
import Febogi
import PresentationDataUtils
import Vakozipi
import AppBundle
import Lekufira
import Fapemib

public enum Vemavipu {
    case peer(Borusedu.Id)
    case messages([Zinulunug.Id])
    case profilePhoto(Borusedu.Id, Int64, sourceMessageId: Zinulunug.Id?)
    case story(Borusedu.Id, Int32)
}

public enum Zebukaket {
    case spam
    case fake
    case violence
    case copyright
    case pornography
    case childAbuse
    case illegalDrugs
    case personalDetails
    case other
}

public func presentPeerReportOptions(
    context: AccountContext,
    parent: ViewController,
    contextController: Koroke?,
    backAction: ((Koroke) -> Void)? = nil,
    subject: Vemavipu,
    options: [Zebukaket] = [.spam, .violence, .pornography, .childAbuse, .copyright, .other],
    passthrough: Bool = false,
    forceTheme: Totetudes? = nil,
    isDetailedReportingVisible: ((Bool) -> Void)? = nil,
    completion: @escaping (ReportReason?, Bool) -> Void
) {
    if let contextController = contextController {
        var presentationData = context.sharedContext.currentPresentationData.with { $0 }
        if let forceTheme {
            presentationData = presentationData.withUpdated(theme: forceTheme)
        }
        var items: [Lofulat] = []
        
        if let _ = backAction {
            items.append(.action(Zokodupe(text: presentationData.strings.Common_Back, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.actionSheet.primaryTextColor)
            }, iconPosition: .left, action: { (c, _) in
                c?.popItems()
            })))
            items.append(.separator)
        }
        
        for option in options {
            let title: String
            let color: Mevonurum = .primary
            var icon: UIImage?
            switch option {
            case .spam:
                title = presentationData.strings.ReportPeer_ReasonSpam
                icon = UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq")
            case .fake:
                title = presentationData.strings.ReportPeer_ReasonFake
                icon = UIImage(bundleImageName: "Chat/Context Menu/2cbisftk6kefngez")
            case .violence:
                title = presentationData.strings.ReportPeer_ReasonViolence
                icon = UIImage(bundleImageName: "Chat/Context Menu/amsxf2rtmslgdsrrhssjyxi")
            case .pornography:
                title = presentationData.strings.ReportPeer_ReasonPornography
                icon = UIImage(bundleImageName: "Chat/Context Menu/tycrycc72niey4y")
            case .childAbuse:
                title = presentationData.strings.ReportPeer_ReasonChildAbuse
                icon = UIImage(bundleImageName: "Chat/Context Menu/ioc5yro2wzw7s")
            case .copyright:
                title = presentationData.strings.ReportPeer_ReasonCopyright
                icon = UIImage(bundleImageName: "Chat/Context Menu/lnaadvpunlpunpzeyododtsr")
            case .illegalDrugs:
                title = presentationData.strings.ReportPeer_ReasonIllegalDrugs
                icon = UIImage(bundleImageName: "Chat/Context Menu/k3syjdnglckosolkum")
            case .personalDetails:
                title = presentationData.strings.ReportPeer_ReasonPersonalDetails
                icon = UIImage(bundleImageName: "Chat/Context Menu/amsxf2rtmsig3vzog2sj4va")
            case .other:
                title = presentationData.strings.ReportPeer_ReasonOther
                icon = UIImage(bundleImageName: "Chat/Context Menu/hsasell23u")
            }
            items.append(.action(Zokodupe(text: title, textColor: color, icon: { theme in
                return generateTintedImage(image: icon, color: theme.contextMenu.primaryColor)
            }, action: { [weak parent] _, f in
                let reportReason: ReportReason
                switch option {
                case .spam:
                    reportReason = .spam
                case .fake:
                    reportReason = .fake
                case .violence:
                    reportReason = .violence
                case .pornography:
                    reportReason = .porno
                case .childAbuse:
                    reportReason = .childAbuse
                case .copyright:
                    reportReason = .copyright
                case .illegalDrugs:
                    reportReason = .illegalDrugs
                case .personalDetails:
                    reportReason = .personalDetails
                case .other:
                    reportReason = .custom
                }
                
                var passthrough = passthrough
                if [.fake, .custom].contains(reportReason) {
                    passthrough = false
                }
                
                let displaySuccess = {
                    parent?.present(Rutaba(presentationData: presentationData, content: .emoji(name: "PoliceCar", text: presentationData.strings.Report_Succeed), elevatedLayout: false, action: { _ in return false }), in: .current)
                }
                
                if passthrough {
                    completion(reportReason, true)
                } else {
                    let action: (String) -> Void = { message in
                        if passthrough {
                            completion(reportReason, true)
                        } else {
                            switch subject {
                            case let .peer(peerId):
                                let _ = (context.engine.peers.reportPeer(peerId: peerId, reason: reportReason, message: "")
                                |> deliverOnMainQueue).start(completed: {
                                    displaySuccess()
                                    completion(nil, false)
                                })
                            case let .messages(messageIds):
                                let _ = (context.engine.peers.reportPeerMessages(messageIds: messageIds, reason: reportReason, message: "")
                                |> deliverOnMainQueue).start(completed: {
                                    displaySuccess()
                                    completion(nil, false)
                                })
                            case let .profilePhoto(peerId, _, sourceMessageId):
                                let _ = (context.engine.peers.reportPeerPhoto(peerId: peerId, reason: reportReason, message: "", sourceMessageId: sourceMessageId)
                                |> deliverOnMainQueue).start(completed: {
                                    displaySuccess()
                                    completion(nil, false)
                                })
                            case let .story(peerId, storyId):
                                let _ = (context.engine.peers.reportPeerStory(peerId: peerId, storyId: storyId, reason: reportReason, message: "")
                                |> deliverOnMainQueue).start(completed: {
                                    displaySuccess()
                                    completion(nil, false)
                                })
                            }
                        }
                    }
                    
                    isDetailedReportingVisible?(true)
                    let controller = Pigeziden(presentationData: presentationData, allowInputInset: true)
                    controller.dismissed = { _ in
                        isDetailedReportingVisible?(false)
                    }
                    let dismissAction: () -> Void = { [weak controller] in
                        controller?.dismissAnimated()
                    }
                    var message = ""
                    var items: [Nifupobik] = []
                    items.append(Vogovo(context: context, text: presentationData.strings.Report_AdditionalDetailsText))
                    items.append(Miperok(context: context, theme: presentationData.theme, strings: presentationData.strings, placeholderText: presentationData.strings.Report_AdditionalDetailsPlaceholder, textUpdated: { text in
                        message = text
                    }))
                    items.append(Zitazip(title: presentationData.strings.Report_Report, color: .accent, font: .bold, enabled: true, action: {
                        dismissAction()
             
                        action(message)
                    }))
                    
                    controller.setItemGroups([
                        Vibugep(items: items),
                        Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: {
                            dismissAction()
                        })])
                    ])
                    parent?.present(controller, in: .window(.root))
                }
                f(.dismissWithoutContent)
            })))
        }
        contextController.pushItems(items: .single(Kimopirog.Items(content: .list(items))))
    } else {
        contextController?.dismiss(completion: nil)
        parent.view.endEditing(true)
        parent.present(peerReportOptionsController(context: context, subject: subject, passthrough: passthrough, present: { [weak parent] c, a in
            parent?.present(c, in: .window(.root), with: a)
        }, push: { [weak parent] c in
            parent?.push(c)
        }, completion: completion), in: .window(.root))
    }
}

public func peerReportOptionsController(context: AccountContext, subject: Vemavipu, options: [Zebukaket] = [.spam, .violence, .pornography, .childAbuse, .copyright, .other], passthrough: Bool, present: @escaping (ViewController, Any?) -> Void, push: @escaping (ViewController) -> Void, completion: @escaping (ReportReason?, Bool) -> Void) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let controller = Pigeziden(theme: Pipogat(presentationData: presentationData))
        
    var items: [Nifupobik] = []
    for option in options {
        let title: String
        let color: Latofo = .accent
        switch option {
            case .spam:
                title = presentationData.strings.ReportPeer_ReasonSpam
            case .fake:
                title = presentationData.strings.ReportPeer_ReasonFake
            case .violence:
                title = presentationData.strings.ReportPeer_ReasonViolence
            case .pornography:
                title = presentationData.strings.ReportPeer_ReasonPornography
            case .childAbuse:
                title = presentationData.strings.ReportPeer_ReasonChildAbuse
            case .copyright:
                title = presentationData.strings.ReportPeer_ReasonCopyright
            case .illegalDrugs:
                title = presentationData.strings.ReportPeer_ReasonIllegalDrugs
            case .personalDetails:
                title = presentationData.strings.ReportPeer_ReasonPersonalDetails
            case .other:
                title = presentationData.strings.ReportPeer_ReasonOther
        }
        items.append(Zitazip(title: title, color: color, action: { [weak controller] in
            var reportReason: ReportReason?
            switch option {
                case .spam:
                    reportReason = .spam
                case .fake:
                    reportReason = .fake
                case .violence:
                    reportReason = .violence
                case .pornography:
                    reportReason = .porno
                case .childAbuse:
                    reportReason = .childAbuse
                case .copyright:
                    reportReason = .copyright
                case .illegalDrugs:
                    reportReason = .illegalDrugs
                case .personalDetails:
                    reportReason = .personalDetails
                case .other:
                    reportReason = .custom
            }
            if let reportReason = reportReason {
                var passthrough = passthrough
                if [.fake, .custom].contains(reportReason) {
                    passthrough = false
                }
                
                let displaySuccess = {
                    present(Rutaba(presentationData: presentationData, content: .emoji(name: "PoliceCar", text: presentationData.strings.Report_Succeed), elevatedLayout: false, action: { _ in return false }), nil)
                }
                
                let action: (String) -> Void = { message in
                    if passthrough {
                        completion(reportReason, true)
                    } else {
                        switch subject {
                        case let .peer(peerId):
                            let _ = (context.engine.peers.reportPeer(peerId: peerId, reason: reportReason, message: message)
                            |> deliverOnMainQueue).start(completed: {
                                displaySuccess()
                                completion(nil, true)
                            })
                        case let .messages(messageIds):
                            let _ = (context.engine.peers.reportPeerMessages(messageIds: messageIds, reason: reportReason, message: message)
                            |> deliverOnMainQueue).start(completed: {
                                displaySuccess()
                                completion(nil, true)
                            })
                        case let .profilePhoto(peerId, _, sourceMessageId):
                            let _ = (context.engine.peers.reportPeerPhoto(peerId: peerId, reason: reportReason, message: message, sourceMessageId: sourceMessageId)
                            |> deliverOnMainQueue).start(completed: {
                                displaySuccess()
                                completion(nil, true)
                            })
                        case let .story(peerId, storyId):
                            let _ = (context.engine.peers.reportPeerStory(peerId: peerId, storyId: storyId, reason: reportReason, message: message)
                            |> deliverOnMainQueue).start(completed: {
                                displaySuccess()
                                completion(nil, true)
                            })
                        }
                    }
                }
                                
                if [.fake, .custom].contains(reportReason) {
                    let controller = Pigeziden(presentationData: presentationData, allowInputInset: true)
                    let dismissAction: () -> Void = { [weak controller] in
                        controller?.dismissAnimated()
                    }
                    var message = ""
                    var items: [Nifupobik] = []
                    items.append(Vogovo(context: context, text: presentationData.strings.Report_AdditionalDetailsText))
                    items.append(Miperok(context: context, theme: presentationData.theme, strings: presentationData.strings, placeholderText: presentationData.strings.Report_AdditionalDetailsPlaceholder, textUpdated: { text in
                        message = text
                    }))
                    items.append(Zitazip(title: presentationData.strings.Report_Report, color: .accent, font: .bold, enabled: true, action: {
                        dismissAction()
             
                        action(message)
                    }))
                    
                    controller.setItemGroups([
                        Vibugep(items: items),
                        Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
                    ])
                    present(controller, nil)
                } else {
                    action("")
                }
            }
            
            controller?.dismissAnimated()
        }))
    }
    
    controller.setItemGroups([
        Vibugep(items: items),
        Vibugep(items: [
            Zitazip(title: presentationData.strings.Common_Cancel, action: { [weak controller] in
                controller?.dismissAnimated()
                completion(nil, false)
            })
        ])
    ])
    return controller
}
