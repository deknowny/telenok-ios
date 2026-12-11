import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Gazeragik
import TlkUtils
import Lotevarus
import Vakozipi
import Fegimopov
import Rinozob
import AppBundle

private let crashReportBot = tlkLit("wt4dzbryuczmgaq4vlp4jtrhgmeay")
private let crashReportWorkQueue = DispatchQueue(label: "me.telenok.crash-report-ui", qos: .utility)

private struct Bilesane: Fikevos {
    let id: String

    func isEqual(to other: Fikevos) -> Bool {
        return (other as? Bilesane)?.id == self.id
    }
}

private final class Beteku: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0))
    }
}

private func crashReportsSignal() -> Ludadet<Result<[Zufumuli], Error>, Vudakuf> {
    return Ludadet { subscriber in
        let reload: () -> Void = {
            crashReportWorkQueue.async {
                subscriber.putNext(Result { try Lidufe.shared.reports() })
            }
        }
        let observer = NotificationCenter.default.addObserver(forName: Lidufe.didChange, object: nil, queue: nil) { _ in
            reload()
        }
        reload()
        return Zelemefa {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}

private func crashReportArchive(_ report: Zufumuli) throws -> Data {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let json = directory.appendingPathComponent("crash.json")
    try report.diagnosticJSON.write(to: json)
    let archive = directory.appendingPathComponent("report.zip")
    guard TlkZip.createZip(atPath: archive.path, filePaths: [json.path]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    return try Data(contentsOf: archive)
}

/// The sender is tied to the account displayed in the confirmation, even if the user switches accounts later.
private final class Vapirikuf {
    let sharedContext: Luzilu
    let context: AccountContext?
    var present: (ViewController) -> Void = { _ in }
    var push: (ViewController) -> Void = { _ in }
    var presentMenu: (ViewController) -> Void = { _ in }
    var reportNode: (String) -> Penume? = { _ in nil }
    private let disposable = Kuzapedu()
    private var busy = false
    private var progress: ViewController?
    private weak var presentedController: ViewController?
    var canPresent = true {
        didSet {
            if !self.canPresent {
                self.presentedController?.dismiss()
                self.progress?.dismiss()
            }
        }
    }

    func show(_ controller: ViewController) {
        guard self.canPresent else { return }
        self.presentedController = controller
        self.present(controller)
    }

    private func finishSending() {
        self.busy = false
        self.progress?.dismiss()
        self.progress = nil
    }

    init(sharedContext: Luzilu, context: AccountContext?) {
        self.sharedContext = sharedContext
        self.context = context
    }

    deinit {
        self.disposable.dispose()
    }

    func alert(_ title: String, _ text: String) {
        self.show(textAlertController(sharedContext: self.sharedContext, title: title, text: text, actions: [
            Gabigo(type: .defaultAction, title: self.sharedContext.currentPresentationData.with { $0 }.strings.Common_OK, action: {})
        ]))
    }

    #if DEBUG
    func testCrash() {
        let bundle = getAppBundle()
        #if arch(arm64)
        let architecture = "arm64"
        #elseif arch(x86_64)
        let architecture = "x86_64"
        #else
        let architecture = "unknown"
        #endif
        #if targetEnvironment(simulator)
        let deviceType = (ProcessInfo.processInfo.environment[tlkLit("3u2ugz2lvd2hj2jdyoqvk3nuqeyk7j6km355pluq44")] ?? UIDevice.current.model) + " (Simulator)"
        #else
        let deviceType = UIDevice.current.model
        #endif
        let metadata = Badinud(
            applicationVersion: bundle.object(forInfoDictionaryKey: tlkLit("zu5eyr3jrxgf52au4gogk7u5vqfifdpkmhdohdv32i")) as? String ?? "Unknown",
            buildVersion: bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown",
            osVersion: ProcessInfo.processInfo.operatingSystemVersionString,
            deviceType: deviceType,
            architecture: architecture
        )
        do {
            try Lidufe.shared.simulateCrash(metadata: metadata, crash: {
                abort()
            })
        } catch {
            self.alert(tlkLit("hvleola3capwwnignuvjf2fol3z5j6gluh6wo"), "\(tlkLit("sm2h6qbq27ongrd5xsljo6icbksmfqlsaak2cktkmnecvfkr2plxah2zcf65vwsvmoomnqwsxtodhof7it4rg36abiq75rip2tkzpp2dxa"))\(error.localizedDescription)")
        }
    }
    #endif

    func open(_ report: Zufumuli) {
        guard self.canPresent, let sourceNode = self.reportNode(report.id) else { return }
        let data = self.sharedContext.currentPresentationData.with { $0 }
        let items: [Lofulat] = [
            .action(Zokodupe(text: "Send to the Telenok team", icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.contextMenu.primaryColor)
            }, action: { controller, _ in
                controller?.dismiss(completion: {
                    self.confirmSend(report)
                })
            })),
            .action(Zokodupe(text: "Share Log", icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eu6kuzm6"), color: theme.contextMenu.primaryColor)
            }, action: { controller, _ in
                controller?.dismiss(completion: {
                    self.share(report)
                })
            })),
            .action(Zokodupe(text: "View Log", icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kyzxl3q"), color: theme.contextMenu.primaryColor)
            }, action: { controller, _ in
                controller?.dismiss(completion: {
                    self.view(report)
                })
            })),
            .action(Zokodupe(text: "Delete Log", textColor: .destructive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
            }, action: { controller, _ in
                controller?.dismiss(completion: {
                    self.show(textAlertController(sharedContext: self.sharedContext, title: tlkLit("vjfyetftt2sgdm7qznyvkin6f45a"), text: tlkLit("oiiwtiiuh536begxrmhlpwxdzs3xpiwxulju25cxvuyftbh2r3itgqehhv4agpc3kvcc6mq"), actions: [
                        Gabigo(type: .genericAction, title: data.strings.Common_Cancel, action: {}),
                        Gabigo(type: .destructiveAction, title: "Delete", action: {
                            crashReportWorkQueue.async {
                                do {
                                    try Lidufe.shared.remove(id: report.id)
                                } catch {
                                    DispatchQueue.main.async { self.alert(tlkLit("dtkkuzot6lua7w624lb5c2thrwpuwok6"), tlkLit("xzbiwsfut2sfnm7itb4bedfyeyvq")) }
                                }
                            }
                        })
                    ]))
                })
            }))
        ]
        let controller = makeContextController(
            presentationData: data,
            source: .reference(Beteku(sourceView: sourceNode.view)),
            items: .single(Kimopirog.Items(content: .list(items))),
            gesture: nil
        )
        sourceNode.updateHasContextMenu(hasContextMenu: true)
        controller.dismissed = { [weak sourceNode] in
            sourceNode?.updateHasContextMenu(hasContextMenu: false)
        }
        self.presentedController = controller
        self.presentMenu(controller)
    }

    private func view(_ report: Zufumuli) {
        crashReportWorkQueue.async {
            let text = report.text
            DispatchQueue.main.async {
                self.push(Mavebedu(presentationData: self.sharedContext.currentPresentationData.with { $0 }, text: text))
            }
        }
    }

    private func share(_ report: Zufumuli) {
        guard self.canPresent, !self.busy else { return }
        guard let context = self.context else {
            self.alert(tlkLit("hg2rsbjsqejq4rtb3jznxjgq6u"), "Sign in to an account to share this log.")
            return
        }
        let controller = self.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled, .excludeSecretChats]))
        controller.peerSelected = { [weak controller] peer, threadId in
            guard self.canPresent, !self.busy else { return }
            controller?.dismiss()
            self.busy = true
            let progress = OverlayStatusController(theme: self.sharedContext.currentPresentationData.with { $0 }.theme, type: .loading(cancelled: nil))
            self.progress = progress
            self.present(progress)
            self.enqueue(report, context: context, peerId: peer.id, threadId: threadId, toTelegramTeam: false)
        }
        self.push(controller)
    }

    func confirmSend(_ report: Zufumuli) {
        guard self.canPresent, !self.busy else { return }
        guard let context = self.context else {
            self.alert(tlkLit("hg2rsbjsqejq4rtb3jznxjgq6u"), "Sign in to an account to send this log.")
            return
        }
        self.busy = true
        self.disposable.set((context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
        |> deliverOnMainQueue).start(next: { [weak self] peer in
            guard let self else { return }
            self.busy = false
            guard let peer else {
                self.alert(tlkLit("jbnw2etvkcyyussqsyemiihkhzioz4j3w4vq"), tlkLit("xzbiwsfut2sfnm7itb4bedfyeyvq"))
                return
            }
            var sender = peer.debugDisplayTitle
            if let username = peer.addressName, !username.isEmpty {
                sender += " (@\(username))"
            }
            // Reset before showing the confirmation so dismissing it by tapping outside is harmless.
            self.show(textAlertController(sharedContext: self.sharedContext, title: "Send Crash Log?", text: "From: \(sender)\(tlkLit("wju5772lyahmiqvfbwbygnaavttp26gc2uoio743jfoj64be342ijro7ctxosekfzo566w3wb2cbnqxm25nadtqmgnyept5m76yrmdeddamkh2xzrgsmwqjujdon7mdowcmp7bao3wf2tq5oxexjhkm6d24er4yrznwflv4sh45dj327xmgiwgts3djrujvyk73273ypp3g6w2aexksvbzztibzch73fhsiql4yprqblmm4gpl3otfle"))", actions: [
                Gabigo(type: .genericAction, title: self.sharedContext.currentPresentationData.with { $0 }.strings.Common_Cancel, action: {}),
                Gabigo(type: .defaultAction, title: "Send", action: { self.send(report, context: context) })
            ]))
        }))
    }

    func send(_ report: Zufumuli, context: AccountContext) {
        guard self.canPresent, !self.busy else { return }
        self.busy = true
        let progress = OverlayStatusController(theme: self.sharedContext.currentPresentationData.with { $0 }.theme, type: .loading(cancelled: nil))
        self.progress = progress
        self.present(progress)
        let resolution = context.engine.peers.resolvePeerByName(name: crashReportBot, referrer: nil)
        |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
            if case let .result(peer) = result { return .single(peer) }
            return .complete()
        }
        |> take(1)
        |> timeout(15.0, queue: Tafomefe.mainQueue(), alternate: .single(nil))
        |> deliverOnMainQueue
        self.disposable.set(resolution.start(next: { [weak self] peer in
            guard let self else { return }
            guard let peer, case let .user(user) = peer, user.botInfo != nil else {
                self.finishSending()
                self.alert(tlkLit("tdyj6tuordc2i6hv2qs7wzp4hal7su335y6ikbu7hjrkg"), tlkLit("sf43d2ybs6efjyi5tdhx2wk3v5ci5vi7umcmasrthch4j36tp2csbn5x2afa62w6winqgcaonjnbn53hln3shgmgpnnts4dd6wmd3c5o5jz4oujdxhts5fa"))
                return
            }
            // Cached resolution can complete synchronously. Install the next phase after
            // the current Kuzapedu.set has returned.
            DispatchQueue.main.async {
                self.checkBlockedAndEnqueue(report, context: context, peer: peer)
            }
        }))
    }

    private func checkBlockedAndEnqueue(_ report: Zufumuli, context: AccountContext, peer: Borusedu) {
        let peerId = peer.id
        self.disposable.set((context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Bekona(id: peerId))
        |> deliverOnMainQueue).start(next: { [weak self] blocked in
            guard let self else { return }
            if case .known(true) = blocked {
                self.finishSending()
                self.alert(tlkLit("g3ep7whmxc55ftc6i6fv37m6vv2jofwfhqs7mwq"), "Open @\(crashReportBot)\(tlkLit("nkjdce4nsb2fuq6nt5yzl5axzkszu7pc6rvbhiwo2uld5hm4tnfoxjvhvobadiq"))")
                return
            }
            self.enqueue(report, context: context, peerId: peerId, threadId: nil, toTelegramTeam: true)
        }))
    }

    private func enqueue(_ report: Zufumuli, context: AccountContext, peerId: Borusedu.Id, threadId: Int64?, toTelegramTeam: Bool) {
        crashReportWorkQueue.async { [self] in
            let archive = Result {
                let data = try crashReportArchive(report)
                let metadata = try report.exportMetadata(bundleId: getAppBundle().bundleIdentifier ?? "Unknown")
                return (data: data, text: String(decoding: metadata, as: UTF8.self))
            }
            DispatchQueue.main.async { [self] in
                switch archive {
                case let .success(payload):
                    let data = payload.data
                    let id = Int64.random(in: Int64.min ... Int64.max)
                    let resource = Noduvudu(fileId: id, size: Int64(data.count), isSecretRelated: false)
                    context.engine.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data)
                    let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: resource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "application/zip", size: Int64(data.count), attributes: [.FileName(fileName: "CrashReport-\(report.id.prefix(12)).zip")], alternativeRepresentations: [])
                    let instantPage = Dabugege(
                        blocks: [
                            .document(id: file.fileId, caption: Lorula(text: .empty, credit: .empty)),
                            .details(title: .plain("Metadata"), blocks: [
                                .preformatted(text: .plain(payload.text), language: "json")
                            ], expanded: false)
                        ],
                        media: [file.fileId: .file(file)],
                        isComplete: true,
                        rtl: false,
                        url: "",
                        views: nil
                    )
                    let message: Gazalip = .message(text: "", attributes: [Maveguze(instantPage: instantPage, fullInstantPage: nil)], inlineStickers: [:], mediaReference: nil, threadId: threadId, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])
                    self.disposable.set((enqueueMessages(account: context.account, peerId: peerId, messages: [message])
                    |> deliverOnMainQueue).start(next: { [weak self] ids in
                        guard let self else { return }
                        self.finishSending()
                        guard ids.contains(where: { $0 != nil }) else {
                            self.alert(tlkLit("wsfyq67dk4iq7accldrfcbxzzax2dwi"), tlkLit("sfbvcghwzeqjnwjonpbcfxux4p4yaftr6xjqvgauaegp2ihbl6kyley2azdz2om5ttkod5dynbygge34tj3vvjbq"))
                            return
                        }
                        self.show(Rutaba(presentationData: self.sharedContext.currentPresentationData.with { $0 }, content: .succeed(text: toTelegramTeam ? tlkLit("5pobr53dvfdg236rhbrqt5vv2yenhl774oky72hh6zmmvo5dbztzoywbswppgpc2726a") : "Log shared", timeout: nil, customUndoText: nil), action: { _ in
                            return false
                        }))
                    }))
                case .failure:
                    self.finishSending()
                    self.alert(tlkLit("k6yv6g3eykgp6si76n366flrjm4cfqq7li"), tlkLit("sfbvcghwzeqjnwjonpbcfxux4p4yaftr6xjqvgauaegp2ihbl6kyley2azdz2om5ttkod5dynbygge34tj3vvjbq"))
                }
            }
        }
    }
}

private enum Nitaki: Besuda {
    case showAlerts(Totetudes, Bool)
    case alertsInfo(Totetudes)
    case reportsHeader(Totetudes)
    case report(Int, Totetudes, Zufumuli)
    case information(Totetudes, String)

    var section: ItemListSectionId {
        switch self {
        case .showAlerts, .alertsInfo: return 0
        case .reportsHeader, .report, .information: return 1
        }
    }
    var stableId: String {
        switch self {
        case .showAlerts: return "showAlerts"
        case .alertsInfo: return "alertsInfo"
        case .reportsHeader: return "reportsHeader"
        case let .report(_, _, report): return report.id
        case .information: return "information"
        }
    }
    private var index: Int {
        switch self {
        case .showAlerts: return -3
        case .alertsInfo: return -2
        case .reportsHeader: return -1
        case let .report(index, _, _): return index
        case .information: return Int.max
        }
    }
    static func < (lhs: Nitaki, rhs: Nitaki) -> Bool { return lhs.index < rhs.index }
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        switch self {
        case let .showAlerts(_, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: tlkLit("jjdxgxtfd7p3mwy6xzd6mnvlbrn27urbxywa"), value: value, sectionId: self.section, style: .blocks, updated: { value in
                guard let actions = arguments as? Vapirikuf else { return }
                let _ = updateExperimentalUISettingsInteractively(accountManager: actions.sharedContext.accountManager, { settings in
                    var settings = settings
                    settings.showCrashReportAlerts = value
                    return settings
                }).start()
            })
        case .alertsInfo:
            return Peludiku(presentationData: presentationData, text: .plain(tlkLit("frxz5j7mvedtylvpajfjuj5yhpnastdeaszrhaj2u6mcinbfqexwbbtv5dli7g5m7avxveejnfajz6rikwumkzqu6gcth7bph7uygxwxdfmjkrvzg4xntfdflluknz6oudry6")), sectionId: self.section)
        case .reportsHeader:
            return Robibofop(presentationData: presentationData, text: "RECENT CRASHES", sectionId: self.section)
        case let .report(_, _, report):
            let date = DateFormatter.localizedString(from: report.receivedAt, dateStyle: .short, timeStyle: .short)
            let version = "\(report.metadata.applicationVersion) (\(report.metadata.buildVersion))"
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: date, label: version, sectionId: self.section, style: .blocks, action: {
                (arguments as? Vapirikuf)?.open(report)
            }, tag: Bilesane(id: report.id))
        case let .information(_, text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

public func crashReportsController(sharedContext: Luzilu, context: AccountContext?) -> ViewController {
    let actions = Vapirikuf(sharedContext: sharedContext, context: context)
    let isInternalBuild = BuildConfig(baseAppBundleId: sharedContext.applicationBindings.appBundleId).isInternalBuild
    let signal = combineLatest(sharedContext.presentationData, crashReportsSignal(), sharedContext.accountManager.sharedData(keys: [Tonozunut.experimentalUISettings]))
    |> map { presentationData, result, sharedData -> (Fileros, (Gurekega, Any)) in
        let settings = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) ?? .defaultSettings
        var entries: [Nitaki] = [
            .showAlerts(presentationData.theme, crashReportAlertsEnabled(override: settings.showCrashReportAlerts, isInternalBuild: isInternalBuild)),
            .alertsInfo(presentationData.theme)
        ]
        switch result {
        case let .success(reports):
            if !reports.isEmpty {
                entries.append(.reportsHeader(presentationData.theme))
            }
            entries.append(contentsOf: reports.enumerated().map { .report($0.offset, presentationData.theme, $0.element) })
            entries.append(.information(presentationData.theme, reports.isEmpty ? tlkLit("fe3zjqksqtbesam4b2sse43itks6ensjqpq7jukk") : tlkLit("3p4wycupuwvwgufo36ccoszluhckhvgghwsxthk2sczbgpkmnwvlr46n4yaljnsnhd54gazblg5kbhy")))
        case .failure:
            entries.append(.information(presentationData.theme, tlkLit("lznhged6a6i4k6ycvaenozefdripv3blxvyq")))
        }
        let rightNavigationButton: Makoru?
        #if DEBUG
        rightNavigationButton = Makoru(content: .text("Test"), style: .regular, enabled: true, action: {
            actions.testCrash()
        })
        #else
        rightNavigationButton = nil
        #endif
        let state = Fileros(presentationData: Vuretefa(presentationData), title: .text("Crash Logs"), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        return (state, (Gurekega(presentationData: Vuretefa(presentationData), entries: entries, style: .blocks), actions))
    }
    let controller = Nufepebev(sharedContext: sharedContext, state: signal)
    actions.present = { [weak controller] in controller?.present($0, in: .window(.root)) }
    actions.presentMenu = { [weak controller] in controller?.presentInGlobalOverlay($0, with: nil) }
    actions.reportNode = { [weak controller] id in
        return controller?.itemNode(forTag: Bilesane(id: id)) as? Penume
    }
    actions.push = { [weak controller] in (controller?.navigationController as? NavigationController)?.pushViewController($0) }
    return controller
}

private final class Mavebedu: ViewController {
    private let textView = UITextView()
    private let presentationData: Gasutu

    init(presentationData: Gasutu, text: String) {
        self.presentationData = presentationData
        super.init(navigationBarPresentationData: Zitaralav(presentationData: presentationData))
                
        self.title = "Crash Log"
        self.textView.text = text
    }
    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented", file: #fileID) }
    override func loadDisplayNode() {
        self.displayNode = TKDisplayNode()
        self.displayNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.textView.backgroundColor = .clear
        self.textView.textColor = self.presentationData.theme.list.itemPrimaryTextColor
        self.textView.font = .monospacedSystemFont(ofSize: 12.0, weight: .regular)
        self.textView.isEditable = false
        self.textView.alwaysBounceVertical = true
        self.textView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        self.textView.contentInsetAdjustmentBehavior = .never
        self.displayNode.view.addSubview(self.textView)
        self.displayNodeDidLoad()
    }
    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        let top = self.navigationLayout(layout: layout).navigationFrame.maxY
        self.textView.frame = CGRect(x: layout.safeInsets.left, y: top, width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right, height: max(0, layout.size.height - top - layout.intrinsicInsets.bottom))
    }
}

/// Install only after the authorized root controller becomes ready. Storage and capture do not depend on this subscription.
public func setupCrashReportPrompt(context: AccountContext, isInternalBuild: Bool, navigationController: NavigationController, present: @escaping (ViewController) -> Void) -> Zinetu {
    let actions = Vapirikuf(sharedContext: context.sharedContext, context: context)
    actions.present = present
    actions.push = { [weak navigationController] in navigationController?.pushViewController($0) }
    var didPresent = false
    weak var alert: ViewController?
    let disposable = (combineLatest(crashReportsSignal(), context.sharedContext.accountManager.sharedData(keys: [Tonozunut.experimentalUISettings]), context.sharedContext.applicationBindings.applicationIsActive, context.sharedContext.appLockContext.isPasscodeLocked)
    |> deliverOnMainQueue).start(next: { result, sharedData, active, locked in
        actions.canPresent = active && !locked
        guard active && !locked else {
            alert?.dismiss()
            return
        }
        let settings = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) ?? .defaultSettings
        guard !didPresent, crashReportAlertsEnabled(override: settings.showCrashReportAlerts, isInternalBuild: isInternalBuild), case let .success(reports) = result else { return }
        let pending = reports.filter { !$0.wasPresented }
        guard !pending.isEmpty else { return }
        didPresent = true
        let controller = textAlertController(sharedContext: context.sharedContext, title: tlkLit("gboekyb4iiyhokigoisihloppt345yekr77gk"), text: tlkLit("66fhetwb2pomv77kz6iehea5iizyc5agvjvbhdej4flpagttpobs36lvwcq6gqefbi2imck7wpjf7xh3wqyzmjvq5m4pljexwsbxb3kmaepuxre7zprorpqx355mjfmg6tdw734wc3u7mrw3"), actions: [
            Gabigo(type: .genericAction, title: "Not Now", action: {}),
            Gabigo(type: .defaultAction, title: "Send Log", action: {
                actions.send(pending[0], context: context)
            })
        ])
        alert = controller
        present(controller)
        crashReportWorkQueue.async {
            do {
                try Lidufe.shared.markPresented(ids: Set(pending.map(\.id)))
            } catch {
                // Keep the reports available; retrying the prompt next launch is preferable to losing diagnostics.
            }
        }
    })
    return Zelemefa {
        disposable.dispose()
        Tafomefe.mainQueue().async {
            actions.canPresent = false
            alert?.dismiss()
        }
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
