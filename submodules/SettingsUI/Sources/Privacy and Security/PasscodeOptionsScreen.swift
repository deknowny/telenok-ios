import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import PresentationDataUtils
import TlkAccountHub
import Zamananok
import LocalAuthentication
import Koruka
import Mesebu
import Fegimopov
import Gitatodin
import Ludamepim
import Derukup
import Refazatos
import Latebali

private struct Lekibenel: Equatable {
    var accessChallenge: Gobezomos
    var presentationSettings: Gigegi
}

private struct Gofalo: Equatable {
    var data: Lekibenel?
    var protection: Sozabip?
    var protectionLoaded = false
    var protectionUnavailable = true
    var isUpdating = false

    var isReady: Bool {
        return self.data != nil && self.protectionLoaded
    }
}

private func passcodeOptionsAutolockString(strings: PresentationStrings, timeout: Int32?) -> String {
    guard let timeout else {
        return strings.PasscodeSettings_AutoLock_Disabled
    }
    switch timeout {
    case 10:
        return tlkLit("ijjdqh3gcgdmkwa7vbdzi5hkbrloz4jaxuwa")
    case 60:
        return strings.PasscodeSettings_AutoLock_IfAwayFor_1minute
    case 5 * 60:
        return strings.PasscodeSettings_AutoLock_IfAwayFor_5minutes
    case 60 * 60:
        return strings.PasscodeSettings_AutoLock_IfAwayFor_1hour
    case 5 * 60 * 60:
        return strings.PasscodeSettings_AutoLock_IfAwayFor_5hours
    default:
        return ""
    }
}

private final class Vibevu: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0))
    }
}

private final class Rurokezas {
    let context: AccountContext
    private(set) var presentationData: Gasutu
    private let presentationDataSignal: Ludadet<Gasutu, Vudakuf>
    let sessionState: Fogelos
    private let allowFourDigitPasscode: Bool
    weak var controller: Depatel?

    private(set) var state = Gofalo()
    private let statePromise = Ketoni(Gofalo(), ignoreRepeated: true)
    private let disposables = Dobapapi()
    private var refreshGeneration: UInt64 = 0
    private var hasAppeared = false
    private var reportedInitialError = false
    private var isClosed = false

    var stateSignal: Ludadet<Gofalo, Vudakuf> {
        return self.statePromise.get()
    }

    var updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>) {
        return (initial: self.presentationData, signal: self.presentationDataSignal)
    }

    init(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>), settingsSession: Radirod?, allowFourDigitPasscode: Bool) {
        self.context = context
        self.presentationData = updatedPresentationData.initial
        self.presentationDataSignal = updatedPresentationData.signal
        self.sessionState = Fogelos(session: settingsSession)
        self.allowFourDigitPasscode = allowFourDigitPasscode

        self.disposables.add((updatedPresentationData.signal
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            guard let self, !self.isClosed else {
                return
            }
            self.presentationData = presentationData
        }))

        self.disposables.add((context.sharedContext.accountManager.transaction { transaction -> Lekibenel in
            let settings = transaction.getSharedData(Tonozunut.presentationPasscodeSettings)?.get(Gigegi.self) ?? Gigegi.defaultSettings
            return Lekibenel(accessChallenge: transaction.getAccessChallengeData(), presentationSettings: settings)
        } |> deliverOnMainQueue).start(next: { [weak self] data in
            guard let self, !self.isClosed else {
                return
            }
            self.state.data = data
            self.updateState()
        }))

        self.disposables.add((Tedire.shared.changes
        |> deliverOnMainQueue).start(next: { [weak self] _ in
            self?.refreshProtection(reportError: false)
        }))

        let accountId = context.account.id
        self.disposables.add((combineLatest(
            context.sharedContext.applicationBindings.applicationInForeground,
            context.sharedContext.appLockContext.isPasscodeLocked,
            context.sharedContext.activeAccountContexts |> map { primary, _, _ in primary?.account.id == accountId }
        ) |> deliverOnMainQueue).start(next: { [weak self] foreground, locked, current in
            guard let self, !self.isClosed else {
                return
            }
            self.sessionState.updateEnvironment(foreground: foreground, locked: locked, currentAccount: current)
            self.updateState()
        }))

        self.refreshProtection(reportError: false)
    }

    deinit {
        self.disposables.dispose()
        self.sessionState.close()
    }

    private var isControllerAvailable: Bool {
        guard !self.isClosed, let controller = self.controller, let navigation = controller.navigationController as? NavigationController else {
            return false
        }
        return navigation.viewControllers.contains(where: { $0 === controller })
    }

    private var isControllerOnTop: Bool {
        guard !self.isClosed, let controller = self.controller, let navigation = controller.navigationController as? NavigationController else {
            return false
        }
        return navigation.topViewController === controller
    }

    private func updateState() {
        self.state.isUpdating = self.sessionState.isUpdating
        self.statePromise.set(self.state)
    }

    func didAppear() {
        guard !self.isClosed else {
            return
        }
        if self.hasAppeared {
            self.refreshProtection(reportError: true)
        } else {
            self.hasAppeared = true
            self.reportInitialErrorIfNeeded()
        }
    }

    func close() {
        guard !self.isClosed else {
            return
        }
        self.isClosed = true
        self.refreshGeneration &+= 1
        self.sessionState.close()
        self.disposables.dispose()
    }

    private func presentProtectionError() {
        guard self.isControllerAvailable else {
            return
        }
        let strings = self.presentationData.strings
        self.controller?.present(textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: nil, text: strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: strings.Common_OK, action: {})]), in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
    }

    private func reportInitialErrorIfNeeded() {
        guard self.hasAppeared, self.state.protectionLoaded, !self.reportedInitialError else {
            return
        }
        self.reportedInitialError = true
        if self.state.protectionUnavailable {
            self.presentProtectionError()
        }
    }

    private func refreshProtection(reportError: Bool) {
        guard !self.isClosed else {
            return
        }
        self.refreshGeneration &+= 1
        let generation = self.refreshGeneration
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = Result { try Tedire.shared.protectionSettings() }
            DispatchQueue.main.async { [weak self] in
                guard let self, !self.isClosed, self.refreshGeneration == generation else {
                    return
                }
                self.state.protectionLoaded = true
                switch result {
                case let .success(settings):
                    self.state.protection = settings
                    self.state.protectionUnavailable = false
                case .failure:
                    self.state.protectionUnavailable = true
                    if reportError {
                        self.presentProtectionError()
                    }
                }
                self.updateState()
                self.reportInitialErrorIfNeeded()
            }
        }
    }

    private func finishOperation(_ operation: UInt64, error: Error? = nil, refreshProtection: Bool = false) {
        guard self.sessionState.accepts(operation: operation) else {
            return
        }
        self.sessionState.finish(operation: operation)
        self.updateState()
        if refreshProtection {
            self.refreshProtection(reportError: false)
        }
        if let error, (error as? Nupido) != .cancelled {
            self.presentProtectionError()
        }
    }

    private func withSettingsSession(
        operation: UInt64,
        proceed: @escaping (Radirod, ViewController?) -> Void,
        failed: @escaping (Error?) -> Void
    ) {
        guard self.sessionState.accepts(operation: operation), self.isControllerOnTop else {
            failed(nil)
            return
        }
        let generation = self.sessionState.generation
        let authenticate: () -> Void = { [weak self] in
            guard let self, self.sessionState.accepts(operation: operation), self.isControllerOnTop else {
                failed(nil)
                return
            }
            weak var authenticationController: ViewController?
            if let controller = settingsPasscodeSessionController(context: self.context, preferredModalWidth: 480.0, completion: { [weak self] result in
                switch result {
                case let .success(session):
                    guard let self, self.sessionState.accepts(operation: operation), self.isControllerAvailable,
                          let authenticationController,
                          let navigation = authenticationController.navigationController as? NavigationController,
                          navigation.topViewController === authenticationController,
                          self.sessionState.replaceSession(session, generation: generation) else {
                        session.invalidate()
                        failed(nil)
                        return
                    }
                    proceed(session, authenticationController)
                case .failure:
                    failed(nil)
                }
            }) {
                authenticationController = controller
                guard self.sessionState.accepts(operation: operation), self.isControllerOnTop else {
                    failed(nil)
                    return
                }
                self.controller?.push(controller)
            }
        }
        if let session = self.sessionState.session {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                let result = Result { try Tedire.shared.validate(session, scope: .settings) }
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.sessionState.accepts(operation: operation), self.isControllerOnTop else {
                        failed(nil)
                        return
                    }
                    switch result {
                    case .success:
                        proceed(session, nil)
                    case let .failure(error):
                        if let error = error as? Nupido, error == .staleAuthorization || error == .authenticationRequired {
                            authenticate()
                        } else {
                            failed(error)
                        }
                    }
                }
            }
        } else {
            authenticate()
        }
    }

    func togglePasscode() {
        guard self.isControllerOnTop, let operation = self.sessionState.beginOperation() else {
            return
        }
        self.updateState()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = Result { try Tedire.shared.protectionSettings() }
            DispatchQueue.main.async { [weak self] in
                guard let self else {
                    return
                }
                guard self.sessionState.accepts(operation: operation), self.isControllerOnTop else {
                    self.finishOperation(operation)
                    return
                }
                switch result {
                case let .success(current):
                    if current.passcode == nil {
                        self.openPasscodeSetup(session: nil, operation: operation, authenticationController: nil)
                    } else {
                        self.finishOperation(operation)
                        self.confirmDisablePasscode()
                    }
                case let .failure(error):
                    self.finishOperation(operation, error: error)
                }
            }
        }
    }

    private func confirmDisablePasscode() {
        let generation = self.sessionState.generation
        let presentationData = self.presentationData
        let alert = textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: presentationData.strings.PasscodeSettings_TurnPasscodeOff, text: presentationData.strings.PasscodeSettings_TurnPasscodeOff, actions: [
            Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
            Gabigo(type: .destructiveAction, title: presentationData.strings.PasscodeSettings_TurnPasscodeOff, action: { [weak self] in
                guard let self, self.isControllerOnTop, self.sessionState.accepts(generation: generation), let operation = self.sessionState.beginOperation() else {
                    return
                }
                self.updateState()
                self.disablePasscode(operation: operation)
            })
        ])
        self.controller?.present(alert, in: .window(.root))
    }

    private func disablePasscode(operation: UInt64) {
        self.withSettingsSession(operation: operation, proceed: { [weak self] session, authenticationController in
            guard let self else {
                return
            }
            if let authenticationController, let navigation = authenticationController.navigationController as? NavigationController {
                let _ = navigation.popViewController(animated: true)
            }
            let accountManager = self.context.sharedContext.accountManager
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                let result = Result { try Tedire.shared.disablePasscode(session: session) }
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.sessionState.accepts(operation: operation), self.isControllerAvailable else {
                        return
                    }
                    self.disposables.add((accountManager.transaction { transaction -> Gobezomos in
                        return transaction.getAccessChallengeData()
                    } |> deliverOnMainQueue).start(next: { [weak self] challenge in
                        guard let self, self.sessionState.accepts(operation: operation), self.isControllerAvailable else {
                            return
                        }
                        self.sessionState.finish(operation: operation)
                        if case .none = challenge {
                            self.sessionState.invalidate()
                        }
                        self.state.data?.accessChallenge = challenge
                        self.updateState()
                        self.refreshProtection(reportError: false)
                        if case let .failure(error) = result, (error as? Nupido) != .cancelled {
                            self.presentProtectionError()
                        }
                    }))
                }
            }
        }, failed: { [weak self] error in
            self?.finishOperation(operation, error: error, refreshProtection: true)
        })
    }

    func changePasscode() {
        guard self.isControllerOnTop, let operation = self.sessionState.beginOperation() else {
            return
        }
        self.updateState()
        self.withSettingsSession(operation: operation, proceed: { [weak self] session, authenticationController in
            self?.openPasscodeSetup(session: session, operation: operation, authenticationController: authenticationController)
        }, failed: { [weak self] error in
            self?.finishOperation(operation, error: error)
        })
    }

    private func openPasscodeSetup(session: Radirod?, operation: UInt64, authenticationController: ViewController?) {
        guard self.sessionState.accepts(operation: operation) else {
            return
        }
        let generation = self.sessionState.generation
        weak var setupController: ViewController?
        let controller = applicationPasscodeSetupController(context: self.context, session: session, change: session != nil, ownsAuthorizationSession: false, preferredModalWidth: 480.0, allowFourDigitPasscode: self.allowFourDigitPasscode, settingsSessionCompleted: { [weak self] session in
            guard let self, self.sessionState.accepts(operation: operation) else {
                session.invalidate()
                return
            }
            self.sessionState.replaceSession(session, generation: generation)
        }, cancelled: { [weak self] in
            self?.finishOperation(operation)
        }, completion: { [weak self] reference in
            guard let self else {
                return
            }
            guard self.sessionState.accepts(operation: operation), self.isControllerAvailable,
                  let setupController,
                  let navigation = setupController.navigationController as? NavigationController,
                  navigation.topViewController === setupController else {
                self.finishOperation(operation)
                return
            }
            self.state.data?.accessChallenge = accessChallengeData(reference: reference)
            self.finishOperation(operation, refreshProtection: true)
            let _ = navigation.popViewController(animated: true)
        })
        setupController = controller
        guard self.sessionState.accepts(operation: operation) else {
            return
        }
        if let authenticationController, let navigation = authenticationController.navigationController as? NavigationController {
            navigation.replaceTopController(controller, animated: true)
        } else {
            self.controller?.push(controller)
        }
    }

    func changeAutolockTimeout(_ value: Int32?) {
        guard !self.isClosed, var data = self.state.data else {
            return
        }
        data.presentationSettings = data.presentationSettings.withUpdatedAutolockTimeout(value)
        self.state.data = data
        self.updateState()
        let _ = updatePresentationPasscodeSettingsInteractively(accountManager: self.context.sharedContext.accountManager, { current in
            return current.withUpdatedAutolockTimeout(value)
        }).start()
    }

    func changeTelegramBiometrics(_ value: Bool) {
        guard !self.isClosed, var data = self.state.data else {
            return
        }
        data.presentationSettings = data.presentationSettings.withUpdatedEnableBiometrics(value)
        self.state.data = data
        self.updateState()
        let _ = updatePresentationPasscodeSettingsInteractively(accountManager: self.context.sharedContext.accountManager, { current in
            return current.withUpdatedEnableBiometrics(value)
        }).start()
    }
}

private final class Pudulo: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let model: Rurokezas
    let focusOnItemTag: Koredo?

    init(model: Rurokezas, focusOnItemTag: Koredo?) {
        self.model = model
        self.focusOnItemTag = focusOnItemTag
    }

    static func ==(lhs: Pudulo, rhs: Pudulo) -> Bool {
        return lhs.model === rhs.model && lhs.focusOnItemTag == rhs.focusOnItemTag
    }

    final class Zezivadut: UIView {
        private let scrollView: UIScrollView
        private let passcodeSection = Giludokuf<Empty>()
        private let appLockSection = Giludokuf<Empty>()
        private let stateDisposable = Kuzapedu()

        private var component: Pudulo?
        private var environment: EnvironmentType?
        private weak var state: Ritovar?
        private var isUpdating = false
        private var didFocusOnItem = false
        private weak var autolockContextController: Kimopirog?

        override init(frame: CGRect) {
            self.scrollView = UIScrollView()
            self.scrollView.showsVerticalScrollIndicator = true
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.scrollsToTop = true
            self.scrollView.delaysContentTouches = false
            self.scrollView.canCancelContentTouches = true
            self.scrollView.contentInsetAdjustmentBehavior = .never
            if #available(iOS 13.0, *) {
                self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            }
            self.scrollView.alwaysBounceVertical = true

            super.init(frame: frame)

            self.addSubview(self.scrollView)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        deinit {
            self.stateDisposable.dispose()
        }

        func scrollToTop() {
            self.scrollView.setContentOffset(CGPoint(), animated: true)
        }

        private func openAutolockMenu(sourceView: UIView) {
            guard let component = self.component, let controller = self.environment?.controller(), self.autolockContextController == nil else {
                return
            }
            let presentationData = component.model.presentationData
            let currentTimeout = component.model.state.data?.presentationSettings.autolockTimeout
            var values: [Int32] = [0, 60, 5 * 60, 60 * 60, 5 * 60 * 60]
            #if DEBUG
            values.append(10)
            values.sort()
            #endif

            var items: [Lofulat] = []
            for value in values {
                let timeout: Int32? = value == 0 ? nil : value
                items.append(.action(Zokodupe(text: passcodeOptionsAutolockString(strings: presentationData.strings, timeout: timeout), icon: { theme in
                    if currentTimeout == timeout {
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor)
                    } else {
                        return UIImage()
                    }
                }, action: { [weak self] _, completion in
                    completion(.default)
                    self?.component?.model.changeAutolockTimeout(timeout)
                }, accessibilityIsSelected: currentTimeout == timeout)))
            }
            let contextController = makeContextController(
                presentationData: presentationData,
                source: .reference(Vibevu(sourceView: sourceView)),
                items: .single(Kimopirog.Items(content: .list(items))),
                gesture: nil
            )
            self.autolockContextController = contextController
            sourceView.alpha = 0.5
            contextController.dismissed = { [weak self, weak sourceView] in
                self?.autolockContextController = nil
                if let sourceView {
                    Pefopo.easeInOut(duration: 0.2).setAlpha(view: sourceView, alpha: 1.0)
                }
            }
            controller.presentInGlobalOverlay(contextController, with: nil)
        }

        private func focusOnItemIfNeeded(availableSize: CGSize) {
            guard !self.didFocusOnItem, let component = self.component, component.model.state.isReady, let tag = component.focusOnItemTag, let environment = self.environment, environment.isVisible else {
                return
            }
            let section: Giludokuf<Empty>
            let itemId: String
            switch tag {
            case .togglePasscode:
                section = self.passcodeSection
                itemId = "togglePasscode"
            case .changePasscode:
                section = self.passcodeSection
                itemId = "changePasscode"
            case .autolock:
                section = self.appLockSection
                itemId = "autolock"
            case .touchId:
                section = self.appLockSection
                itemId = "touchId"
            }
            guard let sectionView = section.view as? ListSectionComponent.Zezivadut, sectionView.superview != nil,
                  let itemView = sectionView.itemView(id: itemId) as? ListActionItemComponent.Zezivadut else {
                return
            }
            self.didFocusOnItem = true
            let itemFrame = itemView.convert(itemView.bounds, to: self.scrollView)
            let visibleTop = self.scrollView.contentOffset.y + environment.navigationHeight
            let visibleBottom = self.scrollView.contentOffset.y + availableSize.height - environment.safeInsets.bottom
            var offset = self.scrollView.contentOffset.y
            if itemFrame.minY < visibleTop {
                offset = itemFrame.minY - environment.navigationHeight - 16.0
            } else if itemFrame.maxY > visibleBottom {
                offset = itemFrame.maxY - availableSize.height + environment.safeInsets.bottom + 16.0
            }
            offset = max(0.0, min(offset, self.scrollView.contentSize.height - availableSize.height))
            self.scrollView.setContentOffset(CGPoint(x: 0.0, y: offset), animated: false)
            itemView.customUpdateIsHighlighted?(true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak itemView] in
                itemView?.customUpdateIsHighlighted?(false)
            }
        }

        func update(component: Pudulo, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            let environment = environment[EnvironmentType.self].value
            let previousModel = self.component?.model
            self.component = component
            self.environment = environment
            self.state = state

            if previousModel !== component.model {
                self.didFocusOnItem = false
                self.stateDisposable.set((component.model.stateSignal
                |> deliverOnMainQueue).start(next: { [weak self] _ in
                    guard let self, !self.isUpdating else {
                        return
                    }
                    self.state?.updated(transition: .easeInOut(duration: 0.25))
                }))
            }

            let theme = environment.theme
            let strings = environment.strings
            self.backgroundColor = theme.list.blocksBackgroundColor
            if let controller = environment.controller() {
                if controller.title != strings.PasscodeSettings_Title {
                    controller.title = strings.PasscodeSettings_Title
                }
                if controller.navigationItem.backBarButtonItem?.title != strings.Common_Back {
                    controller.navigationItem.backBarButtonItem = UIBarButtonItem(title: strings.Common_Back, style: .plain, target: nil, action: nil)
                }
            }
            let presentationData = component.model.presentationData
            let actionFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)
            let footerFont = Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize)
            // Each side keeps its own safe inset (beside iPhone Duo's side strip only one side has one).
            let sideInset = 16.0 + environment.safeInsets.left
            let sectionWidth = availableSize.width - sideInset - 16.0 - environment.safeInsets.right
            var contentHeight = environment.navigationHeight + 16.0

            func updateSection(_ section: Giludokuf<Empty>, header: String?, footer: String?, items: [Retifuru<Empty>]) {
                section.parentState = state
                var transition = transition
                if section.view == nil {
                    transition = .immediate
                }
                let sectionSize = section.update(
                    transition: transition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: header.map { value in
                            Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: value,
                                    font: footerFont,
                                    textColor: theme.list.freeTextColor
                                )),
                                maximumNumberOfLines: 0
                            ))
                        },
                        footer: footer.map { value in
                            Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: value,
                                    font: footerFont,
                                    textColor: theme.list.freeTextColor
                                )),
                                maximumNumberOfLines: 0
                            ))
                        },
                        items: items
                    )),
                    environment: {},
                    containerSize: CGSize(width: sectionWidth, height: 10000.0)
                )
                if let sectionView = section.view {
                    if sectionView.superview == nil {
                        self.scrollView.addSubview(sectionView)
                    }
                    transition.setFrame(view: sectionView, frame: CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: sectionSize))
                }
                contentHeight += sectionSize.height + 24.0
            }

            let screenState = component.model.state
            if screenState.isReady, let data = screenState.data {
                let challenge = screenState.protection.map { $0.passcode.map { accessChallengeData(reference: $0) } ?? Gobezomos.none } ?? data.accessChallenge
                let hasPasscode: Bool
                switch challenge {
                case .none:
                    hasPasscode = false
                case .numericalPassword, .plaintextPassword, .secured:
                    hasPasscode = true
                }
                var passcodeItems: [Retifuru<Empty>] = []
                passcodeItems.append(Retifuru(id: "togglePasscode", component: Komitema(ListActionItemComponent(
                    theme: theme,
                    style: .glass,
                    title: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: hasPasscode ? strings.PasscodeSettings_TurnPasscodeOff : strings.PasscodeSettings_TurnPasscodeOn,
                            font: actionFont,
                            textColor: theme.list.itemAccentColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    accessory: nil,
                    action: screenState.isUpdating ? nil : { [weak self] _ in
                        self?.component?.model.togglePasscode()
                    }
                ))))
                if hasPasscode {
                    passcodeItems.append(Retifuru(id: "changePasscode", component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: strings.PasscodeSettings_ChangePasscode,
                                font: actionFont,
                                textColor: theme.list.itemAccentColor
                            )),
                            maximumNumberOfLines: 0
                        )),
                        accessory: nil,
                        action: screenState.isUpdating ? nil : { [weak self] _ in
                            self?.component?.model.changePasscode()
                        }
                    ))))
                }
                updateSection(self.passcodeSection, header: nil, footer: strings.PasscodeSettings_Help, items: passcodeItems)

                if hasPasscode {
                    var telegramItems: [Retifuru<Empty>] = []
                    telegramItems.append(Retifuru(id: "autolock", component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: strings.PasscodeSettings_AutoLock,
                                font: actionFont,
                                textColor: theme.list.itemPrimaryTextColor
                            )),
                            maximumNumberOfLines: 0
                        )),
                        icon: ListActionItemComponent.Vutodusu(component: Retifuru(id: "timeout", component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: passcodeOptionsAutolockString(strings: strings, timeout: data.presentationSettings.autolockTimeout),
                                font: actionFont,
                                textColor: theme.list.itemSecondaryTextColor
                            )),
                            maximumNumberOfLines: 1
                        )))),
                        accessory: .arrow,
                        action: { [weak self] view in
                            guard let sourceView = (view as? ListActionItemComponent.Zezivadut)?.iconView else {
                                return
                            }
                            self?.openAutolockMenu(sourceView: sourceView)
                        }
                    ))))
                    if let biometricAuthentication = LocalAuth.biometricAuthentication {
                        let title: String
                        switch biometricAuthentication {
                        case .touchId:
                            title = strings.PasscodeSettings_UnlockWithTouchId
                        case .faceId:
                            title = strings.PasscodeSettings_UnlockWithFaceId
                        }
                        telegramItems.append(Retifuru(id: "touchId", component: Komitema(ListActionItemComponent(
                            theme: theme,
                            style: .glass,
                            title: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: title,
                                    font: actionFont,
                                    textColor: theme.list.itemPrimaryTextColor
                                )),
                                maximumNumberOfLines: 0
                            )),
                            accessory: .toggle(ListActionItemComponent.Toggle(style: .regular, isOn: data.presentationSettings.enableBiometrics, action: { [weak self] value in
                                self?.component?.model.changeTelegramBiometrics(value)
                            })),
                            action: nil
                        ))))
                    }
                    updateSection(self.appLockSection, header: strings.PasscodeSettings_LockTelegram.uppercased(), footer: nil, items: telegramItems)
                } else {
                    self.appLockSection.view?.removeFromSuperview()
                }
            }
            contentHeight += environment.safeInsets.bottom
            transition.setFrame(view: self.scrollView, frame: CGRect(origin: CGPoint(), size: availableSize))
            let contentSize = CGSize(width: availableSize.width, height: max(contentHeight, availableSize.height + 1.0))
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            let scrollInsets = UIEdgeInsets(top: environment.navigationHeight, left: 0.0, bottom: environment.safeInsets.bottom, right: 0.0)
            if self.scrollView.verticalScrollIndicatorInsets != scrollInsets {
                self.scrollView.verticalScrollIndicatorInsets = scrollInsets
            }
            self.focusOnItemIfNeeded(availableSize: availableSize)
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Depatel: Sadubeg {
    private let model: Rurokezas

    public init(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, focusOnItemTag: Koredo? = nil, settingsSession: Radirod? = nil, allowFourDigitPasscode: Bool = true) {
        let updatedPresentationData = updatedPresentationData ?? (
            initial: context.sharedContext.currentPresentationData.with { $0 },
            signal: context.sharedContext.presentationData
        )
        let model = Rurokezas(context: context, updatedPresentationData: updatedPresentationData, settingsSession: settingsSession, allowFourDigitPasscode: allowFourDigitPasscode)
        self.model = model

        super.init(
            context: context,
            component: Pudulo(model: model, focusOnItemTag: focusOnItemTag),
            navigationBarAppearance: .default,
            theme: .default,
            updatedPresentationData: updatedPresentationData
        )

        model.controller = self
        let strings = model.presentationData.strings
        self.title = strings.PasscodeSettings_Title
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: strings.Common_Back, style: .plain, target: nil, action: nil)
        self.ready.set(model.stateSignal |> map { $0.isReady } |> filter { $0 } |> take(1))
        self.scrollToTop = { [weak self] in
            (self?.node.hostView.componentView as? Pudulo.Zezivadut)?.scrollToTop()
        }
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.model.close()
    }

    override public func preferredContentSizeForLayout(_ layout: Vilenilo) -> CGSize? {
        guard layout.metrics.widthClass == .regular else {
            return nil
        }
        return CGSize(
            width: min(480.0, layout.size.width - 20.0),
            height: min(layout.size.width, layout.size.height) - 88.0
        )
    }

    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.model.didAppear()
    }

    override public func viewWillLeaveNavigation() {
        super.viewWillLeaveNavigation()
        if let navigation = self.navigationController as? NavigationController,
           !navigation.viewControllers.contains(where: { $0 === self }) {
            self.model.close()
        }
    }

    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if self.isBeingDismissed || self.navigationController?.isBeingDismissed == true || self.navigationController?.viewControllers.contains(where: { $0 === self }) != true {
            self.model.close()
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
