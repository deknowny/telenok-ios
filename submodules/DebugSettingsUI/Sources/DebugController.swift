import Foundation
import UIKit
#if TELENOK_MESSAGE_WIDGETS
import MessageWidgetStress
#endif
import TlkCanvas
import TlkReactive
import TlkKernel
import MessageUI
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import Lotevarus
import TlkAccountHub
import AppBundle
import TlkUtils
import WebKit
import Vokibup
import TelenokCallPQ
import Gitatodin
import Tebomoza
import Genipe
import ThreadSampler
import Gazeragik
import Fegimopov
import Zubamuz
import Pukozita
import Sipovofom
import Mesebu

@objc private final class Govanuviz: NSObject, MFMailComposeViewControllerDelegate {
    public func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true, completion: nil)
    }
}

private final class Nipesuvad {
    let sharedContext: Luzilu
    let context: AccountContext?
    let mailComposeDelegate: Govanuviz
    let presentController: (ViewController, Fefirob?) -> Void
    let pushController: (ViewController) -> Void
    let getRootController: () -> UIViewController?
    let getNavigationController: () -> NavigationController?
    var openLogs: () -> Void = {}
    var isTestingPasscodeMigration = false
    
    init(sharedContext: Luzilu, context: AccountContext?, mailComposeDelegate: Govanuviz, presentController: @escaping (ViewController, Fefirob?) -> Void, pushController: @escaping (ViewController) -> Void, getRootController: @escaping () -> UIViewController?, getNavigationController: @escaping () -> NavigationController?) {
        self.sharedContext = sharedContext
        self.context = context
        self.mailComposeDelegate = mailComposeDelegate
        self.presentController = presentController
        self.pushController = pushController
        self.getRootController = getRootController
        self.getNavigationController = getNavigationController
    }
}

private func presentPasscodeMigrationTest(arguments: Nipesuvad) {
    guard arguments.sharedContext.applicationBindings.isMainApp, !arguments.isTestingPasscodeMigration else {
        return
    }

    let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
    let checkState = AlertCheckComponent.Pilanugo()
    let actionsEnabled = Ketoni<Bool>(true, ignoreRepeated: true)
    var hasSelectedPasscode = false
    let test: (Gobezomos) -> Void = { challenge in
        guard !hasSelectedPasscode, !arguments.isTestingPasscodeMigration else {
            return
        }
        hasSelectedPasscode = true
        arguments.isTestingPasscodeMigration = true
        actionsEnabled.set(false)
        let isLocked = checkState.value

        let signal = updatePresentationPasscodeSettingsInteractively(accountManager: arguments.sharedContext.accountManager, { _ in
            return .defaultSettings
        })
        |> mapToSignalPromotingError { _ -> Ludadet<Never, Error> in
            return arguments.sharedContext.accountManager._internalTestPasscodeMigration(challenge, prepare: { commitAndCrash in
                try Tedire.shared._internalResetForPasscodeMigrationTest(removingProtectedData: {}, then: commitAndCrash)
            }, crash: {
                try arguments.sharedContext.appLockContext._internalCrashForPasscodeMigrationTest(isLocked: isLocked)
            })
        }
        let _ = (signal
        |> deliverOnMainQueue).start(error: { error in
            arguments.isTestingPasscodeMigration = false
            let controller = textAlertController(sharedContext: arguments.sharedContext, title: tlkLit("zvhvjwaitdkecqqfuc65wb7g7tedxhabrwrxrwj4v2nmfsty"), text: "Preparation failed. Local passcode data may already have been removed.\n\n\(error.localizedDescription)", actions: [
                Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {})
            ])
            arguments.presentController(controller, nil)
        })
    }

    let controller = Fipabumam(
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        content: [
            Retifuru(id: "title", component: Komitema(Buzemos(title: tlkLit("bjoecnc7iayhomsfkexydlpdmpy5l3m7qt6w4")))),
            Retifuru(id: "lock", component: Komitema(AlertCheckComponent(title: tlkLit("xofz47fhdayubgqhohrrih75tug23vq"), initialValue: true, externalState: checkState)))
        ],
        actions: [
            .init(title: "6-digits (123456)", action: {
                test(.numericalPassword(value: "123456"))
            }, isEnabled: actionsEnabled.get()),
            .init(title: "4-digits (1234)", action: {
                test(.numericalPassword(value: "1234"))
            }, isEnabled: actionsEnabled.get()),
            .init(title: "alphanumeric (qwerty)", action: {
                test(.plaintextPassword(value: "qwerty"))
            }, isEnabled: actionsEnabled.get()),
            .init(title: presentationData.strings.Common_Cancel, isEnabled: actionsEnabled.get())
        ],
        updatedPresentationData: (presentationData, arguments.sharedContext.presentationData)
    )
    arguments.presentController(controller, nil)
}

private extension Sizuboked.Lurugozun {
    var debugTitle: String {
        switch self {
        case .legacy:
            return "Legacy"
        case .vga:
            return "VGA (640×480)"
        case .hdBilinear:
            return "HD · Bilinear"
        case .hdLanczos:
            return "HD · Lanczos"
        }
    }
}

private enum Zesefeti: Fikevos {
    case sendLogs

    func isEqual(to other: Fikevos) -> Bool {
        return (other as? Zesefeti) == self
    }
}

private final class Ferufom: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0))
    }
}

private enum Nonode {
    case telegram
    case email
}

private enum Vivoku {
    case sendLogs
    case sendOneLog
    case sendShareLogs
    case sendGroupCallLogs
    case sendNotificationLogs
    case sendCriticalLogs
    case sendAllLogs
    case sendStorageStats

    var title: String {
        switch self {
        case .sendLogs: return "Logs"
        case .sendOneLog: return "Latest Logs"
        case .sendShareLogs: return "Share Logs"
        case .sendGroupCallLogs: return "Group Call Logs"
        case .sendNotificationLogs: return tlkLit("ubazuqfbsltuhnpy253vkin6f53a")
        case .sendCriticalLogs: return "Critical Logs"
        case .sendAllLogs: return "All Logs"
        case .sendStorageStats: return "Storage Stats"
        }
    }

    var textLayout: Mugomi {
        switch self {
        case .sendLogs, .sendShareLogs, .sendGroupCallLogs, .sendNotificationLogs:
            return .secondLineWithValue("Up to 40 MB")
        case .sendOneLog:
            return .secondLineWithValue("Up to 4 MB")
        case .sendCriticalLogs, .sendAllLogs, .sendStorageStats:
            return .singleLine
        }
    }

    func perform(arguments: Nipesuvad, destination: Nonode) {
        switch self {
        case .sendLogs:
            let _ = (Logger.shared.collectLogs()
            |> deliverOnMainQueue).start(next: { logs in

                if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                    let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                    controller.peerSelected = { [weak controller] peer, _ in
                        let peerId = peer.id

                        if let strongController = controller {
                            strongController.dismiss()

                            let lineFeed = "\n".data(using: .utf8)!
                            var rawLogData: Data = Data()
                            for (name, path) in logs {
                                if !rawLogData.isEmpty {
                                    rawLogData.append(lineFeed)
                                    rawLogData.append(lineFeed)
                                }

                                rawLogData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                                if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                                    rawLogData.append(data)
                                }
                            }

                            let tempSource = EngineTempBox.shared.tempFile(fileName: "Log.txt")
                            let tempZip = EngineTempBox.shared.tempFile(fileName: "destination.zip")

                            let _ = try? rawLogData.write(to: URL(fileURLWithPath: tempSource.path))

                            TlkZip.createZip(atPath: tempZip.path, filePaths: [tempSource.path])

                            guard let gzippedData = try? Data(contentsOf: URL(fileURLWithPath: tempZip.path)) else {
                                return
                            }

                            EngineTempBox.shared.dispose(tempSource)
                            EngineTempBox.shared.dispose(tempZip)

                            let id = Int64.random(in: Int64.min ... Int64.max)
                            let fileResource = Noduvudu(fileId: id, size: Int64(gzippedData.count), isSecretRelated: false)
                            context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: gzippedData)

                            let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: Int64(gzippedData.count), attributes: [.FileName(fileName: tlkLit("cpklqjg6tx2u32mpzlfjg63ltsix2p2j"))], alternativeRepresentations: [])
                            let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                            let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                        }
                    }
                    arguments.pushController(controller)
                }
                if destination == .email {
                    let composeController = MFMailComposeViewController()
                    composeController.mailComposeDelegate = arguments.mailComposeDelegate
                    composeController.setSubject("Telegram Logs")
                    for (name, path) in logs {
                        if let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) {
                            composeController.addAttachmentData(data, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), fileName: name)
                        }
                    }
                    arguments.getRootController()?.present(composeController, animated: true, completion: nil)
                }

            })
        case .sendOneLog:
            let _ = (Logger.shared.collectLogs()
                |> deliverOnMainQueue).start(next: { logs in

                    if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                        let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                        controller.peerSelected = { [weak controller] peer, _ in
                            let peerId = peer.id

                            if let strongController = controller {
                                strongController.dismiss()

                                let lineFeed = "\n".data(using: .utf8)!
                                var logData: Data = Data()

                                var latestLogs: [(String, String)] = []
                                if logs.count < 2 {
                                    latestLogs = logs
                                } else {
                                    for i in (logs.count - 2) ..< logs.count {
                                        latestLogs.append(logs[i])
                                    }
                                }

                                for (name, path) in latestLogs {
                                    if !logData.isEmpty {
                                        logData.append(lineFeed)
                                        logData.append(lineFeed)
                                    }

                                    logData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                                    if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                                        logData.append(data)
                                    }
                                }

                                let id = Int64.random(in: Int64.min ... Int64.max)
                                let fileResource = Noduvudu(fileId: id, size: Int64(logData.count), isSecretRelated: false)
                                context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: logData)

                                let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: Int64(logData.count), attributes: [.FileName(fileName: tlkLit("ujaysbfowtlq7exz25vqcq5fgbyq"))], alternativeRepresentations: [])
                                let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                                let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                            }
                        }
                        arguments.pushController(controller)
                    }

                    if destination == .email {
                        let composeController = MFMailComposeViewController()
                        composeController.mailComposeDelegate = arguments.mailComposeDelegate
                        composeController.setSubject("Telegram Logs")
                        for (name, path) in logs {
                            if let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) {
                                composeController.addAttachmentData(data, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), fileName: name)
                            }
                        }
                        arguments.getRootController()?.present(composeController, animated: true, completion: nil)
                    }

                })
        case .sendShareLogs:
            let _ = (Logger.shared.collectLogs(prefix: tlkLit("iwybcddb44hem5lwzyvn5oos4i"))
            |> deliverOnMainQueue).start(next: { logs in

                if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                    let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                    controller.peerSelected = { [weak controller] peer, _ in
                        let peerId = peer.id

                        if let strongController = controller {
                            strongController.dismiss()

                            let lineFeed = "\n".data(using: .utf8)!
                            var rawLogData: Data = Data()
                            for (name, path) in logs {
                                if !rawLogData.isEmpty {
                                    rawLogData.append(lineFeed)
                                    rawLogData.append(lineFeed)
                                }

                                rawLogData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                                if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                                    rawLogData.append(data)
                                }
                            }

                            let tempSource = EngineTempBox.shared.tempFile(fileName: "Log.txt")
                            let tempZip = EngineTempBox.shared.tempFile(fileName: "destination.zip")

                            let _ = try? rawLogData.write(to: URL(fileURLWithPath: tempSource.path))

                            TlkZip.createZip(atPath: tempZip.path, filePaths: [tempSource.path])

                            guard let gzippedData = try? Data(contentsOf: URL(fileURLWithPath: tempZip.path)) else {
                                return
                            }

                            EngineTempBox.shared.dispose(tempSource)
                            EngineTempBox.shared.dispose(tempZip)

                            let id = Int64.random(in: Int64.min ... Int64.max)
                            let fileResource = Noduvudu(fileId: id, size: Int64(gzippedData.count), isSecretRelated: false)
                            context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: gzippedData)

                            let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: Int64(gzippedData.count), attributes: [.FileName(fileName: tlkLit("cpklqjg6tx2u32mpzlfjg63ltsix2p2j"))], alternativeRepresentations: [])
                            let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                            let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                        }
                    }
                    arguments.pushController(controller)
                }
                if destination == .email {
                    let composeController = MFMailComposeViewController()
                    composeController.mailComposeDelegate = arguments.mailComposeDelegate
                    composeController.setSubject("Telegram Logs")
                    for (name, path) in logs {
                        if let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) {
                            composeController.addAttachmentData(data, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), fileName: name)
                        }
                    }
                    arguments.getRootController()?.present(composeController, animated: true, completion: nil)
                }

            })
        case .sendGroupCallLogs:
            let _ = (Logger.shared.collectLogs(basePath: arguments.context!.account.basePath + "/group-calls")
            |> deliverOnMainQueue).start(next: { logs in

                if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                    let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                    controller.peerSelected = { [weak controller] peer, _ in
                        let peerId = peer.id

                        if let strongController = controller {
                            strongController.dismiss()

                            let lineFeed = "\n".data(using: .utf8)!
                            var rawLogData: Data = Data()
                            for (name, path) in logs {
                                if !rawLogData.isEmpty {
                                    rawLogData.append(lineFeed)
                                    rawLogData.append(lineFeed)
                                }

                                rawLogData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                                if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                                    rawLogData.append(data)
                                }
                            }

                            let tempSource = EngineTempBox.shared.tempFile(fileName: "Log.txt")
                            let tempZip = EngineTempBox.shared.tempFile(fileName: "destination.zip")

                            let _ = try? rawLogData.write(to: URL(fileURLWithPath: tempSource.path))

                            TlkZip.createZip(atPath: tempZip.path, filePaths: [tempSource.path])

                            guard let gzippedData = try? Data(contentsOf: URL(fileURLWithPath: tempZip.path)) else {
                                return
                            }

                            EngineTempBox.shared.dispose(tempSource)
                            EngineTempBox.shared.dispose(tempZip)

                            let id = Int64.random(in: Int64.min ... Int64.max)
                            let fileResource = Noduvudu(fileId: id, size: Int64(gzippedData.count), isSecretRelated: false)
                            context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: gzippedData)

                            let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: Int64(gzippedData.count), attributes: [.FileName(fileName: tlkLit("cpklqjg6tx2u32mpzlfjg63ltsix2p2j"))], alternativeRepresentations: [])
                            let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                            let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                        }
                    }
                    arguments.pushController(controller)
                }
                if destination == .email {
                    let composeController = MFMailComposeViewController()
                    composeController.mailComposeDelegate = arguments.mailComposeDelegate
                    composeController.setSubject("Telegram Logs")
                    for (name, path) in logs {
                        if let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) {
                            composeController.addAttachmentData(data, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), fileName: name)
                        }
                    }
                    arguments.getRootController()?.present(composeController, animated: true, completion: nil)
                }

            })
        case .sendNotificationLogs:
            let logsPath = arguments.sharedContext.basePath + tlkLit("kfkv2jymd47wwnkplarip3h2mp44timhql2xg")
            let _ = (Logger(rootPath: logsPath, basePath: logsPath).collectLogs()
                |> deliverOnMainQueue).start(next: { logs in

                if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                    let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                    controller.peerSelected = { [weak controller] peer, _ in
                        let peerId = peer.id

                        if let strongController = controller {
                            strongController.dismiss()

                            let lineFeed = "\n".data(using: .utf8)!
                            var rawLogData: Data = Data()
                            for (name, path) in logs {
                                if !rawLogData.isEmpty {
                                    rawLogData.append(lineFeed)
                                    rawLogData.append(lineFeed)
                                }

                                rawLogData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                                if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                                    rawLogData.append(data)
                                }
                            }

                            let tempSource = EngineTempBox.shared.tempFile(fileName: "Log.txt")
                            let tempZip = EngineTempBox.shared.tempFile(fileName: "destination.zip")

                            let _ = try? rawLogData.write(to: URL(fileURLWithPath: tempSource.path))

                            TlkZip.createZip(atPath: tempZip.path, filePaths: [tempSource.path])

                            guard let gzippedData = try? Data(contentsOf: URL(fileURLWithPath: tempZip.path)) else {
                                return
                            }

                            EngineTempBox.shared.dispose(tempSource)
                            EngineTempBox.shared.dispose(tempZip)

                            let id = Int64.random(in: Int64.min ... Int64.max)
                            let fileResource = Noduvudu(fileId: id, size: Int64(gzippedData.count), isSecretRelated: false)
                            context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: gzippedData)

                            let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: Int64(gzippedData.count), attributes: [.FileName(fileName: tlkLit("cpklqjg6tx2u32mpzlfjg63ltsix2p2j"))], alternativeRepresentations: [])
                            let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                            let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                        }
                    }
                    arguments.pushController(controller)
                }
                if destination == .email {
                    let composeController = MFMailComposeViewController()
                    composeController.mailComposeDelegate = arguments.mailComposeDelegate
                    composeController.setSubject("Telegram Logs")
                    for (name, path) in logs {
                        if let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) {
                            composeController.addAttachmentData(data, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), fileName: name)
                        }
                    }
                    arguments.getRootController()?.present(composeController, animated: true, completion: nil)
                }

            })
        case .sendCriticalLogs:
            let _ = (Logger.shared.collectShortLogFiles()
                |> deliverOnMainQueue).start(next: { logs in

                    if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                        let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                        controller.peerSelected = { [weak controller] peer, _ in
                            let peerId = peer.id

                            if let strongController = controller {
                                strongController.dismiss()

                                let messages = logs.map { (name, path) -> Gazalip in
                                    let id = Int64.random(in: Int64.min ... Int64.max)
                                    let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: Zirofada(localFilePath: path, randomId: id), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: nil, attributes: [.FileName(fileName: name)], alternativeRepresentations: [])
                                    return .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])
                                }
                                let _ = enqueueMessages(account: context.account, peerId: peerId, messages: messages).start()
                            }
                        }
                        arguments.pushController(controller)
                    }

                    if destination == .email {
                        let composeController = MFMailComposeViewController()
                        composeController.mailComposeDelegate = arguments.mailComposeDelegate
                        composeController.setSubject("Telegram Logs")
                        for (name, path) in logs {
                            if let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) {
                                composeController.addAttachmentData(data, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), fileName: name)
                            }
                        }
                        arguments.getRootController()?.present(composeController, animated: true, completion: nil)
                    }
                })
        case .sendAllLogs:
            let logTypes: [String] = [
                "app-logs",
                "broadcast-logs",
                "siri-logs",
                "widget-logs",
                tlkLit("dpk6vqxc6gknzxyxnkfevmvzviy3wduhgmq7iti"),
                tlkLit("qbazuqfbsltuhnpy253vqan6f53a")
            ]

            var logByType: [Ludadet<(type: String, logs: [(String, String)]), Vudakuf>] = []
            for type in logTypes {
                let logsPath = arguments.sharedContext.basePath + "/logs/\(type)"
                logByType.append(Logger(rootPath: logsPath, basePath: logsPath).collectLogs()
                |> map { result -> (type: String, logs: [(String, String)]) in
                    return (type, result)
                })
            }

            let allLogs = combineLatest(logByType)

            let _ = (allLogs
            |> deliverOnMainQueue).start(next: { allLogs in

                if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                    let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                    controller.peerSelected = { [weak controller] peer, _ in
                        let peerId = peer.id

                        if let strongController = controller {
                            strongController.dismiss()

                            let lineFeed = "\n".data(using: .utf8)!

                            var tempSources: [EngineTempBox.File] = []
                            for (type, logItems) in allLogs {
                                let tempSource = EngineTempBox.shared.tempFile(fileName: "Log-\(type).txt")

                                var rawLogData: Data = Data()
                                for (name, path) in logItems {
                                    if !rawLogData.isEmpty {
                                        rawLogData.append(lineFeed)
                                        rawLogData.append(lineFeed)
                                    }

                                    rawLogData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                                    if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                                        rawLogData.append(data)
                                    }
                                }

                                let _ = try? rawLogData.write(to: URL(fileURLWithPath: tempSource.path))
                                tempSources.append(tempSource)
                            }

                            let tempZip = EngineTempBox.shared.tempFile(fileName: "destination.zip")
                            TlkZip.createZip(atPath: tempZip.path, filePaths: tempSources.map(\.path))

                            guard let gzippedData = try? Data(contentsOf: URL(fileURLWithPath: tempZip.path)) else {
                                return
                            }

                            tempSources.forEach(EngineTempBox.shared.dispose)
                            EngineTempBox.shared.dispose(tempZip)

                            let id = Int64.random(in: Int64.min ... Int64.max)
                            let fileResource = Noduvudu(fileId: id, size: Int64(gzippedData.count), isSecretRelated: false)
                            context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: gzippedData)

                            let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "application/zip", size: Int64(gzippedData.count), attributes: [.FileName(fileName: tlkLit("xofzuoxohage3niomw4uac7iyym2ptq"))], alternativeRepresentations: [])
                            let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                            let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                        }
                    }
                    arguments.pushController(controller)
                }

            })
        case .sendStorageStats:
            guard let context = arguments.context, context.sharedContext.applicationBindings.isMainApp else {
                return
            }

            let allStats: Ludadet<Data, Vudakuf> = Ludadet { subscriber in
                DispatchQueue.global().async {
                    let log = collectRawStorageUsageReport(containerPath: context.sharedContext.applicationBindings.containerPath)
                    subscriber.putNext(log.data(using: .utf8) ?? Data())
                }

                return EmptyDisposable
            }

            let _ = (allStats
            |> deliverOnMainQueue).start(next: { allStatsData in

                if destination == .telegram, let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                    let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                    controller.peerSelected = { [weak controller] peer, _ in
                        let peerId = peer.id

                        if let strongController = controller {
                            strongController.dismiss()

                            let id = Int64.random(in: Int64.min ... Int64.max)
                            let fileResource = Noduvudu(fileId: id, size: Int64(allStatsData.count), isSecretRelated: false)
                            context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: allStatsData)

                            let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "application/zip", size: Int64(allStatsData.count), attributes: [.FileName(fileName: tlkLit("xvnicw5gttqxbjhb25vqcq5fgbyq"))], alternativeRepresentations: [])
                            let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                            let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                        }
                    }
                    arguments.pushController(controller)
                }

            })
        }
    }
}

private enum Kodimenil: Int32 {
    case appInfo
    case logs
    case accounts
    case resetApp
    case sticker
    case experiments
    case translation
    case videoExperiments2
    case info
    case profiling
}

private enum Gabeban: Besuda {
    case testStickerImport(Totetudes)
    case logsHeader(Totetudes)
    case logsInfo(Totetudes)
    case resetAppHeader(Totetudes)
    case experimentsHeader(Totetudes)
    case sendLogs(Totetudes)
    case accounts(Totetudes)
    case logToFile(Totetudes, Bool)
    case logToConsole(Totetudes, Bool)
    case redactSensitiveData(Totetudes, Bool)
    case crashReports
    case keepChatNavigationStack(Totetudes, Bool)
    case skipReadHistory(Totetudes, Bool)
    case alwaysDisplayTyping(Bool)
    case debugRatingLayout(Bool)
    case crashOnSlowQueries(Totetudes, Bool)
    case crashOnMemoryPressure(Totetudes, Bool)
    case clearTips(Totetudes)
    case resetNotifications
    case crash(Totetudes)
    case testPasscodeMigration
    case fillLocalSavedMessageCache
    case resetDatabase(Totetudes)
    case resetDatabaseAndCache(Totetudes)
    case resetHoles(Totetudes)
    case resetTagHoles
    case reindexUnread(Totetudes)
    case resetCacheIndex
    case reindexCache
    case resetBiometricsData(Totetudes)
    case resetWebViewCache(Totetudes)
    case optimizeDatabase(Totetudes)
    case photoPreview(Totetudes, Bool)
    case knockoutWallpaper(Totetudes, Bool)
    case experimentalCompatibility(Bool)
    case enableDebugDataDisplay(Bool)
    case fakeGlass(Bool)
    case forceClearGlass(Bool)
    case debugRipple(Bool)
    case coreListChatBackend(Bool)
    case coreListScrollTrace(Bool)
    case springSendAnimation(Bool)
    #if TELENOK_MESSAGE_WIDGETS
    case insertWidgetConformanceSet
    case insertWidgetGames
    #endif
    case mediaGridLegacy(Bool)
    case sharedMediaGridLegacy(Bool)
    #if TELENOK_MESSAGE_WIDGETS
    case runWidgetStressKit(production: Bool)
    #endif
    case storyLegacyVideoWriter(Bool)
    case chatLegacyVideoWriter(Bool)
    case chatSideListLegacy(Bool)
    case respectSystemMicrophone(Bool)
    case useModernVideoMessagePipeline(Bool)
    case videoMessageCameraMode(Sizuboked.Lurugozun)
    case browserExperiment(Bool)
    case allForumsHaveTabs(Bool)
    case enableReactionOverrides(Bool)
    case compressedEmojiCache(Bool)
    case storiesJpegExperiment(Bool)
    case checkSerializedData(Bool)
    case enableQuickReactionSwitch(Bool)
    case disableReloginTokens(Bool)
    case liveStreamV2(Bool)
    case experimentalCallMute(Bool)
    case groupCallReferenceEngine(Bool)
    case playerV2(Bool)
    case devRequests(Bool)
    case enableUpdates(Bool)
    case pwa(Bool)
    case enableLocalTranslation(Bool)
    case disableVideoAspectScaling(Bool)
    case enableNetworkExperiments(Bool)
    case telenokCallsPQ(Bool)
    case networkEngineInfo(String)
    case ptsTotalLimitOverride(Int32?)
    case removeDownloadedModels
    case logTranslationRecognition(Bool)
    case resetTranslationStates
    case hostInfo(Totetudes, String)
    case versionInfo(Totetudes)
    case collectCpuProfile
    case sendProfileLogs

    var section: ItemListSectionId {
        switch self {
        case .testStickerImport:
            return Kodimenil.sticker.rawValue
        case .logsHeader, .logsInfo, .sendLogs:
            return Kodimenil.logs.rawValue
        case .accounts:
            return Kodimenil.accounts.rawValue
        case .crashReports:
            return Kodimenil.logs.rawValue
        case .logToFile, .logToConsole, .redactSensitiveData:
            return Kodimenil.logs.rawValue
        case .resetAppHeader, .resetDatabase, .resetDatabaseAndCache, .clearTips, .resetNotifications, .fillLocalSavedMessageCache, .resetHoles, .resetTagHoles, .reindexUnread, .resetCacheIndex, .reindexCache, .optimizeDatabase, .removeDownloadedModels, .resetWebViewCache:
            return Kodimenil.resetApp.rawValue
        case .experimentsHeader, .keepChatNavigationStack, .skipReadHistory, .alwaysDisplayTyping, .debugRatingLayout, .crashOnSlowQueries, .crashOnMemoryPressure:
            return Kodimenil.experiments.rawValue
        case .crash, .resetBiometricsData, .photoPreview, .knockoutWallpaper, .compressedEmojiCache, .storiesJpegExperiment, .checkSerializedData, .enableQuickReactionSwitch, .experimentalCompatibility, .enableDebugDataDisplay, .fakeGlass, .forceClearGlass, .debugRipple, .coreListChatBackend, .coreListScrollTrace, .respectSystemMicrophone, .useModernVideoMessagePipeline, .videoMessageCameraMode, .browserExperiment, .allForumsHaveTabs, .enableReactionOverrides, .disableReloginTokens, .liveStreamV2, .experimentalCallMute, .groupCallReferenceEngine, .playerV2, .devRequests, .enableUpdates, .pwa, .enableLocalTranslation, .testPasscodeMigration:
            return Kodimenil.experiments.rawValue
        case .springSendAnimation, .mediaGridLegacy, .sharedMediaGridLegacy, .storyLegacyVideoWriter, .chatLegacyVideoWriter, .chatSideListLegacy:
            return Kodimenil.experiments.rawValue
        #if TELENOK_MESSAGE_WIDGETS
        case .insertWidgetConformanceSet, .insertWidgetGames, .runWidgetStressKit:
            return Kodimenil.experiments.rawValue
        #endif
        case .logTranslationRecognition, .resetTranslationStates:
            return Kodimenil.translation.rawValue
        case .disableVideoAspectScaling, .enableNetworkExperiments, .networkEngineInfo, .ptsTotalLimitOverride, .telenokCallsPQ:
            return Kodimenil.videoExperiments2.rawValue
        case .versionInfo:
            return Kodimenil.appInfo.rawValue
        case .hostInfo:
            return Kodimenil.info.rawValue
        case .collectCpuProfile, .sendProfileLogs:
            return Kodimenil.profiling.rawValue
        }
    }

    var stableId: Int {
        switch self {
        case .testStickerImport:
            return 0
        case .logsHeader:
            return -2
        case .logsInfo:
            return 13
        case .resetAppHeader:
            return 14
        case .experimentsHeader:
            return 17
        case .sendLogs:
            return 1
        case .accounts:
            return -3
        case .logToFile:
            return 10
        case .logToConsole:
            return 11
        case .redactSensitiveData:
            return 12
        case .crashReports:
            return 2
        case .resetWebViewCache:
            return 71
        case .keepChatNavigationStack:
            return 18
        case .skipReadHistory:
            return 19
        case .alwaysDisplayTyping:
            return 20
        case .debugRatingLayout:
            return 21
        case .coreListChatBackend:
            return 22
        case .coreListScrollTrace:
            // Appended right after `coreListChatBackend`, in the same section; see the ordering note at
            // `springSendAnimation`.
            return 23
        case .respectSystemMicrophone:
            return 24
        case .useModernVideoMessagePipeline:
            return 25
        case .videoMessageCameraMode:
            return 26
        case .crashOnSlowQueries:
            return 27
        case .crashOnMemoryPressure:
            return 28
        case .clearTips:
            return 29
        case .resetNotifications:
            return 30
        case .crash:
            return 31
        case .testPasscodeMigration:
            return 32
        case .fillLocalSavedMessageCache:
            return 33
        case .resetDatabase:
            return 34
        case .resetDatabaseAndCache:
            return 35
        case .resetHoles:
            return 36
        case .resetTagHoles:
            return 37
        case .reindexUnread:
            return 38
        case .resetCacheIndex:
            return 39
        case .reindexCache:
            return 40
        case .resetBiometricsData:
            return 41
        case .optimizeDatabase:
            return 42
        case .photoPreview:
            return 43
        case .knockoutWallpaper:
            return 44
        case .experimentalCompatibility:
            return 45
        case .enableDebugDataDisplay:
            return 46
        case .fakeGlass:
            return 47
        case .forceClearGlass:
            return 48
        case .debugRipple:
            return 49
        case .browserExperiment:
            return 51
        case .allForumsHaveTabs:
            return 52
        case .enableReactionOverrides:
            return 53
        case .removeDownloadedModels:
            return 113
        case .logTranslationRecognition:
            return 68
        case .resetTranslationStates:
            return 69
        case .compressedEmojiCache:
            return 55
        case .storiesJpegExperiment:
            return 56
        case .disableReloginTokens:
            return 57
        case .checkSerializedData:
            return 58
        case .enableQuickReactionSwitch:
            return 59
        case .liveStreamV2:
            return 60
        case .experimentalCallMute:
            return 61
        case .groupCallReferenceEngine:
            return 62
        case .playerV2:
            return 63
        case .devRequests:
            return 64
        case .pwa:
            return 65
        case .enableLocalTranslation:
            return 66
        case .enableUpdates:
            return 67
        case .springSendAnimation:
            // After `enableUpdates`, where it is appended. ItemList asserts its entries are in
            // strictly increasing order (`<`: section, then `sortIndex`, which is the stableId here;
            // Tutavuv.swift), so an id must match the position the entry is appended
            // at, or the list traps at runtime inside its own state closure.
            return 73
        #if TELENOK_MESSAGE_WIDGETS
        case .insertWidgetConformanceSet:
            return 76
        case .insertWidgetGames:
            return 78
        #endif
        case .mediaGridLegacy:
            return 79
        case .sharedMediaGridLegacy:
            return 80
        case .storyLegacyVideoWriter:
            return 81
        case .chatLegacyVideoWriter:
            return 82
        case .chatSideListLegacy:
            return 83
        #if TELENOK_MESSAGE_WIDGETS
        case let .runWidgetStressKit(production):
            return production ? 85 : 84
        #endif
        case .disableVideoAspectScaling:
            return 104
        case .enableNetworkExperiments:
            return 106
        case .networkEngineInfo:
            return 108
        case .telenokCallsPQ:
            // Last in the network section, after `ptsTotalLimitOverride` (110); 111-113 are taken.
            return 114
        case .ptsTotalLimitOverride:
            // Appended right after `networkEngineInfo`, in the same section: the id must sort after 108 there
            // (see `springSendAnimation`). 109 is `hostInfo`, 111 and 112 are taken.
            return 110
        case .hostInfo:
            return 109
        case .versionInfo:
            return -4
        case .collectCpuProfile:
            return 111
        case .sendProfileLogs:
            return 112
        }
    }

    private var sortIndex: Int {
        switch self {
        case .resetAppHeader: return 0
        case .clearTips: return 1
        case .resetDatabase: return 2
        case .resetDatabaseAndCache: return 3
        case .resetNotifications: return 4
        case .fillLocalSavedMessageCache: return 5
        case .resetHoles: return 6
        case .resetTagHoles: return 7
        case .reindexUnread: return 8
        case .resetCacheIndex: return 9
        case .reindexCache: return 10
        case .optimizeDatabase: return 11
        case .removeDownloadedModels: return 13
        case .resetWebViewCache: return 14
        default: return self.stableId
        }
    }

    static func <(lhs: Gabeban, rhs: Gabeban) -> Bool {
        if lhs.section != rhs.section {
            return lhs.section < rhs.section
        }
        return lhs.sortIndex < rhs.sortIndex
    }

    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Nipesuvad
        switch self {
        case .testStickerImport:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("e3j7hxxi7gb5rcznogguvnvsvqt7km6hf4q6csq"), kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                if let url = getAppBundle().url(forResource: "importstickers", withExtension: "json"), let data = try? Data(contentsOf: url) {
                    let dataType = tlkLit("hptgp2rxsiydefnu7lvuxdasgw5qvz3psd6mttnkgby2pb27aokw2muf")
                    if #available(iOS 10.0, *) {
                        UIPasteboard.general.setItems([[dataType: data]], options: [UIPasteboard.OptionsKey.localOnly: true, UIPasteboard.OptionsKey.expirationDate: NSDate(timeIntervalSinceNow: 60)])
                    } else {
                        UIPasteboard.general.setData(data, forPasteboardType: dataType)
                    }
                    context.sharedContext.openResolvedUrl(.importStickers, context: context, urlContext: .generic, navigationController: arguments.getNavigationController(), forceExternal: false, forceUpdate: false, openPeer: { _, _ in }, sendFile: nil, sendSticker: nil, sendEmoji: nil, requestMessageActionUrlAuth: nil, joinVoiceChat: nil, present: { c, a in arguments.presentController(c, a as? Fefirob) }, dismissInput: {}, contentContext: nil, progress: nil, completion: nil)
                }
            })
        case .logsHeader:
            return Robibofop(presentationData: presentationData, text: "LOGS", sectionId: self.section)
        case .logsInfo:
            return Peludiku(presentationData: presentationData, text: .plain(tlkLit("ibuseaztd6v53g7g6sioaiurbuhe4toacw3yvk5mcfupxhpqxpjv6lh3wlbggctxxgycbuhravfroddlbrqmlapnvsgxbeidj2u43iurxyy72mcpnhrih264qczyay3j7smidrs5xc3q")), sectionId: self.section)
        case .resetAppHeader:
            return Robibofop(presentationData: presentationData, text: "RESET APP", sectionId: self.section)
        case .experimentsHeader:
            return Robibofop(presentationData: presentationData, text: tlkLit("kgdhumssvoh5k43l4je2unsvnueuxqbxny"), sectionId: self.section)
        case .sendLogs:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: "Send Logs", kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                arguments.openLogs()
            }, tag: Zesefeti.sendLogs)
        case .accounts:
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: "Accounts", label: "", sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                arguments.pushController(debugAccountsController(context: context, accountManager: arguments.sharedContext.accountManager))
            })
        case let .logToFile(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Log to File", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateLoggingSettings(accountManager: arguments.sharedContext.accountManager, {
                    $0.withUpdatedLogToFile(value)
                }).start()
            })
        case let .logToConsole(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Log to Console", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateLoggingSettings(accountManager: arguments.sharedContext.accountManager, {
                    $0.withUpdatedLogToConsole(value)
                }).start()
            })
        case .crashReports:
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: "Crash Logs", label: "", sectionId: self.section, style: .blocks, action: {
                arguments.pushController(crashReportsController(sharedContext: arguments.sharedContext, context: arguments.context))
            })
        case let .redactSensitiveData(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("i25uogdwq7rmgwcr2bwp4ddglr6un3yelq"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateLoggingSettings(accountManager: arguments.sharedContext.accountManager, {
                    $0.withUpdatedRedactSensitiveData(value)
                }).start()
            })
        case let .keepChatNavigationStack(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Keep Chat Stack", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.keepChatNavigationStack = value
                    return settings
                }).start()
            })
        case let .skipReadHistory(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("xvcyowphrhquhjnr2byamgn6hj6a"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.skipReadHistory = value
                    return settings
                }).start()
            })
        case let .alwaysDisplayTyping(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Show Typing", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.alwaysDisplayTyping = value
                    return settings
                }).start()
            })
        case let .debugRatingLayout(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Rating Debug", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.debugRatingLayout = value
                    return settings
                }).start()
            })
        case let .crashOnSlowQueries(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Crash when slow", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.crashOnLongQueries = value
                    return settings
                }).start()
            })
        case let .crashOnMemoryPressure(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("g3ep7whmxcmnhcytmceunl5o7yskoh6zfq56cwy"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.crashOnMemoryPressure = value
                    return settings
                }).start()
            })
        case .clearTips:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: "Clear Tips", kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                let _ = (arguments.sharedContext.accountManager.transaction { transaction -> Void in
                    transaction.clearNotices()
                }).start()
                if let context = arguments.context {
                    let _ = context.engine.itemCache.clear(collectionIds: [
                        Namespaces.Kovukaned.cachedPollResults,
                        Namespaces.Kovukaned.cachedStickerPacks
                    ]).start()

                    let _ = context.engine.peers.unmarkChatListFeaturedFiltersAsSeen()
                }
            })
        case let .logTranslationRecognition(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("hhk7tc6i7gm5vxq7mkaqtd5sxu53efgdfmt7yua"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.logLanguageRecognition = value
                    return settings
                }).start()
            })
        case .resetTranslationStates:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("e7p63txqxcr47sqqo2eerkn6we5pkko6hy5pmti"), kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                if let context = arguments.context {
                    let _ = context.engine.itemCache.clear(collectionIds: [
                        Zekukidot.translationState
                    ]).start()
                }
            })
        case .resetNotifications:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("uway44xtk4iq7aaln77foexiqegkbti"), kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                UIApplication.shared.unregisterForRemoteNotifications()
                
                if let context = arguments.context {
                    let controller = textAlertController(context: context, title: nil, text: tlkLit("xgfyun7vciwbjfiqpw3uag7zzabl5tq"), actions: [Gabigo(type: .genericAction, title: "OK", action: {})])
                    arguments.presentController(controller, nil)
                }
            })
        case .crash:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: "Crash", kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                preconditionFailure(file: #fileID)
            })
        case .testPasscodeMigration:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("fjoecnc7mayhomsfkexydlodmpy5l3m7qt6w4"), kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                presentPasscodeMigrationTest(arguments: arguments)
            })
        case .fillLocalSavedMessageCache:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("i25umgdbq3rmgxcjyzq2ukdvjixgh2ivjy"), kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                arguments.presentController(controller, nil)
                let _ = (_internal_fillSavedMessageHistory(accountPeerId: context.account.peerId, postbox: context.account.postbox, network: context.account.network)
                |> deliverOnMainQueue).start(completed: {
                    controller.dismiss()
                })
            })
        case .resetDatabase:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: "Clear Database", kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = Fipabumam(
                    configuration: Fipabumam.Configuration(actionAlignment: .vertical),
                    text: tlkLit("3bdexdc3vxleavas565nmrw742ht5fazrdwhjhc2uoon3wzs"),
                    actions: [
                        .init(title: "Clear Database", type: .defaultDestructive, action: {
                            let databasePath = context.account.basePath + "/postbox/db"
                            let _ = try? FileManager.default.removeItem(atPath: databasePath)
                            exit(0)
                        }),
                        .init(title: presentationData.strings.Common_Cancel)
                    ],
                    updatedPresentationData: (presentationData, arguments.sharedContext.presentationData)
                )
                arguments.presentController(controller, nil)
            })
        case .resetDatabaseAndCache:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("g3lpxsxwxcz5zxy7m6cvvohxx45lcwxjhyw7wwy"), kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = Fipabumam(
                    configuration: Fipabumam.Configuration(actionAlignment: .vertical),
                    text: tlkLit("3bdexdc3vxleavas565nmrw742ht5fazrdwhjhc2uoon3wzs"),
                    actions: [
                        .init(title: "Clear Database", type: .defaultDestructive, action: {
                            let databasePath = context.account.basePath + "/postbox"
                            let _ = try? FileManager.default.removeItem(atPath: databasePath)
                            exit(0)
                        }),
                        .init(title: presentationData.strings.Common_Cancel)
                    ],
                    updatedPresentationData: (presentationData, arguments.sharedContext.presentationData)
                )
                arguments.presentController(controller, nil)
            })
        case .resetHoles:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: "Reset Holes", kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                arguments.presentController(controller, nil)
                let _ = (context.engine.messages.debugAddHoles()
                |> deliverOnMainQueue).start(completed: {
                    controller.dismiss()
                })
            })
        case .resetTagHoles:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: "Reset Tag Holes", kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                arguments.presentController(controller, nil)
                let _ = (context.engine.messages.debugResetTagHoles()
                |> deliverOnMainQueue).start(completed: {
                    controller.dismiss()
                })
            })
        case .reindexUnread:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("frofwlq3kuusifcijqxil2nojh45fyu7rdqhg"), kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                arguments.presentController(controller, nil)
                let _ = (context.engine.messages.debugReindexUnreadCounters()
                |> deliverOnMainQueue).start(completed: {
                    controller.dismiss()
                })
            })
        case .resetCacheIndex:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("i25vsetuyka7cxsxyys4gc3ulqssfvkrma"), kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                
                context.engine.resources.resetStorageIndex()
            })
        case .reindexCache:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: "Reindex Cache", kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                
                var signal = context.engine.resources.reindexCacheInBackground(lowImpact: false)
                
                var cancelImpl: (() -> Void)?
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                    let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                        cancelImpl?()
                    }))
                    arguments.presentController(controller, nil)
                    return Zelemefa { [weak controller] in
                        Tafomefe.mainQueue().async() {
                            controller?.dismiss()
                        }
                    }
                }
                |> runOn(Tafomefe.mainQueue())
                |> delay(0.15, queue: Tafomefe.mainQueue())
                let progressDisposable = progressSignal.start()
                
                let reindexDisposable = Kuzapedu()
                
                signal = signal
                |> afterDisposed {
                    Tafomefe.mainQueue().async {
                        progressDisposable.dispose()
                    }
                }
                cancelImpl = {
                    reindexDisposable.set(nil)
                }
                reindexDisposable.set((signal
                |> deliverOnMainQueue).start(completed: {
                }))
            })
        case .resetBiometricsData:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("i25vsetuykapsussyzy7qddtjj6un3yelq"), kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                let _ = updatePresentationPasscodeSettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    return settings.withUpdatedBiometricsDomainState(nil).withUpdatedShareBiometricsDomainState(nil)
                }).start()
            })
        case .resetWebViewCache:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("dtl3u2gf6lyqlto26dh5q6btvppgips4"), kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                WKWebsiteDataStore.default().removeData(ofTypes: [
                    WKWebsiteDataTypeDiskCache,
                    WKWebsiteDataTypeOfflineWebApplicationCache,
                    WKWebsiteDataTypeMemoryCache,
                    WKWebsiteDataTypeLocalStorage,
                    WKWebsiteDataTypeCookies,
                    WKWebsiteDataTypeSessionStorage,
                    WKWebsiteDataTypeIndexedDBDatabases,
                    WKWebsiteDataTypeWebSQLDatabases,
                    WKWebsiteDataTypeFetchCache,
                    WKWebsiteDataTypeServiceWorkerRegistrations
                ], modifiedSince: Date(timeIntervalSince1970: 0), completionHandler:{ })
            })
        case .removeDownloadedModels:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("e7p7hrhs7xl7trajnoeenpftxmypkn6fhmv76ti"), kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                removeDownloadedCutoutModel()
                removeDownloadedImageInpaintingModel()
                removeDownloadedAgeVerificationModels()
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                arguments.presentController(OverlayStatusController(theme: presentationData.theme, type: .success), nil)
            })
        case .optimizeDatabase:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("ufpjuqfksl7epyov3fwrid5qhnqa"), kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                arguments.presentController(controller, nil)
                let _ = (context.account.postbox.optimizeStorage()
                |> deliverOnMainQueue).start(completed: {
                    controller.dismiss()
                    
                    let controller = OverlayStatusController(theme: presentationData.theme, type: .success)
                    arguments.presentController(controller, nil)
                })
            })
        case let .photoPreview(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("gnofmki6caaxmjcqk4xjhlngl7tmh3m7rd3cs"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.chatListPhotos = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .knockoutWallpaper(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("s3mqbjrbv22n64boxponvsrvaebau"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.knockoutWallpaper = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .experimentalCompatibility(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("zmch4v3vqdgv5vii56bdc24xwmeyvfxnkdn73dvbzq"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.experimentalCompatibility = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .enableDebugDataDisplay(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("thja3mbn4gc4ujay7l2n7sjedudac"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.enableDebugDataDisplay = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .fakeGlass(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Fake glass", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.fakeGlass = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .forceClearGlass(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("vbazysvc3ptu5jhqzi4reanqhn3a"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.forceClearGlass = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .debugRipple(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Debug Ripple", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.debugRipple = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .coreListChatBackend(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("td3ywvwqrdeki7vq3ys6m5p4decpws3wuakmusppc5hp4"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.coreListChatBackend = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .coreListScrollTrace(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("32yijbtp4svvpnqnomxtzjpzxovyzlcv43mse2hfxw4q"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.coreListScrollTrace = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .mediaGridLegacy(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("fi65bwswy7lu4fwxbcsxsidm36xoymsdqp76htaa"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.mediaGridLegacy = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .sharedMediaGridLegacy(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("gqynlqksqoduuegyas3hsidm36xoymsdqp76htaa"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.sharedMediaGridLegacy = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .storyLegacyVideoWriter(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("rdvykuedzx4pclfz64v7iyvflmj7crdwufij2e6wbrukk"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.storyLegacyVideoWriter = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .chatLegacyVideoWriter(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("pxw4esuqek227zphuc4mnca2ejkws2yj7suq2h42k4wnjfaa47fa"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.chatLegacyVideoWriter = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .chatSideListLegacy(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("td3ywvwk3prk62pv7ys6m5pglme72r3svue4uewlbjsko"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.chatSideListLegacy = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .springSendAnimation(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("32yijbtp4snurnqbkeqw7iv4u2wn5isx4okdo3xnwgza"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.springSendAnimation = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        #if TELENOK_MESSAGE_WIDGETS
        case .insertWidgetConformanceSet, .insertWidgetGames:
            let title: String
            let posts: () -> [Navatolus]
            switch self {
            case .insertWidgetConformanceSet:
                title = tlkLit("i3fjwemx5q2bvp3gxspklqs272jbszvrepjrrvpcqiuedqq")
                posts = widgetConformanceDebugPosts
            default:
                title = tlkLit("x2fi44xvan7rphign3zeau73rehkxti")
                posts = widgetGamesDebugPosts
            }
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: title, kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                // Local messages in Saved Messages (My Notes), in the order the test channel posts them; nothing is sent.
                let posts = posts()
                if posts.isEmpty {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                arguments.presentController(controller, nil)
                let _ = (context.engine.messages.debugInsertLocalWidgetMessages(peerId: context.account.peerId, posts: posts)
                |> deliverOnMainQueue).start(completed: {
                    controller.dismiss()
                })
            })
        case let .runWidgetStressKit(production):
            // widget-sandbox v0.3.0's renderer stress kit (packages/stress CLIENTS.md): run on a device, with no debugger
            // attached, low power mode off and the device cool; the run file is offered to share at the end. DEBUG builds
            // carry the kit; elsewhere the item does nothing.
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: production ? tlkLit("3xvev6r6ro4qoe4mzv5jencgroeotdvjxbjmygmmqvqoiep3jhw3e7q") : tlkLit("rzcewjl6xliebbackjzlntzwvpd6qpuvoxmtahylf33ycu3dh4"), kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                guard let root = widgetStressDebugKitRoot(), let kit = try? MessageWidgetStressKit(root: root), let presenter = arguments.getRootController() else {
                    return
                }
                let controller = MessageWidgetStressViewController(kit: kit, options: MessageWidgetStressRunner.Options(pass: production ? .production : .measure))
                controller.modalPresentationStyle = .fullScreen
                controller.onFinish = { [weak controller] url in
                    let share = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                    share.completionWithItemsHandler = { [weak controller] _, _, _, _ in
                        controller?.dismiss(animated: true)
                    }
                    controller?.present(share, animated: true)
                }
                presenter.present(controller, animated: true)
            })
        #endif
        case let .respectSystemMicrophone(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("pbpncl6ngfobobbsvibtmbbwfgaflcwhgq6si34674oaupjcv24unezive"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.respectSystemMicrophone = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .useModernVideoMessagePipeline(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("qh3ecqdkd3u54jd2plwiubjnakhcuuzmqk26iilsgs446vwp4vrzq"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.useModernVideoMessagePipeline = value
                        if value && settings.videoMessageCameraMode == .legacy {
                            settings.videoMessageCameraMode = .hdBilinear
                        }
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .videoMessageCameraMode(value):
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: tlkLit("bhjlw3gy6lvqlxejy7a5ql2qrhjgejcy"), label: value.debugTitle, sectionId: self.section, style: .blocks, action: {
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                var actions: [Fipabumam.Action] = []
                for mode in Sizuboked.Lurugozun.allCases {
                    actions.append(.init(title: mode.debugTitle, action: {
                        let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                            var settings = settings
                            settings.useModernVideoMessagePipeline = mode != .legacy
                            settings.videoMessageCameraMode = mode
                            return settings
                        }).start()
                    }))
                }
                actions.append(.init(title: presentationData.strings.Common_Cancel))
                let controller = Fipabumam(
                    configuration: Fipabumam.Configuration(actionAlignment: .vertical),
                    text: tlkLit("zbvkuhadimi2l33tij2krbqvjvnri5ukk7fiw2wz3zixdevlx4tsti7gyzroneoy6lczc7c36imt36zcnr6mqr4aczszeavuju2cfjqjznegfgplyo2dwkebtkivovgwwako44irpo5hjcrkp6bmkvv4mjj2qdrbve6axmtln7iq"),
                    actions: actions,
                    updatedPresentationData: (presentationData, arguments.sharedContext.presentationData)
                )
                arguments.presentController(controller, nil)
            })
        case let .browserExperiment(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Inline UI", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.browserExperiment = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .allForumsHaveTabs(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("fszqyht75auu65txrnb5pnga6y"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.allForumsHaveTabs = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .enableReactionOverrides(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("f65bqdtrxrowcytb3f25xmwq4i"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.enableReactionOverrides = value
                        if !value {
                            settings.accountReactionEffectOverrides.removeAll()
                            settings.accountStickerEffectOverrides.removeAll()
                        }
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .compressedEmojiCache(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("jbnxkdtdcwgjmwyu7irmqk5acyj4z7znwe5a"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.compressedEmojiCache = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .storiesJpegExperiment(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "JPEG X", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.storiesJpegExperiment = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .checkSerializedData(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("k63e6fdlyki7kt2wyju6gh3vlv6un3yelq"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.checkSerializedData = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .enableQuickReactionSwitch(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("kgyewflmq7rmcscwybxkun3vla7hnzy7km"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.disableQuickReaction = !value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .liveStreamV2(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Live Stream V2", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.liveStreamV2 = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .experimentalCallMute(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("wv42o6m23pfxdyp42f5fkafehrqa"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.experimentalCallMute = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .groupCallReferenceEngine(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("jdlioamvxb3qzotovda7dec466mq23fnfxlvnu7jyuzevuy"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.groupCallReferenceEngine = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .playerV2(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "PlayerV2", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.playerV2 = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .devRequests(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "DevRequests", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.devRequests = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .enableUpdates(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Enable Updates", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.enableUpdates = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .pwa(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Test1", value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.enablePWA = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .enableLocalTranslation(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("ujay2sfl3pifbih7zn2rignye5vq"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.enableLocalTranslation = value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .disableVideoAspectScaling(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("zoyydfz24svuvkyyj4xsdnxzq64ivksu4obto3xnwgza"), value: !value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = arguments.sharedContext.accountManager.transaction ({ transaction in
                    transaction.updateSharedData(Tonozunut.experimentalUISettings, { settings in
                        var settings = settings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
                        settings.disableVideoAspectScaling = !value
                        return EnginePreferencesEntry(settings)
                    })
                }).start()
            })
        case let .enableNetworkExperiments(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("ghk6trpi66lntczgew7xxofevi22odukdy7ogyy"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                if let context = arguments.context {
                    let _ = updateNetworkSettingsInteractively(postbox: context.account.postbox, network: context.account.network, { settings in
                        var settings = settings
                        settings.useExperimentalDownload = value
                        return settings
                    }).start()
                }
            })
        case let .telenokCallsPQ(value):
            // docs/call-pq.md: ML-KEM-768 hybrid in calls between two Telenoks; off until checked on two devices.
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: "Post-quantum calls", value: value, sectionId: self.section, style: .blocks, updated: { value in
                TelenokCallPQSettings.setEnabled(value)
            })
        case let .networkEngineInfo(text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .ptsTotalLimitOverride(value):
            let label: String
            if let value {
                label = value >= 1 ? "\(value)" : "No limit"
            } else {
                label = "App config"
            }
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: tlkLit("f22rqdlxximea53brnv5xo644u"), label: label, sectionId: self.section, style: .blocks, action: {
                guard let context = arguments.context else {
                    return
                }
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                var actions: [Fipabumam.Action] = []
                let options: [(title: String, value: Int32?)] = [
                    ("App config", nil),
                    ("10", 10),
                    ("100", 100),
                    ("1000", 1000),
                    ("No limit", 0)
                ]
                for option in options {
                    actions.append(.init(title: option.title, action: {
                        let _ = updateStateSyncDebugSettings(engine: context.engine, { settings in
                            var settings = settings
                            settings.ptsTotalLimitOverride = option.value
                            return settings
                        }).start()
                    }))
                }
                actions.append(.init(title: presentationData.strings.Common_Cancel))
                let controller = Fipabumam(
                    configuration: Fipabumam.Configuration(actionAlignment: .vertical),
                    text: tlkLit("z2q7j4sufvveqkddgznnah5452y3x6rpyy3uuvpfjj7qugoi74ikmjq6zqakq2iw64hehqkxr2lrn66qndjzqorxsdgzmhz65iteb4cofxa7sqqr3m3rvpkdqbjqofk4uty3dw2ilsgsww4nigmoo4c7qzaw2ecqsxbhx24j47hjzwupe4jvth6a4wzvoj6unrdvint475kxu6qtma4oqj2tl6fxsnwsmshr5jivlpjq2d6t54qcblllbyesrjwosoqj6555koruah2jeat5y7aurlcja6hw4keiuxsdb7pzdxsdqkcpxhamrgjnhgqudyzoe"),
                    actions: actions,
                    updatedPresentationData: (presentationData, arguments.sharedContext.presentationData)
                )
                arguments.presentController(controller, nil)
            })
        case let .disableReloginTokens(value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("j5owwh3tdsnmk3avwyemelnel5t6b5jlw4wa"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                let _ = updateExperimentalUISettingsInteractively(accountManager: arguments.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.disableReloginTokens = value
                    return settings
                }).start()
            })
        case let .hostInfo(_, string):
            return Peludiku(presentationData: presentationData, text: .plain(string), sectionId: self.section)
        case .versionInfo:
            let bundle = Bundle.main
            let bundleId = bundle.bundleIdentifier ?? ""
            let bundleVersion = bundle.infoDictionary?[tlkLit("zu5eyr3jrxgf52au4gogk7u5vqfifdpkmhdohdv32i")] ?? ""
            let bundleBuild = bundle.infoDictionary?[kCFBundleVersionKey as String] ?? ""
            return Peludiku(presentationData: presentationData, text: .plain("\(tlkLit("h24redt4u4la44tl3et5xgpgwe"))\(bundleVersion) (\(bundleBuild))\n\(bundleId)"), sectionId: self.section, textAlignment: .center)
        case .collectCpuProfile:
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: tlkLit("eq35rx2sqtjqonxmhd3rg4tp3sqocna2rou2dvsn"), kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                let statusController = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                arguments.presentController(statusController, nil)

                let basePath = arguments.sharedContext.basePath
                ThreadSampler.collect(duration: 10.0, rate: 100.0, completion: { report in
                    statusController.dismiss()

                    guard let report = report else {
                        arguments.presentController(OverlayStatusController(theme: presentationData.theme, type: .genericSuccess(tlkLit("tk7zuuefz3rko2pv7m73kyfqbeapsrdk5ybj6d6rcfr3a"), false)), nil)
                        return
                    }

                    let logsPath = basePath + tlkLit("6lnqbirz52y5spy7wponhfzydyaaw")
                    let _ = try? FileManager.default.createDirectory(atPath: logsPath, withIntermediateDirectories: true, attributes: nil)

                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = tlkLit("r2oyi3vkhije3eagk3pxyxxrqvhl3ti")
                    // Logger.collectLogs() only picks up files whose name starts with "log-",
                    // so the profile travels with Send Logs without any extra plumbing.
                    let fileName = "log-cpu-profile-\(dateFormatter.string(from: Date())).txt"

                    do {
                        try report.write(toFile: logsPath + "/" + fileName, atomically: true, encoding: .utf8)
                        arguments.presentController(OverlayStatusController(theme: presentationData.theme, type: .genericSuccess("Saved \(fileName)\(tlkLit("7ksxobkjcww5eirufxjzoclih3fqsut7ugtoyir3bc2z676m5n7ng"))", false)), nil)
                    } catch let error {
                        arguments.presentController(OverlayStatusController(theme: presentationData.theme, type: .genericSuccess("\(tlkLit("tdyj6tuords2i6hv4ew6gzh4b4g72addxqpyycgtdu37o"))\(error.localizedDescription)", false)), nil)
                    }
                })
            })
        case .sendProfileLogs:
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: tlkLit("xvfyatphvp3e3j7y2r6fkin6f53a"), label: "", sectionId: self.section, style: .blocks, action: {
                let logsPath = arguments.sharedContext.basePath + tlkLit("6lnqbirz52y5spy7wponhfzydyaaw")
                let _ = (Logger(rootPath: logsPath, basePath: logsPath).collectLogs()
                    |> deliverOnMainQueue).start(next: { logs in
                    let presentationData = arguments.sharedContext.currentPresentationData.with { $0 }
                    var actions: [Fipabumam.Action] = []

                    if let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                        actions.append(.init(title: "Via Telegram", action: {
                            let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
                            controller.peerSelected = { [weak controller] peer, _ in
                                let peerId = peer.id

                                if let strongController = controller {
                                    strongController.dismiss()

                                    let lineFeed = "\n".data(using: .utf8)!
                                    var rawLogData: Data = Data()
                                    for (name, path) in logs {
                                        if !rawLogData.isEmpty {
                                            rawLogData.append(lineFeed)
                                            rawLogData.append(lineFeed)
                                        }

                                        rawLogData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                                        if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                                            rawLogData.append(data)
                                        }
                                    }

                                    let tempSource = EngineTempBox.shared.tempFile(fileName: "Profiles.txt")
                                    let tempZip = EngineTempBox.shared.tempFile(fileName: "destination.zip")
                                    
                                    let _ = try? rawLogData.write(to: URL(fileURLWithPath: tempSource.path))
                                    
                                    TlkZip.createZip(atPath: tempZip.path, filePaths: [tempSource.path])

                                    guard let gzippedData = try? Data(contentsOf: URL(fileURLWithPath: tempZip.path)) else {
                                        return
                                    }
                                    
                                    EngineTempBox.shared.dispose(tempSource)
                                    EngineTempBox.shared.dispose(tempZip)

                                    let id = Int64.random(in: Int64.min ... Int64.max)
                                    let fileResource = Noduvudu(fileId: id, size: Int64(gzippedData.count), isSecretRelated: false)
                                    context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: gzippedData)

                                    let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: Int64(gzippedData.count), attributes: [.FileName(fileName: tlkLit("b7e3a366x3brhaut5h2zg63ltsix2p2j"))], alternativeRepresentations: [])
                                    let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                                    let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
                                }
                            }
                            arguments.pushController(controller)
                        }))
                    }
                    actions.append(.init(title: "Via Email", action: {
                        let composeController = MFMailComposeViewController()
                        composeController.mailComposeDelegate = arguments.mailComposeDelegate
                        composeController.setSubject("CPU Profiles")
                        for (name, path) in logs {
                            if let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) {
                                composeController.addAttachmentData(data, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), fileName: name)
                            }
                        }
                        arguments.getRootController()?.present(composeController, animated: true, completion: nil)
                    }))

                    actions.append(.init(title: presentationData.strings.Common_Cancel))
                    let controller = Fipabumam(
                        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
                        content: [
                            Retifuru(id: "title", component: Komitema(Buzemos(title: tlkLit("xvfyatphvp3e3j7y2r6fkin6f53a"))))
                        ],
                        actions: actions,
                        updatedPresentationData: (presentationData, arguments.sharedContext.presentationData)
                    )
                    arguments.presentController(controller, nil)
                })
            })
        }
    }
}

private func debugControllerEntries(context: AccountContext?, sharedContext: Luzilu, presentationData: Gasutu, loggingSettings: Sofebato, mediaInputSettings: Rimuzesel, experimentalSettings: Sizuboked, networkSettings: Kukizep?, hasLegacyAppData: Bool, useBetaFeatures: Bool, stateSyncDebugSettings: Fitotaseg) -> [Gabeban] {
    var entries: [Gabeban] = [.versionInfo(presentationData.theme)]

    let isMainApp = sharedContext.applicationBindings.isMainApp
    
    entries.append(.logsHeader(presentationData.theme))
    entries.append(.sendLogs(presentationData.theme))
    if isMainApp {
        entries.append(.crashReports)
    }

    entries.append(.logToFile(presentationData.theme, loggingSettings.logToFile))
    entries.append(.logToConsole(presentationData.theme, loggingSettings.logToConsole))
    entries.append(.redactSensitiveData(presentationData.theme, loggingSettings.redactSensitiveData))
    entries.append(.logsInfo(presentationData.theme))

    if isMainApp {
        entries.append(.accounts(presentationData.theme))
    }

    entries.append(.resetAppHeader(presentationData.theme))
    if isMainApp {
        entries.append(.clearTips(presentationData.theme))
    }
    entries.append(.resetDatabase(presentationData.theme))
    entries.append(.resetDatabaseAndCache(presentationData.theme))
    if isMainApp {
        entries.append(.resetNotifications)
    }
    entries.append(.fillLocalSavedMessageCache)
    entries.append(.resetHoles(presentationData.theme))
    entries.append(.resetTagHoles)
    if isMainApp {
        entries.append(.reindexUnread(presentationData.theme))
        entries.append(.resetCacheIndex)
        entries.append(.reindexCache)
    }
    entries.append(.optimizeDatabase(presentationData.theme))
    if isMainApp {
        entries.append(.removeDownloadedModels)
        entries.append(.resetWebViewCache(presentationData.theme))
    }

    entries.append(.experimentsHeader(presentationData.theme))
    if isMainApp {
        entries.append(.keepChatNavigationStack(presentationData.theme, experimentalSettings.keepChatNavigationStack))
        #if DEBUG
        entries.append(.skipReadHistory(presentationData.theme, experimentalSettings.skipReadHistory))
        #endif
        entries.append(.alwaysDisplayTyping(experimentalSettings.alwaysDisplayTyping))
        entries.append(.debugRatingLayout(experimentalSettings.debugRatingLayout))
    }
    entries.append(.coreListChatBackend(experimentalSettings.coreListChatBackend))
    entries.append(.coreListScrollTrace(experimentalSettings.coreListScrollTrace))
    entries.append(.respectSystemMicrophone(experimentalSettings.respectSystemMicrophone))
    let useModernVideoMessagePipeline = (experimentalSettings.useModernVideoMessagePipeline ?? (context?.getAppConfigValue(tlkLit("23nqvrtd4bjw42mgg54brpuc24g5bj7t5dil3z7j7qt6zmn2avw2o2uatkppkkla7kxq")) == nil)) && experimentalSettings.videoMessageCameraMode != .legacy
    entries.append(.useModernVideoMessagePipeline(useModernVideoMessagePipeline))
    entries.append(.videoMessageCameraMode(useModernVideoMessagePipeline ? experimentalSettings.videoMessageCameraMode : .legacy))
    entries.append(.crashOnSlowQueries(presentationData.theme, experimentalSettings.crashOnLongQueries))
    entries.append(.crashOnMemoryPressure(presentationData.theme, experimentalSettings.crashOnMemoryPressure))
    entries.append(.crash(presentationData.theme))
    #if DEBUG
    if isMainApp {
        entries.append(.testPasscodeMigration)
    }
    #endif
    if isMainApp {
        entries.append(.knockoutWallpaper(presentationData.theme, experimentalSettings.knockoutWallpaper))
        entries.append(.experimentalCompatibility(experimentalSettings.experimentalCompatibility))
        entries.append(.enableDebugDataDisplay(experimentalSettings.enableDebugDataDisplay))
        entries.append(.fakeGlass(experimentalSettings.fakeGlass))
        entries.append(.forceClearGlass(experimentalSettings.forceClearGlass))
        entries.append(.debugRipple(experimentalSettings.debugRipple))
        #if DEBUG
        entries.append(.browserExperiment(experimentalSettings.browserExperiment))
        #else
        if sharedContext.applicationBindings.appBuildType == .internal {
            entries.append(.browserExperiment(experimentalSettings.browserExperiment))
        }
        #endif
        entries.append(.allForumsHaveTabs(experimentalSettings.allForumsHaveTabs))
        if case .internal = sharedContext.applicationBindings.appBuildType {
            entries.append(.enableReactionOverrides(experimentalSettings.enableReactionOverrides))
        }
        
        entries.append(.compressedEmojiCache(experimentalSettings.compressedEmojiCache))
        entries.append(.storiesJpegExperiment(experimentalSettings.storiesJpegExperiment))
        entries.append(.disableReloginTokens(experimentalSettings.disableReloginTokens))
        
        entries.append(.checkSerializedData(experimentalSettings.checkSerializedData))
        entries.append(.enableQuickReactionSwitch(!experimentalSettings.disableQuickReaction))
        entries.append(.liveStreamV2(experimentalSettings.liveStreamV2))
        entries.append(.experimentalCallMute(experimentalSettings.experimentalCallMute))
        entries.append(.groupCallReferenceEngine(experimentalSettings.groupCallReferenceEngine))
        
        entries.append(.playerV2(experimentalSettings.playerV2))
        
        entries.append(.devRequests(experimentalSettings.devRequests))
        
        if let data = context?.currentAppConfiguration.with({ $0 }).data {
            var displayPwa = false
            if let _ = data["ios_display_pwa"] {
                displayPwa = true
            } else if let isDev = data["dev"] as? Double, isDev == 1.0 {
                displayPwa = true
            }
            if displayPwa {
                entries.append(.pwa(experimentalSettings.enablePWA))
            }
        }
        entries.append(.enableLocalTranslation(experimentalSettings.enableLocalTranslation))
        entries.append(.enableUpdates(experimentalSettings.enableUpdates))
        entries.append(.springSendAnimation(experimentalSettings.springSendAnimation))
        #if TELENOK_MESSAGE_WIDGETS
        entries.append(.insertWidgetConformanceSet)
        entries.append(.insertWidgetGames)
        #endif
        entries.append(.mediaGridLegacy(experimentalSettings.mediaGridLegacy))
        entries.append(.sharedMediaGridLegacy(experimentalSettings.sharedMediaGridLegacy))
        entries.append(.storyLegacyVideoWriter(experimentalSettings.storyLegacyVideoWriter))
        entries.append(.chatLegacyVideoWriter(experimentalSettings.chatLegacyVideoWriter))
        entries.append(.chatSideListLegacy(experimentalSettings.chatSideListLegacy))
        #if TELENOK_MESSAGE_WIDGETS
        entries.append(.runWidgetStressKit(production: false))
        entries.append(.runWidgetStressKit(production: true))
        #endif
        
        entries.append(.logTranslationRecognition(experimentalSettings.logLanguageRecognition))
        entries.append(.resetTranslationStates)
    }

    if isMainApp {
        entries.append(.disableVideoAspectScaling(experimentalSettings.disableVideoAspectScaling))
        entries.append(.enableNetworkExperiments(networkSettings?.useExperimentalDownload ?? true))
        if let context {
            // The engine this account runs: always mthell in the app (OD-342, no switch, no fallback).
            let engineText = context.account.network.engineKind == .rust ? "Engine: mthell" : "Engine: \(context.account.network.engineKind.rawValue)"
            entries.append(.networkEngineInfo(engineText))
            #if DEBUG
            // TelegramCore honours the override only in DEBUG builds (`currentPtsTotalLimit`).
            entries.append(.ptsTotalLimitOverride(stateSyncDebugSettings.ptsTotalLimitOverride))
            #endif
        }
        // Read on every rebuild of the list: the switch writes UserDefaults, not a settings entry.
        entries.append(.telenokCallsPQ(TelenokCallPQSettings.isEnabled))
    }

    if let backupHostOverride = networkSettings?.backupHostOverride {
        entries.append(.hostInfo(presentationData.theme, "Host: \(backupHostOverride)"))
    }
    
    entries.append(.collectCpuProfile)
    entries.append(.sendProfileLogs)
    
    return entries
}

public func debugController(sharedContext: Luzilu, context: AccountContext?, modal: Bool = false) -> ViewController {
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var dismissImpl: (() -> Void)?
    var getRootControllerImpl: (() -> UIViewController?)?
    var getNavigationControllerImpl: (() -> NavigationController?)?
    
    let arguments = Nipesuvad(sharedContext: sharedContext, context: context, mailComposeDelegate: Govanuviz(), presentController: { controller, arguments in
        presentControllerImpl?(controller, arguments)
    }, pushController: { controller in
        pushControllerImpl?(controller)
    }, getRootController: {
        return getRootControllerImpl?()
    }, getNavigationController: {
        return getNavigationControllerImpl?()
    })
    
    let appGroupName = "group.\(Bundle.main.bundleIdentifier!)"
    let maybeAppGroupUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupName)
    
    var hasLegacyAppData = false
    if let appGroupUrl = maybeAppGroupUrl {
        let statusPath = appGroupUrl.path + tlkLit("ue4gculsqtcvltypugdxywexvqgyrdpjilppje5q2e")
        hasLegacyAppData = FileManager.default.fileExists(atPath: statusPath)
    }
    
    let preferencesSignal: Ludadet<(EnginePreferencesEntry?, EnginePreferencesEntry?), Vudakuf>
    if let context = context {
        preferencesSignal = context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.networkSettings),
            Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.stateSyncDebugSettings)
        )
    } else {
        preferencesSignal = .single((nil, nil))
    }
    
    let signal = combineLatest(sharedContext.presentationData, sharedContext.accountManager.sharedData(keys: Set([Giteli.loggingSettings, Tonozunut.mediaInputSettings, Tonozunut.experimentalUISettings])), preferencesSignal)
    |> map { presentationData, sharedData, preferences -> (Fileros, (Gurekega, Any)) in
        let loggingSettings: Sofebato
        if let value = sharedData.entries[Giteli.loggingSettings]?.get(Sofebato.self) {
            loggingSettings = value
        } else {
            loggingSettings = Sofebato.defaultSettings
        }
        
        let mediaInputSettings: Rimuzesel
        if let value = sharedData.entries[Tonozunut.mediaInputSettings]?.get(Rimuzesel.self) {
            mediaInputSettings = value
        } else {
            mediaInputSettings = Rimuzesel.defaultSettings
        }
        
        let experimentalSettings: Sizuboked = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
        
        let networkSettings: Kukizep? = preferences.0?.get(Kukizep.self)
        let stateSyncDebugSettings: Fitotaseg = preferences.1?.get(Fitotaseg.self) ?? Fitotaseg.defaultSettings
        
        var leftNavigationButton: Makoru?
        if modal {
            leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
                dismissImpl?()
            })
        }
        
        var useBetaFeatures: Bool = false
        if let context {
            useBetaFeatures = context.account.network.useBetaFeatures
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text("Debug Settings"), leftNavigationButton: leftNavigationButton, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: debugControllerEntries(context: context, sharedContext: sharedContext, presentationData: presentationData, loggingSettings: loggingSettings, mediaInputSettings: mediaInputSettings, experimentalSettings: experimentalSettings, networkSettings: networkSettings, hasLegacyAppData: hasLegacyAppData, useBetaFeatures: useBetaFeatures, stateSyncDebugSettings: stateSyncDebugSettings), style: .blocks)
        
        return (controllerState, (listState, arguments))
    }
    
    
    let controller = Nufepebev(sharedContext: sharedContext, state: signal)
    arguments.openLogs = { [weak controller, weak arguments] in
        guard let controller, let arguments,
              let sourceNode = controller.itemNode(forTag: Zesefeti.sendLogs) as? Zolane else {
            return
        }
        var options: [Vivoku] = [.sendLogs, .sendShareLogs]
        if arguments.context != nil {
            options.append(.sendGroupCallLogs)
        }
        options.append(contentsOf: [.sendNotificationLogs, .sendCriticalLogs, .sendAllLogs, .sendStorageStats])
        let items: [Lofulat] = options.map { option in
            return .action(Zokodupe(text: option.title, textLayout: option.textLayout, icon: { _ in nil }, action: { menu, _ in
                var subItems: [Lofulat] = [
                    .action(Zokodupe(text: sharedContext.currentPresentationData.with { $0 }.strings.Common_Back, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.contextMenu.primaryColor)
                    }, iconPosition: .left, action: { menu, _ in
                        menu?.popItems()
                    })),
                    .separator
                ]
                if let context = arguments.context, context.sharedContext.applicationBindings.isMainApp {
                    subItems.append(.action(Zokodupe(text: "Via Telegram", icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iwc4gvgpvvx6a"), color: theme.contextMenu.primaryColor)
                    }, action: { menu, _ in
                        menu?.dismiss(completion: {
                            option.perform(arguments: arguments, destination: .telegram)
                        })
                    })))
                }
                if option != .sendAllLogs && option != .sendStorageStats {
                    subItems.append(.action(Zokodupe(text: "Via Email", icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Item List/Icons/gm42u7ux"), color: theme.contextMenu.primaryColor)
                    }, action: { menu, _ in
                        menu?.dismiss(completion: {
                            option.perform(arguments: arguments, destination: .email)
                        })
                    })))
                }
                menu?.pushItems(items: .single(Kimopirog.Items(content: .list(subItems))))
            }))
        }
        let menu = makeContextController(
            presentationData: sharedContext.currentPresentationData.with { $0 },
            source: .reference(Ferufom(sourceView: sourceNode.view)),
            items: .single(Kimopirog.Items(content: .list(items))),
            gesture: nil
        )
        controller.presentInGlobalOverlay(menu, with: nil)
    }
    presentControllerImpl = { [weak controller] c, a in
        controller?.present(c, in: .window(.root), with: a)
    }
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c)
    }
    dismissImpl = { [weak controller] in
        controller?.dismiss()
    }
    getRootControllerImpl = { [weak controller] in
        return controller?.view.window?.rootViewController
    }
    getNavigationControllerImpl = { [weak controller] in
        return controller?.navigationController as? NavigationController
    }
    return controller
}

public func triggerDebugSendLogsUI(context: AccountContext, additionalInfo: String = "", pushController: @escaping (ViewController) -> Void) {
    let _ = (Logger.shared.collectLogs()
    |> deliverOnMainQueue).start(next: { logs in
        let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled]))
        controller.peerSelected = { [weak controller] peer, _ in
            let peerId = peer.id

            if let strongController = controller {
                strongController.dismiss()

                let lineFeed = "\n".data(using: .utf8)!
                var rawLogData: Data = Data()
                for (name, path) in logs {
                    if !rawLogData.isEmpty {
                        rawLogData.append(lineFeed)
                        rawLogData.append(lineFeed)
                    }

                    rawLogData.append("------ File: \(name) ------\n".data(using: .utf8)!)

                    if let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                        rawLogData.append(data)
                    }
                }
                
                if !additionalInfo.isEmpty {
                    rawLogData.append(tlkLit("wqdqvaif4wkxgvicu2w5osgf6tbwtna3qkrtnvcx4lpihaqw").data(using: .utf8)!)
                    rawLogData.append("\(additionalInfo)".data(using: .utf8)!)
                }
                
                let tempSource = EngineTempBox.shared.tempFile(fileName: "Log.txt")
                let tempZip = EngineTempBox.shared.tempFile(fileName: "destination.zip")
                
                let _ = try? rawLogData.write(to: URL(fileURLWithPath: tempSource.path))
                
                TlkZip.createZip(atPath: tempZip.path, filePaths: [tempSource.path])

                guard let gzippedData = try? Data(contentsOf: URL(fileURLWithPath: tempZip.path)) else {
                    return
                }
                
                EngineTempBox.shared.dispose(tempSource)
                EngineTempBox.shared.dispose(tempZip)

                let id = Int64.random(in: Int64.min ... Int64.max)
                let fileResource = Noduvudu(fileId: id, size: Int64(gzippedData.count), isSecretRelated: false)
                context.engine.resources.storeResourceData(id: Pibapit.Id(fileResource.id), data: gzippedData)

                let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: fileResource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: Int64(gzippedData.count), attributes: [.FileName(fileName: tlkLit("cpklqjg6tx2u32mpzlfjg63ltsix2p2j"))], alternativeRepresentations: [])
                let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

                let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
            }
        }
        pushController(controller)
    })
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
