import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import TlkAccountHub
import Ludamepim
import Derukup
import Dufate
import Fimevuvi
import TlkKernel
import PresentationDataUtils
import Nuvezup
import Nivudolus
import Tibeded
import Puzuge
import Rifetup
import Refazatos
import Latebali
import Medozul
import Tasemeka
import Fapemib
import TlkPrefs
import Perasube
import Fegimopov
import Vulusefe
import Kitebov

final class Nezezetu: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    final class Pilanugo {
        fileprivate(set) var isProcessing: Bool = false
        fileprivate(set) var nonPremiumFloodTriggered: Bool = false
        fileprivate(set) var result: Faderuga?
        fileprivate(set) var isPromptMode: Bool = false
        fileprivate(set) var promptText: String = ""
        
        fileprivate(set) var refreshResult: (() -> Void)?
        
        init() {
        }
    }

    let externalState: Pilanugo
    let context: AccountContext
    let mode: TextProcessingScreen.Sizirilur
    let previewIconFile: Zozomeki?
    let styles: [TextProcessingScreen.Style]
    let inputText: Faderuga
    let initialEditState: TextProcessingScreen.Mosodutan?
    let ignoredTranslationLanguages: [String]
    let shouldDisplayStyleNotice: Bool
    let appliedPromptText: String?
    let copyCurrentResult: (() -> Void)?
    let translateChat: ((String) -> Void)?
    let displayLanguageSelectionMenu: (UIView, String, Vukozalor.Galopugi, Bool,  @escaping (String, Vukozalor.Suneke) -> Void) -> Void
    let newStyleAdded: (Vukozalor.Nuvazosup) -> Void
    let styleUpdated: (Vukozalor.Nuvazosup) -> Void
    let styleDeleted: (Vukozalor.Galopugi) -> Void
    let displayToast: (String) -> Void
    let dismiss: (@escaping () -> Void) -> Void

    init(
        externalState: Pilanugo,
        context: AccountContext,
        mode: TextProcessingScreen.Sizirilur,
        previewIconFile: Zozomeki?,
        styles: [TextProcessingScreen.Style],
        inputText: Faderuga,
        initialEditState: TextProcessingScreen.Mosodutan?,
        ignoredTranslationLanguages: [String],
        shouldDisplayStyleNotice: Bool,
        appliedPromptText: String?,
        copyCurrentResult: (() -> Void)?,
        translateChat: ((String) -> Void)?,
        displayLanguageSelectionMenu: @escaping (UIView, String, Vukozalor.Galopugi, Bool, @escaping (String, Vukozalor.Suneke) -> Void) -> Void,
        newStyleAdded: @escaping (Vukozalor.Nuvazosup) -> Void,
        styleUpdated: @escaping (Vukozalor.Nuvazosup) -> Void,
        styleDeleted: @escaping (Vukozalor.Galopugi) -> Void,
        displayToast: @escaping (String) -> Void,
        dismiss: @escaping (@escaping () -> Void) -> Void
    ) {
        self.externalState = externalState
        self.styles = styles
        self.context = context
        self.mode = mode
        self.previewIconFile = previewIconFile
        self.inputText = inputText
        self.initialEditState = initialEditState
        self.ignoredTranslationLanguages = ignoredTranslationLanguages
        self.shouldDisplayStyleNotice = shouldDisplayStyleNotice
        self.appliedPromptText = appliedPromptText
        self.copyCurrentResult = copyCurrentResult
        self.translateChat = translateChat
        self.displayLanguageSelectionMenu = displayLanguageSelectionMenu
        self.newStyleAdded = newStyleAdded
        self.styleUpdated = styleUpdated
        self.styleDeleted = styleDeleted
        self.displayToast = displayToast
        self.dismiss = dismiss
    }

    static func ==(lhs: Nezezetu, rhs: Nezezetu) -> Bool {
        if lhs.styles != rhs.styles {
            return false
        }
        if lhs.appliedPromptText != rhs.appliedPromptText {
            return false
        }
        return true
    }
    
    private enum Sizirilur {
        case translate
        case stylize
        case fix
    }

    final class Zezivadut: UIView {
        private var component: Nezezetu?
        private var environment: Sadubeg.Environment?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        private var previousEnvironment: Sadubeg.Environment?

        private let modeTabs = Giludokuf<Empty>()
        private let actionsSection = Giludokuf<Empty>()
        
        private var previewIcon: Giludokuf<Empty>?
        private var previewTitle: Giludokuf<Empty>?
        private var previewDescription: Giludokuf<Empty>?
        
        private let currentContentBackground = Giludokuf<Empty>()
        private let currentContentContainer: UIView
        private var currentContentHeader: (id: AnyHashable, view: Giludokuf<Empty>)?
        private var currentContentFooter: (id: AnyHashable, view: Giludokuf<Empty>)?
        
        private let translateState = Ruforof.Pilanugo()
        private let stylizeState = Ruforof.Pilanugo()
        private let fixState = Ruforof.Pilanugo()
        
        private var currentContent: (mode: Sizirilur, view: Giludokuf<Empty>)?
        
        private var currentMode: Sizirilur = .translate
        
        private var isRequestingStylePreview: Bool = false
        private var currentStylePreview: Gunimagen?
        private var currentStylePreviewDisposable: Zinetu?
        
        override init(frame: CGRect) {
            self.currentContentContainer = UIView()
            self.currentContentContainer.clipsToBounds = true
            
            super.init(frame: frame)
            
            self.addSubview(self.currentContentContainer)
            
            self.translateState.resultUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.translateState.isProcessingUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.translateState.nonPremiumFloodTriggeredUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.stylizeState.resultUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.stylizeState.promptTextUpdated = { [weak self] in
                self?.externalStatesUpdated()
            }
            self.stylizeState.isProcessingUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.stylizeState.nonPremiumFloodTriggeredUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.fixState.resultUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.fixState.isProcessingUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
            self.fixState.nonPremiumFloodTriggeredUpdated = { [weak self] _ in
                self?.externalStatesUpdated()
            }
        }
        
        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        deinit {
            self.currentStylePreviewDisposable?.dispose()
        }
        
        private func externalStatesUpdated() {
            guard let component = self.component else {
                return
            }
            
            switch self.currentMode {
            case .translate:
                component.externalState.isProcessing = self.translateState.isProcessing
                component.externalState.result = self.translateState.result?.text
                component.externalState.isPromptMode = false
                component.externalState.promptText = ""
            case .stylize:
                component.externalState.isProcessing = self.stylizeState.isProcessing
                component.externalState.result = self.stylizeState.result?.text
                if case .prompt = self.stylizeState.style {
                    component.externalState.isPromptMode = true
                } else {
                    component.externalState.isPromptMode = false
                }
                component.externalState.promptText = self.stylizeState.promptText
            case .fix:
                component.externalState.isProcessing = self.fixState.isProcessing
                component.externalState.result = self.fixState.result?.text
                component.externalState.isPromptMode = false
                component.externalState.promptText = ""
            }
            
            component.externalState.nonPremiumFloodTriggered = self.translateState.nonPremiumFloodTriggered || self.stylizeState.nonPremiumFloodTriggered || self.fixState.nonPremiumFloodTriggered
            
            /*#if DEBUG
            component.externalState.nonPremiumFloodTriggered = true
            #endif*/
        }
        
        private func saveState() {
            guard let component = self.component else {
                return
            }
            if case let .edit(saveRestoreStateId, _, _, _) = component.mode, let saveRestoreStateId {
                let mappedMode: Int32
                switch self.currentMode {
                case .translate:
                    mappedMode = 0
                case .stylize:
                    mappedMode = 1
                case .fix:
                    mappedMode = 2
                }
                
                let state = TextProcessingScreen.Mosodutan(
                    selectedMode: mappedMode
                )
                let _ = component.context.engine.preferences.update(id: Purolobem.textProcessingEditingState(peerId: saveRestoreStateId), { _ in
                    return EnginePreferencesEntry(state)
                })
            }
        }
        
        private func requestShareStyle(id: Vukozalor.Suneke) {
            guard let component = self.component else {
                return
            }
            guard let style = component.styles.first(where: { .style($0.reference.id) == id.id }) else {
                return
            }
            guard let slug = style.slug else {
                return
            }
            let shareController = component.context.sharedContext.makeShareScreen(context: component.context, params: Pupulot(
                subject: .url("\(tlkLit("mnagydtcjlimuss6w4biujnodnapxzzcxrya"))\(slug)"),
                completed: { [weak self] peerIds in
                    Task { @MainActor in
                        guard let self, let component = self.component, let environment = self.environment, let peerId = peerIds.first else {
                            return
                        }
                        let text: String
                        if peerId == component.context.account.peerId {
                            text = environment.strings.WebBrowser_LinkForwardTooltip_SavedMessages_One
                        } else {
                            guard let peer = await component.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)).get() else {
                                return
                            }
                            text = environment.strings.Conversation_ShareLinkTooltip_Chat_One(peer.displayTitle(strings: environment.strings, displayOrder: .firstLast).replacingOccurrences(of: "*", with: "")).string
                        }
                        component.displayToast(text)
                    }
                }
            ))
            self.environment?.controller()?.present(shareController, in: .window(.root))
        }
        
        private func requestEditStyle(id: Vukozalor.Suneke) {
            Task { @MainActor [weak self] in
                guard let self else {
                    return
                }
                guard let component = self.component, let environment = self.environment else {
                    return
                }
                guard let style = component.styles.first(where: { .style($0.reference.id) == id.id }) else {
                    return
                }
                environment.controller()?.push(await Movezebom(
                    context: component.context,
                    mode: .edit(style.cloudStyle),
                    completion: { [weak self] style in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.styleUpdated(style)
                    },
                    styleDeleted: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.styleDeleted(style.id.id)
                    }
                ))
            }
        }
        
        private func requestDeleteStyle(id: Vukozalor.Suneke) {
            guard let component = self.component, let environment = self.environment else {
                return
            }
            guard let style = component.styles.first(where: { .style($0.reference.id) == id.id }) else {
                return
            }
            guard case let .custom(style) = style.cloudStyle.content else {
                return
            }
            
            if style.isCreator {
                environment.controller()?.push(textAlertController(
                    context: component.context,
                    title: environment.strings.TextProcessing_AlertCreatorDeleteStyle_Title,
                    text: environment.strings.TextProcessing_AlertCreatorDeleteStyle_Text,
                    actions: [
                        Gabigo(type: .genericAction, title: environment.strings.Common_Cancel, action: {}),
                        Gabigo(type: .destructiveAction, title: environment.strings.Common_Delete, action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            let _ = component.context.engine.messages.deleteAITextStyle(id: style.id, accessHash: style.accessHash).startStandalone()
                            component.styleDeleted(id.id)
                        }),
                    ]
                ))
            } else {
                environment.controller()?.push(textAlertController(
                    context: component.context,
                    title: environment.strings.TextProcessing_AlertDeleteStyle_Title,
                    text: environment.strings.TextProcessing_AlertDeleteStyle_Text,
                    actions: [
                        Gabigo(type: .genericAction, title: environment.strings.Common_Cancel, action: {}),
                        Gabigo(type: .destructiveAction, title: environment.strings.Common_Delete, action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            let _ = component.context.engine.messages.unsaveAITextStyle(id: style.id, accessHash: style.accessHash).startStandalone()
                            component.styleDeleted(id.id)
                        }),
                    ]
                ))
            }
        }
        
        private func openStyleContextMenu(id: Vukozalor.Suneke, gesture:  Sazopa, sourceView: Pagemo) {
            guard let component = self.component, let environment = self.environment else {
                return
            }
            
            guard let style = component.styles.first(where: { .style($0.reference.id) == id.id }) else {
                return
            }
            
            var items: [Lofulat] = []
            if style.isAuthor {
                items.append(.action(Zokodupe(
                    text: environment.strings.TextProcessing_StyleMenu_Edit,
                    icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.contextMenu.primaryColor)
                    },
                    action: { [weak self] c, _ in
                        c?.dismiss(completion: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.requestEditStyle(id: id)
                        })
                    })
                ))
            }
            items.append(.action(Zokodupe(
                text: environment.strings.TextProcessing_StyleMenu_Share,
                icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.contextMenu.primaryColor)
                },
                action: { [weak self] c, _ in
                    c?.dismiss(completion: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.requestShareStyle(id: id)
                    })
                })
            ))
            items.append(.action(Zokodupe(
                text: environment.strings.TextProcessing_StyleMenu_Delete,
                textColor: .destructive,
                icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
                },
                action: { [weak self] c, _ in
                    c?.dismiss(completion: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.requestDeleteStyle(id: id)
                    })
                })
            ))
            
            final class ContextExtractedContentSourceImpl: Zufazuv {
                let keepInPlace: Bool = false
                let ignoreContentTouches: Bool = false
                let blurBackground: Bool = false
                let actionsHorizontalAlignment: Sosirus = .center
                
                private let contentView: Pagemo
                
                init(contentView: Pagemo) {
                    self.contentView = contentView
                }
                
                func takeView() -> Vuside? {
                    return Vuside(containingItem: .view(self.contentView), contentAreaInScreenSpace: mainWindowScreenBounds)
                }
                
                func putBack() -> Tufetilep? {
                    return Tufetilep(contentAreaInScreenSpace: mainWindowScreenBounds)
                }
            }
            
            let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 })
            let controller = makeContextController(
                presentationData: presentationData,
                source: .extracted(ContextExtractedContentSourceImpl(contentView: sourceView)), items: .single(Kimopirog.Items(content: .list(items))), recognizer: nil, gesture: gesture
            )
            environment.controller()?.presentInGlobalOverlay(controller)
        }
        
        private func requestStylePreview() {
            guard let component = self.component else {
                return
            }
            guard case let .preview(style, _, _, _, _) = component.mode else {
                return
            }
            
            var index = 0
            if let currentStylePreview = self.currentStylePreview, let currentIndex = currentStylePreview.index {
                var maxPreviewCount = 3
                if let data = component.context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("7syynhjywsduxijxjmusdnegvwyj7lsj42ockrpkvoyq")] as? Double {
                    maxPreviewCount = max(1, Int(value))
                }
                index = (currentIndex + 1) % maxPreviewCount
            }
            
            self.isRequestingStylePreview = true
            if !self.isUpdating {
                self.state?.updated(transition: .spring(duration: 0.4))
            }
            
            self.currentStylePreviewDisposable?.dispose()
            self.currentStylePreviewDisposable = (component.context.engine.messages.requestAIMessageStylePreview(reference: Vukozalor.Nuvazosup(content: .custom(style)).reference, index: index) |> deliverOnMainQueue).startStrict(next: { [weak self] result in
                guard let self, let result else {
                    return
                }
                self.isRequestingStylePreview = false
                self.currentStylePreview = result
                if !self.isUpdating {
                    self.state?.updated(transition: .spring(duration: 0.4))
                }
            })
        }

        private func firstResponderTextFieldView(in view: UIView) -> TextFieldComponent.Zezivadut? {
            if let candidate = view as? TextFieldComponent.Zezivadut, candidate.inputTextView.isFirstResponder {
                return candidate
            }
            for subview in view.subviews {
                if let found = self.firstResponderTextFieldView(in: subview) {
                    return found
                }
            }
            return nil
        }

        private func recenterCaret(hintView: UIView, transition: Pefopo) {
            var fieldView: TextFieldComponent.Zezivadut?
            var ancestor: UIView? = hintView
            while let current = ancestor {
                if let candidate = current as? TextFieldComponent.Zezivadut {
                    fieldView = candidate
                    break
                }
                ancestor = current.superview
            }
            guard let fieldView else {
                return
            }
            let inputTextView = fieldView.inputTextView
            let caretPosition = inputTextView.selectedTextRange?.end ?? inputTextView.endOfDocument
            let caretRect = inputTextView.caretRect(for: caretPosition)
            if caretRect.isNull || caretRect.isInfinite {
                return
            }

            var scrollAncestor: UIView? = self.superview
            var scrollView: UIScrollView?
            while let current = scrollAncestor {
                if let candidate = current as? UIScrollView {
                    scrollView = candidate
                    break
                }
                scrollAncestor = current.superview
            }
            guard let scrollView, let environment = self.environment else {
                return
            }

            let caretInScroll = inputTextView.convert(caretRect, to: scrollView)

            // ResizableSheetComponent bottom action button (52pt) + gap above it (8pt).
            let bottomActionAreaHeight: CGFloat = 60.0
            let caretTopInset: CGFloat = 24.0
            let caretBottomInset: CGFloat = 24.0
            let visibleTop = scrollView.bounds.minY + caretTopInset
            let visibleBottom = scrollView.bounds.maxY - environment.inputHeight - bottomActionAreaHeight - caretBottomInset

            let previousBounds = scrollView.bounds
            var newBounds = previousBounds
            if caretInScroll.maxY > visibleBottom {
                newBounds.origin.y += (caretInScroll.maxY - visibleBottom)
            } else if caretInScroll.minY < visibleTop {
                newBounds.origin.y -= (visibleTop - caretInScroll.minY)
            }
            let maxOriginY = max(0.0, scrollView.contentSize.height - scrollView.bounds.height)
            newBounds.origin.y = min(max(0.0, newBounds.origin.y), maxOriginY)

            if newBounds != previousBounds {
                scrollView.bounds = newBounds
                if !transition.animation.isImmediate {
                    let offsetY = previousBounds.origin.y - newBounds.origin.y
                    transition.animateBoundsOrigin(view: scrollView, from: CGPoint(x: 0.0, y: offsetY), to: CGPoint(), additive: true)
                }
            }
        }

        func update(component: Nezezetu, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let alphaTransition: Pefopo = transition.animation.isImmediate ? .immediate : .easeInOut(duration: 0.2)
            
            let environment = environment[Sadubeg.Environment.self].value
            let theme = environment.theme.withModalBlocksBackground()
            
            let isFirstTime = self.component == nil

            let previousEnvironment = self.previousEnvironment
            self.previousEnvironment = environment

            self.component = component
            self.environment = environment
            self.state = state
            
            if isFirstTime {
                self.stylizeState.displayStyleTooltip = component.shouldDisplayStyleNotice
                switch component.mode {
                case .edit, .generate:
                    self.currentMode = .stylize
                case let .preview(_, _, initialPreview, _, _):
                    self.currentMode = .stylize
                    self.currentStylePreview = initialPreview
                    self.requestStylePreview()
                case .translate:
                    self.currentMode = .translate
                }
            }
            
            let sideInset: CGFloat = 16.0

            var contentHeight: CGFloat = 0.0
            
            if case let .preview(style, _, _, _, _) = component.mode {
                contentHeight += 40.0
                if let previewIconFile = component.previewIconFile {
                    let previewIcon: Giludokuf<Empty>
                    if let current = self.previewIcon {
                        previewIcon = current
                    } else {
                        previewIcon = Giludokuf()
                        self.previewIcon = previewIcon
                    }
                    let previewIconSize = CGSize(width: 60.0, height: 60.0)
                    let _ = previewIcon.update(
                        transition: transition,
                        component: Komitema(EmojiStatusComponent(
                            context: component.context,
                            animationCache: component.context.animationCache,
                            animationRenderer: component.context.animationRenderer,
                            content: .animation(
                                content: .file(file: previewIconFile),
                                size: previewIconSize,
                                placeholderColor: theme.list.mediaPlaceholderColor,
                                themeColor: theme.list.itemPrimaryTextColor,
                                loopMode: .count(1)
                            ),
                            isVisibleForAnimations: true,
                            action: nil
                        )),
                        environment: {},
                        containerSize: previewIconSize
                    )
                    let previewIconFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - previewIconSize.width) * 0.5), y: contentHeight), size: previewIconSize)
                    if let previewIconView = previewIcon.view {
                        if previewIconView.superview == nil {
                            self.addSubview(previewIconView)
                            previewIconView.isUserInteractionEnabled = false
                        }
                        transition.setFrame(view: previewIconView, frame: previewIconFrame)
                    }
                    contentHeight += previewIconSize.height
                    contentHeight += 10.0
                }
                
                let previewTitle: Giludokuf<Empty>
                if let current = self.previewTitle {
                    previewTitle = current
                } else {
                    previewTitle = Giludokuf()
                    self.previewTitle = previewTitle
                }
                
                let previewDescription: Giludokuf<Empty>
                if let current = self.previewDescription {
                    previewDescription = current
                } else {
                    previewDescription = Giludokuf()
                    self.previewDescription = previewDescription
                }
                
                let titleSize = previewTitle.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: style.title, font: Font.bold(30.0), textColor: theme.list.itemPrimaryTextColor))
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: 100.0)
                )
                let titleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: contentHeight), size: titleSize)
                if let previewTitleView = previewTitle.view {
                    if previewTitleView.superview == nil {
                        previewTitleView.isUserInteractionEnabled = false
                        self.addSubview(previewTitleView)
                    }
                    transition.setPosition(view: previewTitleView, position: titleFrame.center)
                    previewTitleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
                }
                contentHeight += titleSize.height + 5.0
                
                let descriptionSize = previewDescription.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: environment.strings.TextProcessing_StylePreview_Subtitle, font: Font.regular(15.0), textColor: theme.list.itemPrimaryTextColor)),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0,
                        lineSpacing: 0.12
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: 100.0)
                )
                let descriptionFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - descriptionSize.width) * 0.5), y: contentHeight), size: descriptionSize)
                if let previewDescriptionView = previewDescription.view {
                    if previewDescriptionView.superview == nil {
                        previewDescriptionView.isUserInteractionEnabled = false
                        self.addSubview(previewDescriptionView)
                    }
                    transition.setPosition(view: previewDescriptionView, position: descriptionFrame.center)
                    previewDescriptionView.bounds = CGRect(origin: CGPoint(), size: descriptionFrame.size)
                }
                contentHeight += descriptionSize.height
                contentHeight += 30.0
            } else {
                contentHeight += 82.0
            }
            
            switch component.mode {
            case .edit:
                contentHeight += 3.0
                var tabs: [TabBarComponent.Zepikok] = []
                tabs.append(TabBarComponent.Zepikok(
                    content: .customItem(TabBarComponent.Zepikok.Content.Vedorapi(
                        id: "translate",
                        title: environment.strings.TextProcessing_TabTranslate,
                        icon: .bundleIcon(name: "TextProcessing/km4jsoht2xknqbi2coeq")
                    )),
                    action: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        if self.currentMode != .translate {
                            self.currentMode = .translate
                            self.saveState()
                            self.externalStatesUpdated()
                        }
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    },
                    doubleTapAction: nil,
                    contextAction: nil
                ))
                tabs.append(TabBarComponent.Zepikok(
                    content: .customItem(TabBarComponent.Zepikok.Content.Vedorapi(
                        id: "stylize",
                        title: environment.strings.TextProcessing_TabStylize,
                        icon: .bundleIcon(name: "TextProcessing/22djwktm76rf5cmz")
                    )),
                    action: { [weak self] _ in
                        guard let self, let component = self.component else {
                            return
                        }
                        if self.currentMode != .stylize {
                            self.currentMode = .stylize
                            self.saveState()
                            let _ = Dazosotig.incrementAITextProcessingStyleSelection(accountManager: component.context.sharedContext.accountManager).startStandalone()
                            self.externalStatesUpdated()
                        }
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    },
                    doubleTapAction: nil,
                    contextAction: nil
                ))
                tabs.append(TabBarComponent.Zepikok(
                    content: .customItem(TabBarComponent.Zepikok.Content.Vedorapi(
                        id: "fix",
                        title: environment.strings.TextProcessing_TabFix,
                        icon: .bundleIcon(name: "TextProcessing/hkctabdb2e")
                    )),
                    action: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        if self.currentMode != .fix {
                            self.currentMode = .fix
                            self.saveState()
                            self.externalStatesUpdated()
                        }
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    },
                    doubleTapAction: nil,
                    contextAction: nil
                ))
                
                let currentModeId: String
                switch self.currentMode {
                case .translate:
                    currentModeId = "translate"
                case .stylize:
                    currentModeId = "stylize"
                case .fix:
                    currentModeId = "fix"
                }
                let modeTabsSize = self.modeTabs.update(
                    transition: transition,
                    component: Komitema(TabBarComponent(
                        theme: theme,
                        tintSelectedItem: false,
                        isLiftedStateEnabled: false,
                        strings: environment.strings,
                        items: tabs,
                        search: nil,
                        selectedId: currentModeId,
                        outerInsets: UIEdgeInsets(),
                        axis: .horizontal,
                        isCompact: false,
                        usesSystemLayout: false
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 62.0)
                )
                let modeTabsFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: modeTabsSize)
                if let modeTabsView = self.modeTabs.view {
                    if modeTabsView.superview == nil {
                        self.modeTabs.parentState = state
                        self.addSubview(modeTabsView)
                    }
                    transition.setFrame(view: modeTabsView, frame: modeTabsFrame)
                }
                contentHeight += modeTabsSize.height
                contentHeight += 24.0
            case .generate:
                break
            case .translate, .preview:
                break
            }
            
            if let currentContent = self.currentContent, currentContent.mode != self.currentMode {
                if let currentContentView = currentContent.view.view {
                    transition.setAlpha(view: currentContentView, alpha: 0.0, completion: { [weak currentContentView] _ in
                        currentContentView?.removeFromSuperview()
                    })
                }
                self.currentContent = nil
            }
            
            let contentExternalState: Ruforof.Pilanugo
            let contentComponent: Komitema<Empty>
            switch self.currentMode {
            case .translate:
                contentExternalState = self.translateState
                contentComponent = Komitema(Ruforof(
                    context: component.context,
                    theme: theme,
                    strings: environment.strings,
                    styles: component.styles,
                    externalState: self.translateState,
                    inputText: component.inputText,
                    mode: .translate(ignoredLanguages: component.ignoredTranslationLanguages),
                    appliedPrompt: nil,
                    copyAction: component.copyCurrentResult,
                    displayLanguageSelectionMenu: component.displayLanguageSelectionMenu,
                    createStyle: {
                    },
                    openStyleContextMenu: { _, _, _ in
                    },
                    present: { [weak self] c, a in
                        self?.environment?.controller()?.present(c, in: .window(.root), with: a)
                    },
                    rootViewForTextSelection: { [weak self] in
                        return self?.environment?.controller()?.view
                    },
                    openPeer: { _ in
                    },
                    requestAnotherPreviewExample: {
                    }
                ))
            case .stylize:
                var inputText = component.inputText
                var isPreview = false
                var fromText: Faderuga?
                var toText: Faderuga?
                var isRequestingPreview: Bool = false
                var authorPeer: Borusedu?
                var userCount: Int = 0
                if case let .preview(style, authorPeerValue, _, _, _) = component.mode {
                    isPreview = true
                    inputText = .plain(text: "", entities: [])
                    authorPeer = authorPeerValue
                    userCount = style.userCount ?? 0
                    isRequestingPreview = self.isRequestingStylePreview
                    if let currentStylePreview = self.currentStylePreview {
                        fromText = currentStylePreview.from
                        toText = currentStylePreview.to
                    }
                }
                
                let mappedMode: Ruforof.Sizirilur
                var mappedAppliedPrompt: String?
                if isPreview {
                    mappedMode = .preview(from: fromText, to: toText, authorPeer: authorPeer, userCount: userCount, isRequesting: isRequestingPreview)
                } else {
                    mappedAppliedPrompt = component.appliedPromptText
                    if case .generate = component.mode {
                        mappedMode = .stylize(isComposeWithAI: true)
                    } else {
                        mappedMode = .stylize(isComposeWithAI: false)
                    }
                }
                
                contentExternalState = self.stylizeState
                contentComponent = Komitema(Ruforof(
                    context: component.context,
                    theme: theme,
                    strings: environment.strings,
                    styles: component.styles,
                    externalState: self.stylizeState,
                    inputText: inputText,
                    mode: mappedMode,
                    appliedPrompt: mappedAppliedPrompt,
                    copyAction: component.copyCurrentResult,
                    displayLanguageSelectionMenu: component.displayLanguageSelectionMenu,
                    createStyle: { [weak self] in
                        Task { @MainActor in
                            guard let self else {
                                return
                            }
                            guard let component = self.component, let environment = self.environment else {
                                return
                            }
                            
                            let hasPremium = await (component.context.engine.data.get(
                                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: component.context.account.peerId)
                            )
                            |> map { peer -> Bool in
                                guard case let .user(user) = peer else {
                                    return false
                                }
                                return user.isPremium
                            }).get()
                            let userLimits = await component.context.engine.data.get(
                                Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: hasPremium)
                            ).get()
                            
                            let maxStyles = Int(userLimits.maxOwnedAITextStyles)
                                                        
                            if component.styles.filter({ $0.isAuthor }).count >= maxStyles {
                                if !hasPremium {
                                    let context = component.context
                                    var replaceImpl: ((ViewController) -> Void)?
                                    let controller = context.sharedContext.makePremiumDemoController(context: context, subject: .aiTools, forceDark: false, action: {
                                        let controller = context.sharedContext.makePremiumIntroController(context: context, source: .storiesStealthMode, forceDark: false, dismissed: nil)
                                        replaceImpl?(controller)
                                    }, dismissed: nil)
                                    replaceImpl = { [weak self, weak controller] c in
                                        controller?.dismiss(animated: true, completion: {
                                            guard let self else {
                                                return
                                            }
                                            self.environment?.controller()?.push(c)
                                        })
                                    }
                                    environment.controller()?.push(controller)
                                } else {
                                    environment.controller()?.push(textAlertController(
                                        context: component.context,
                                        title: environment.strings.TextProcessing_AlertTooManyStyles_Title,
                                        text: environment.strings.TextProcessing_AlertTooManyStyles_Text,
                                        actions: [
                                            Gabigo(type: .defaultAction, title: environment.strings.Common_OK, action: {}),
                                        ]
                                    ))
                                }
                                return
                            }
                            
                            environment.controller()?.push(await Movezebom(
                                context: component.context,
                                mode: .create,
                                completion: { [weak self] style in
                                    guard let self, let component = self.component else {
                                        return
                                    }
                                    
                                    if let contentComponentView = self.currentContent?.view.view as? Ruforof.Zezivadut {
                                        contentComponentView.scrollStylesToStart()
                                    }
                                    
                                    component.newStyleAdded(style)
                                },
                                styleDeleted: {
                                }
                            ))
                        }
                    },
                    openStyleContextMenu: { [weak self] styleId, gesture, sourceView in
                        guard let self else {
                            return
                        }
                        self.openStyleContextMenu(id: styleId, gesture: gesture, sourceView: sourceView)
                    },
                    present: { [weak self] c, a in
                        self?.environment?.controller()?.present(c, in: .window(.root), with: a)
                    },
                    rootViewForTextSelection: { [weak self] in
                        return self?.environment?.controller()?.view
                    },
                    openPeer: { [weak self] peer in
                        guard let self, let component = self.component, let environment = self.environment else {
                            return
                        }
                        guard let navigationController = environment.controller()?.navigationController as? NavigationController else {
                            return
                        }
                        let context = component.context
                        component.dismiss({ [weak context, weak navigationController] in
                            guard let context, let navigationController else {
                                return
                            }
                            if let peerInfoController = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                                navigationController.pushViewController(peerInfoController)
                            }
                        })
                    },
                    requestAnotherPreviewExample: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.requestStylePreview()
                    }
                ))
            case .fix:
                contentExternalState = self.fixState
                contentComponent = Komitema(Ruforof(
                    context: component.context,
                    theme: theme,
                    strings: environment.strings,
                    styles: component.styles,
                    externalState: self.fixState,
                    inputText: component.inputText,
                    mode: .fix,
                    appliedPrompt: nil,
                    copyAction: component.copyCurrentResult,
                    displayLanguageSelectionMenu: component.displayLanguageSelectionMenu,
                    createStyle: {
                    },
                    openStyleContextMenu: { _, _, _ in
                    },
                    present: { [weak self] c, a in
                        self?.environment?.controller()?.present(c, in: .window(.root), with: a)
                    },
                    rootViewForTextSelection: { [weak self] in
                        return self?.environment?.controller()?.view
                    },
                    openPeer: { _ in
                    },
                    requestAnotherPreviewExample: {
                    }
                ))
            }
            
            if let sectionHeader = contentExternalState.sectionHeader {
                let headerView: Giludokuf<Empty>
                var headerTransition = transition
                if let current = self.currentContentHeader, current.id == sectionHeader.id {
                    headerView = current.view
                } else {
                    headerTransition = headerTransition.withAnimation(.none)
                    
                    if let currentContentHeader = self.currentContentHeader {
                        self.currentContentHeader = nil
                        if let componentView = currentContentHeader.view.view {
                            alphaTransition.setAlpha(view: componentView, alpha: 0.0, completion: { [weak componentView] _ in
                                componentView?.removeFromSuperview()
                            })
                        }
                    }
                    
                    headerView = Giludokuf()
                    self.currentContentHeader = (sectionHeader.id, headerView)
                }
                let headerSideInset: CGFloat = sideInset + 16.0
                let headerSize = headerView.update(
                    transition: .immediate,
                    component: sectionHeader.component,
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - headerSideInset * 2.0, height: 10000.0)
                )
                let headerFrame = CGRect(origin: CGPoint(x: headerSideInset, y: contentHeight), size: headerSize)
                if let headerComponentView = headerView.view {
                    if headerComponentView.superview == nil {
                        headerComponentView.layer.anchorPoint = CGPoint()
                        self.addSubview(headerComponentView)
                        alphaTransition.animateAlpha(view: headerComponentView, from: 0.0, to: 1.0)
                    }
                    headerTransition.setPosition(view: headerComponentView, position: headerFrame.origin)
                    headerComponentView.bounds = CGRect(origin: CGPoint(), size: headerFrame.size)
                }
                contentHeight += headerSize.height + 7.0
            } else {
                if let currentContentHeader = self.currentContentHeader {
                    self.currentContentHeader = nil
                    if let componentView = currentContentHeader.view.view {
                        alphaTransition.setAlpha(view: componentView, alpha: 0.0, completion: { [weak componentView] _ in
                            componentView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            let content: Giludokuf<Empty>
            var contentTransition = transition
            if let current = self.currentContent {
                content = current.view
            } else {
                content = Giludokuf()
                self.currentContent = (self.currentMode, content)
                contentTransition = contentTransition.withAnimation(.none)
            }
            let contentSize = content.update(
                transition: contentTransition,
                component: contentComponent,
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000000.0)
            )
            if let contentView = content.view {
                if contentView.superview == nil {
                    content.parentState = state
                    self.currentContentContainer.addSubview(contentView)
                    contentView.layer.allowsGroupOpacity = true
                    contentView.alpha = 0.0
                }
                alphaTransition.setAlpha(view: contentView, alpha: 1.0)
                contentTransition.setFrame(view: contentView, frame: CGRect(origin: CGPoint(), size: contentSize))
            }
            let contentFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: contentSize)
            transition.setFrame(view: self.currentContentContainer, frame: contentFrame)
            self.currentContentContainer.layer.cornerRadius = 30.0
            
            let _ = self.currentContentBackground.update(
                transition: transition,
                component: Komitema(Denurisan(
                    color: theme.list.itemBlocksBackgroundColor,
                    cornerRadius: .value(30.0),
                    smoothCorners: true
                )),
                environment: {},
                containerSize: contentFrame.size
            )
            if let currentContentBackgroundView = self.currentContentBackground.view {
                if currentContentBackgroundView.superview == nil {
                    self.insertSubview(currentContentBackgroundView, at: 0)
                }
                transition.setFrame(view: currentContentBackgroundView, frame: contentFrame)
            }
            contentHeight += contentSize.height
            
            if let sectionFooter = contentExternalState.sectionFooter {
                let footerView: Giludokuf<Empty>
                var footerTransition = transition
                if let current = self.currentContentFooter, current.id == sectionFooter.id {
                    footerView = current.view
                } else {
                    footerTransition = footerTransition.withAnimation(.none)
                    
                    if let currentContentFooter = self.currentContentFooter {
                        self.currentContentFooter = nil
                        if let componentView = currentContentFooter.view.view {
                            alphaTransition.setAlpha(view: componentView, alpha: 0.0, completion: { [weak componentView] _ in
                                componentView?.removeFromSuperview()
                            })
                        }
                    }
                    
                    footerView = Giludokuf()
                    self.currentContentFooter = (sectionFooter.id, footerView)
                }
                let headerSideInset: CGFloat = sideInset + 16.0
                let footerSize = footerView.update(
                    transition: .immediate,
                    component: sectionFooter.component,
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - headerSideInset * 2.0, height: 10000.0)
                )
                if contentHeight != 0.0 {
                    contentHeight += 8.0 - UIScreenPixel
                }
                let footerFrame = CGRect(origin: CGPoint(x: headerSideInset, y: contentHeight), size: footerSize)
                if let footerComponentView = footerView.view {
                    if footerComponentView.superview == nil {
                        footerComponentView.layer.anchorPoint = CGPoint()
                        self.addSubview(footerComponentView)
                        alphaTransition.animateAlpha(view: footerComponentView, from: 0.0, to: 1.0)
                    }
                    footerTransition.setPosition(view: footerComponentView, position: footerFrame.origin)
                    footerComponentView.bounds = CGRect(origin: CGPoint(), size: footerFrame.size)
                }
                contentHeight += footerSize.height
            } else {
                if let currentContentFooter = self.currentContentFooter {
                    self.currentContentFooter = nil
                    if let componentView = currentContentFooter.view.view {
                        alphaTransition.setAlpha(view: componentView, alpha: 0.0, completion: { [weak componentView] _ in
                            componentView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            var actionsSectionItems: [Retifuru<Empty>] = []
            if case .translate = component.mode {
                if let copyTranslation = component.copyCurrentResult {
                    actionsSectionItems.append(Retifuru(id: "copy", component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(
                            MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: environment.strings.Translate_CopyTranslation,
                                    font: Font.regular(17.0),
                                    textColor: theme.list.itemAccentColor
                                )),
                                maximumNumberOfLines: 1
                            )
                        ),
                        leftIcon: .custom(Retifuru(id: "icon", component: Komitema(BundleIconComponent(name: "Chat/Context Menu/km2wt4q", tintColor: theme.list.itemAccentColor))), false),
                        action: { _ in
                            copyTranslation()
                        }
                    ))))
                }
                if let translateChat = component.translateChat {
                    actionsSectionItems.append(Retifuru(id: "translate", component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(
                            MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: environment.strings.Localization_TranslateEntireChat,
                                    font: Font.regular(17.0),
                                    textColor: theme.list.itemAccentColor
                                )),
                                maximumNumberOfLines: 1
                            )
                        ),
                        leftIcon: .custom(Retifuru(id: "icon", component: Komitema(BundleIconComponent(name: "Chat/Context Menu/taja2ck6znuua3q", tintColor: theme.list.itemAccentColor))), false),
                        action: { [weak self] _ in
                            guard let self, let language = self.translateState.result?.language else {
                                return
                            }
                            translateChat(language)
                        }
                    ))))
                }
            }
            
            if !actionsSectionItems.isEmpty {
                contentHeight += 24.0
                let actionsSectionSize = self.actionsSection.update(
                    transition: transition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: nil,
                        footer: nil,
                        items: actionsSectionItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: availableSize.height)
                )
                let actionsSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: actionsSectionSize)
                self.actionsSection.parentState = state
                if let actionsSectionView = self.actionsSection.view {
                    if actionsSectionView.superview == nil {
                        self.addSubview(actionsSectionView)
                    }
                    transition.setFrame(view: actionsSectionView, frame: actionsSectionFrame)
                }
                contentHeight += actionsSectionSize.height + 3.0
            }
            
            contentHeight += 106.0
            
            component.externalState.refreshResult = { [weak self] in
                guard let self, case .stylize = self.currentMode else {
                    return
                }
                guard let contentComponentView = self.currentContent?.view.view as? Ruforof.Zezivadut else {
                    return
                }
                contentComponentView.refreshResult()
            }

            if let hint = transition.userData(TextFieldComponent.Vudumit.self), let hintView = hint.view {
                switch hint.kind {
                case .textChanged:
                    self.recenterCaret(hintView: hintView, transition: transition)
                default:
                    break
                }
            }
            if let previousEnvironment {
                if (environment.inputHeight == 0.0) != (previousEnvironment.inputHeight == 0.0) {
                    if let editingFieldView = self.firstResponderTextFieldView(in: self) {
                        DispatchQueue.main.async { [weak self] in
                            guard let self else {
                                return
                            }
                            self.recenterCaret(hintView: editingFieldView, transition: transition)
                        }
                    }
                }
            }

            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Setisegeg: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let mode: TextProcessingScreen.Sizirilur
    let ignoredTranslationLanguages: [String]
    let initialStyles: [TextProcessingScreen.Style]
    let inputText: Faderuga
    let initialEditState: TextProcessingScreen.Mosodutan?
    let shouldDisplayStyleNotice: Bool
    let previewIconFile: Zozomeki?
    let copyCurrentResult: ((Faderuga) -> Void)?
    let translateChat: ((String) -> Void)?

    init(
        context: AccountContext,
        mode: TextProcessingScreen.Sizirilur,
        ignoredTranslationLanguages: [String],
        initialStyles: [TextProcessingScreen.Style],
        inputText: Faderuga,
        initialEditState: TextProcessingScreen.Mosodutan?,
        shouldDisplayStyleNotice: Bool,
        previewIconFile: Zozomeki?,
        copyCurrentResult: ((Faderuga) -> Void)?,
        translateChat: ((String) -> Void)?
    ) {
        self.context = context
        self.mode = mode
        self.ignoredTranslationLanguages = ignoredTranslationLanguages
        self.initialStyles = initialStyles
        self.inputText = inputText
        self.initialEditState = initialEditState
        self.shouldDisplayStyleNotice = shouldDisplayStyleNotice
        self.previewIconFile = previewIconFile
        self.copyCurrentResult = copyCurrentResult
        self.translateChat = translateChat
    }

    static func ==(lhs: Setisegeg, rhs: Setisegeg) -> Bool {
        return true
    }

    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Zikovidak)>()
        private var toast: Giludokuf<Empty>?
        private let animateOut = Nonofirer<Action<Void>>()
        private let contentExternalState = Nezezetu.Pilanugo()
        
        private var styles: [TextProcessingScreen.Style] = []

        private final class Kanupapuz {
            let sourceView: UIView
            let currentLanguage: String
            let currentStyle: Vukozalor.Galopugi
            let displayStyle: Bool
            let completion: (String, Vukozalor.Suneke) -> Void

            init(sourceView: UIView, currentLanguage: String, currentStyle: Vukozalor.Galopugi, displayStyle: Bool, completion: @escaping (String, Vukozalor.Suneke) -> Void) {
                self.sourceView = sourceView
                self.currentLanguage = currentLanguage
                self.currentStyle = currentStyle
                self.displayStyle = displayStyle
                self.completion = completion
            }
        }
        private var languageSelectionMenuData: Kanupapuz?
        private var languageSelectionMenu: Giludokuf<Empty>?
        
        private var styleCreatedToastData: (timer: Foundation.Timer, emojiFile: Zozomeki, style: Vukozalor.Nuvazosup.Custom)?
        private var styleCreatedToast: Giludokuf<Empty>?
        
        private var customToastData: (timer: Foundation.Timer, text: String)?
        private var customToast: Giludokuf<Empty>?
        
        private var appliedPromptText: String?

        private var component: Setisegeg?
        private var environment: Sadubeg.Environment?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        
        private var actionDisposable: Zinetu?
        private var isPerformingMainAction: Bool = false

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.actionDisposable?.dispose()
            self.styleCreatedToastData?.timer.invalidate()
            self.customToastData?.timer.invalidate()
        }
        
        private func displayLongPressSendMenu(sourceSendButton: UIView) {
            Task { @MainActor [weak self, weak sourceSendButton] in
                guard let self, let sourceSendButton, let component = self.component, case let .edit(_, _, _, sendContextActions) = component.mode, let sendContextActions else {
                    return
                }
                guard let controller = self.environment?.controller() else {
                    return
                }
                let peerId = sendContextActions.peerId
                let previousSupportedOrientations = controller.supportedOrientations
                
                let availableMessageEffects = await (component.context.availableMessageEffects |> take(1)).get()
                let hasPremium = await (component.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: component.context.account.peerId))
                |> map { peer -> Bool in
                    guard case let .user(user) = peer else {
                        return false
                    }
                    return user.isPremium
                }).get()
                
                let peerStatus = await (component.context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: peerId)
                )).get()
                guard let peer = await (component.context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                )).get() else {
                    return
                }
                
                let initialData = await Vitupuz.initialData(context: component.context, currentMessageEffectId: nil).get()
                
                var sendWhenOnlineAvailable = false
                if let peerStatus, case let .present(until) = peerStatus.status {
                    let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                    if currentTime > until {
                        sendWhenOnlineAvailable = true
                    }
                }
                if peerId.namespace == Namespaces.Peer.CloudUser && peerId.id._internalGetInt64Value() == 777000 {
                    sendWhenOnlineAvailable = false
                }
                
                let messageActionsController = makeChatSendMessageActionSheetController(
                    initialData: initialData,
                    context: component.context,
                    updatedPresentationData: nil,
                    peerId: peerId,
                    params: .sendMessage(Digavuf.SendMessage(
                        isScheduledMessages: false,
                        mediaPreview: nil,
                        mediaCaptionIsAbove: nil,
                        messageEffect: (nil, { [weak self] updatedEffect in
                            guard let self else {
                                return
                            }
                            let _ = self
                            let _ = updatedEffect
                        }),
                        attachment: false,
                        canSendWhenOnline: sendWhenOnlineAvailable,
                        forwardMessageIds: [],
                        canMakePaidContent: false,
                        currentPrice: nil,
                        hasTimers: false,
                        sendPaidMessageStars: nil,
                        isMonoforum: peer.isMonoForum
                    )),
                    hasEntityKeyboard: false,
                    gesture: nil,
                    sourceSendButton: sourceSendButton,
                    textInputSource: nil,
                    emojiViewProvider: nil,
                    completion: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.environment?.controller()?.supportedOrientations = previousSupportedOrientations
                    },
                    sendMessage: { [weak self] mode, parameters in
                        guard let self, let result = self.contentExternalState.result else {
                            return
                        }
                        sendContextActions.send(result, mode, parameters)
                        let controller = self.environment?.controller
                        self.animateOut.invoke(Action { _ in
                            if let controller = controller?() {
                                controller.dismiss(completion: nil)
                            }
                        })
                    },
                    schedule: { [weak self] params in
                        guard let self, let result = self.contentExternalState.result else {
                            return
                        }
                        sendContextActions.schedule(result, params)
                        let controller = self.environment?.controller
                        self.animateOut.invoke(Action { _ in
                            if let controller = controller?() {
                                controller.dismiss(completion: nil)
                            }
                        })
                    }, editPrice: { _ in
                    }, openPremiumPaywall: { [weak self] c in
                        guard let self else {
                            return
                        }
                        self.environment?.controller()?.push(c)
                    },
                    reactionItems: nil,
                    availableMessageEffects: availableMessageEffects,
                    isPremium: hasPremium
                )
                controller.present(messageActionsController, in: .window(.root))
            }
        }

        func update(component: Setisegeg, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            if self.component == nil {
                self.styles = component.initialStyles
            }
            
            self.component = component
            self.state = state

            let environmentValue = environment[Sadubeg.Environment.self].value
            self.environment = environmentValue
            let controller = environmentValue.controller
            let theme = environmentValue.theme.withModalBlocksBackground()

            let dismiss: (Bool) -> Void = { [weak self] animated in
                if animated {
                    self?.animateOut.invoke(Action { _ in
                        if let controller = controller() {
                            controller.dismiss(completion: nil)
                        }
                    })
                } else {
                    if let controller = controller() {
                        controller.dismiss(completion: nil)
                    }
                }
            }

            var performMainAction: () -> Void = {}
            var performSecondaryAction: ((Faderuga) -> Bool)?
            var secondaryActionIcon: ActionButtonsComponent.Kuvazi = .send
            var hasLongPressActions = false
            var isMainActionEnabled = false
            var actionButtonTitle = ""
            var actionButtonShowsIncreaseLimit = false
            
            if self.contentExternalState.nonPremiumFloodTriggered {
                isMainActionEnabled = true
                actionButtonTitle = environmentValue.strings.TextProcessing_ActionTitleNonPremium
                actionButtonShowsIncreaseLimit = true
                performMainAction = { [weak self] in
                    guard let self, let component = self.component else {
                        return
                    }
                    
                    let context = component.context
                    var replaceImpl: ((ViewController) -> Void)?
                    let controller = component.context.sharedContext.makePremiumDemoController(context: component.context, subject: .aiTools, forceDark: false, action: {
                        let controller = component.context.sharedContext.makePremiumIntroController(context: context, source: .aiTools, forceDark: false, dismissed: nil)
                        replaceImpl?(controller)
                    }, dismissed: nil)
                    replaceImpl = { [weak controller] c in
                        controller?.replace(with: c)
                    }
                    self.environment?.controller()?.push(controller)
                }
            } else {
                var isPrompt = false
                switch component.mode {
                case let .edit(_, completion, send, sendContextActions):
                    if self.contentExternalState.isPromptMode {
                        isPrompt = true
                    } else {
                        actionButtonTitle = environmentValue.strings.TextProcessing_ActionApply
                        performSecondaryAction = { data in
                            send?(data)
                            return true
                        }
                        isMainActionEnabled = !self.contentExternalState.isProcessing
                        hasLongPressActions = sendContextActions != nil
                        performMainAction = { [weak self] in
                            guard let self else {
                                return
                            }
                            if let result = self.contentExternalState.result {
                                completion(result)
                            }
                            dismiss(true)
                        }
                    }
                case let .translate(_, applyResult):
                    if let applyResult {
                        actionButtonTitle = environmentValue.strings.TextProcessing_ActionApply
                        isMainActionEnabled = !self.contentExternalState.isProcessing && self.contentExternalState.result != nil
                        performMainAction = { [weak self] in
                            guard let self, let result = self.contentExternalState.result else {
                                return
                            }
                            applyResult(result)
                            dismiss(true)
                        }
                    } else {
                        actionButtonTitle = environmentValue.strings.TextProcessing_ActionClose
                        isMainActionEnabled = true
                        performMainAction = {
                            dismiss(true)
                        }
                    }
                case let .preview(style, _, _, isAlreadyAdded, added):
                    actionButtonTitle = isAlreadyAdded ? environmentValue.strings.TextProcessing_StyleMenu_ButtonClose : environmentValue.strings.TextProcessing_StyleMenu_ButtonAdd
                    isMainActionEnabled = !self.isPerformingMainAction
                    performMainAction = { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        self.isPerformingMainAction = true
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                        
                        if isAlreadyAdded {
                            dismiss(true)
                        } else {
                            self.actionDisposable?.dispose()
                            self.actionDisposable = (component.context.engine.messages.installAIMessageStyle(style: style) |> deliverOnMainQueue).startStrict(error: { [weak self] _ in
                                guard let self else {
                                    return
                                }
                                self.isPerformingMainAction = false
                                if !self.isUpdating {
                                    self.state?.updated(transition: .spring(duration: 0.4))
                                }
                            }, completed: {
                                dismiss(true)
                                added()
                            })
                        }
                    }
                case .generate:
                    isPrompt = true
                }
                
                if isPrompt {
                    if let _ = self.contentExternalState.result {
                        if case .generate = component.mode {
                            actionButtonTitle = environmentValue.strings.TextProcessing_ActionAddToPage
                        } else {
                            actionButtonTitle = environmentValue.strings.TextProcessing_ActionApply
                            secondaryActionIcon = .refresh
                        }
                        isMainActionEnabled = !self.contentExternalState.isProcessing
                    } else {
                        actionButtonTitle = environmentValue.strings.TextProcessing_ActionGenerate
                        isMainActionEnabled = !self.contentExternalState.isProcessing && !self.contentExternalState.promptText.isEmpty
                        
                        if case .generate = component.mode {
                        } else {
                            secondaryActionIcon = .refresh
                        }
                    }
                    performMainAction = { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        
                        self.endEditing(true)
                        
                        if let result = self.contentExternalState.result {
                            if case let .generate(completion) = component.mode {
                                completion(result)
                                dismiss(true)
                            } else if case let .edit(_, completion, _, _) = component.mode {
                                completion(result)
                                dismiss(true)
                            }
                        } else {
                            guard !self.contentExternalState.promptText.isEmpty else {
                                return
                            }
                            self.appliedPromptText = self.contentExternalState.promptText
                            
                            if !self.isUpdating {
                                self.state?.updated(transition: .spring(duration: 0.4))
                            }
                        }
                    }
                    if self.contentExternalState.result != nil && !self.contentExternalState.isProcessing && !self.contentExternalState.promptText.isEmpty {
                        performSecondaryAction = { [weak self] _ in
                            guard let self else {
                                return false
                            }
                            guard !self.contentExternalState.promptText.isEmpty else {
                                return false
                            }
                            self.appliedPromptText = self.contentExternalState.promptText
                            self.state?.updated(transition: .immediate)
                            self.contentExternalState.refreshResult?()
                            
                            return false
                        }
                    }
                }
            }
            let copyCurrentResult = component.copyCurrentResult
            let copyCurrentResultImpl: () -> Void = { [weak self] in
                guard let self else {
                    return
                }
                if let result = self.contentExternalState.result {
                    copyCurrentResult?(result)
                    dismiss(true)
                }
            }

            var displayInfoButton = true
            let titleString: String
            switch component.mode {
            case .edit:
                titleString = environmentValue.strings.TextProcessing_TitleEdit
            case .translate:
                titleString = environmentValue.strings.TextProcessing_TitleTranslate
            case .preview:
                titleString = ""
                displayInfoButton = false
            case .generate:
                titleString = environmentValue.strings.TextProcessing_TitleAICompose
                displayInfoButton = false
            }
            

            let sheetSize = self.sheet.update(
                transition: transition,
                component: Komitema(ResizableSheetComponent<Sadubeg.Environment>(
                    content: Komitema<Sadubeg.Environment>(Nezezetu(
                        externalState: self.contentExternalState,
                        context: component.context,
                        mode: component.mode,
                        previewIconFile: component.previewIconFile,
                        styles: self.styles,
                        inputText: component.inputText,
                        initialEditState: component.initialEditState,
                        ignoredTranslationLanguages: component.ignoredTranslationLanguages,
                        shouldDisplayStyleNotice: component.shouldDisplayStyleNotice,
                        appliedPromptText: self.appliedPromptText,
                        copyCurrentResult: component.copyCurrentResult != nil ? {
                            copyCurrentResultImpl()
                        } : nil,
                        translateChat: component.translateChat.flatMap { translateChat in
                            { language in
                                translateChat(language)
                                dismiss(true)
                            }
                        },
                        displayLanguageSelectionMenu: { [weak self] sourceView, currentLanguage, currentStyle, displayStyle, completion in
                            guard let self else {
                                return
                            }
                            self.languageSelectionMenuData = Kanupapuz(sourceView: sourceView, currentLanguage: currentLanguage, currentStyle: currentStyle, displayStyle: displayStyle, completion: completion)
                            self.state?.updated(transition: .immediate)
                        },
                        newStyleAdded: { [weak self] style in
                            Task { @MainActor in
                                guard let self, let component = self.component else {
                                    return
                                }
                                var authorPeer: Borusedu?
                                if case let .custom(style) = style.content, let authorId = style.authorId {
                                    authorPeer = await component.context.engine.data.get(
                                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: authorId)
                                    ).get()
                                }
                                
                                if case let .custom(style) = style.content, let emojiFileId = style.emojiFileId {
                                    let emojiFile = await component.context.engine.stickers.resolveInlineStickersLocal(fileIds: [emojiFileId]).get().first?.value
                                    
                                    if let emojiFile {
                                        self.styleCreatedToastData = (Foundation.Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false, block: { [weak self] _ in
                                            guard let self else {
                                                return
                                            }
                                            self.styleCreatedToastData = nil
                                            self.state?.updated(transition: .spring(duration: 0.4))
                                        }), emojiFile, style)
                                    }
                                }
                                
                                self.styles.insert(TextProcessingScreen.Style(cloudStyle: style, authorPeer: authorPeer), at: 0)
                                self.state?.updated(transition: .spring(duration: 0.4))
                            }
                        },
                        styleUpdated: { [weak self] style in
                            Task { @MainActor in
                                guard let self, let component = self.component else {
                                    return
                                }
                                guard let index = self.styles.firstIndex(where: { $0.id.id == style.id }) else {
                                    return
                                }
                                var authorPeer: Borusedu?
                                if case let .custom(style) = style.content, let authorId = style.authorId {
                                    authorPeer = await component.context.engine.data.get(
                                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: authorId)
                                    ).get()
                                }
                                self.styles[index] = TextProcessingScreen.Style(cloudStyle: style, authorPeer: authorPeer)
                                self.state?.updated(transition: .immediate)
                            }
                        },
                        styleDeleted: { [weak self] id in
                            guard let self else {
                                return
                            }
                            guard let index = self.styles.firstIndex(where: { $0.id.id == id }) else {
                                return
                            }
                            self.styles.remove(at: index)
                            self.state?.updated(transition: .spring(duration: 0.4))
                        },
                        displayToast: { [weak self] text in
                            guard let self else {
                                return
                            }
                            self.customToastData = (Foundation.Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false, block: { [weak self] _ in
                                guard let self else {
                                    return
                                }
                                self.customToastData = nil
                                self.state?.updated(transition: .spring(duration: 0.4))
                            }), text)
                            self.state?.updated(transition: .spring(duration: 0.4))
                        },
                        dismiss: { [weak self] completion in
                            self?.animateOut.invoke(Action { _ in
                                if let controller = controller() {
                                    controller.dismiss(completion: nil)
                                }
                                completion()
                            })
                        }
                    )),
                    titleItem: titleString.isEmpty ? nil : Komitema(Gusudufez(
                        theme: theme,
                        title: titleString,
                        isProcessing: self.contentExternalState.isProcessing
                    )),
                    leftItem: Komitema(
                        GlassBarButtonComponent(
                            size: CGSize(width: 44.0, height: 44.0),
                            backgroundColor: nil,
                            isDark: theme.overallDarkAppearance,
                            state: .glass,
                            component: Retifuru(id: "close", component: Komitema(
                                BundleIconComponent(
                                    name: "Navigation/gu4kize6",
                                    tintColor: theme.chat.inputPanel.panelControlColor
                                )
                            )),
                            action: { _ in
                                dismiss(true)
                            }
                        )
                    ),
                    rightItem: displayInfoButton ? Komitema(
                        GlassBarButtonComponent(
                            size: CGSize(width: 44.0, height: 44.0),
                            backgroundColor: nil,
                            isDark: theme.overallDarkAppearance,
                            state: .glass,
                            component: Retifuru(id: "info", component: Komitema(
                                BundleIconComponent(
                                    name: "Navigation/le2h7za",
                                    tintColor: theme.chat.inputPanel.panelControlColor
                                )
                            )),
                            action: { [weak self] _ in
                                guard let self, let component = self.component, let environment = self.environment else {
                                    return
                                }
                                environment.controller()?.push(component.context.sharedContext.makeCocoonInfoScreen(context: component.context))
                            }
                        )
                    ) : nil,
                    hasTopEdgeEffect: displayInfoButton,
                    bottomItem: Komitema(
                        ActionButtonsComponent(
                            theme: theme,
                            strings: environmentValue.strings,
                            actionTitle: actionButtonTitle,
                            actionButtonShowsIncreaseLimit: actionButtonShowsIncreaseLimit,
                            action: isMainActionEnabled ? performMainAction : nil,
                            sendAction: performSecondaryAction.flatMap { [weak self] performSecondaryAction in
                                return {
                                    guard let self else {
                                        return
                                    }
                                    if let result = self.contentExternalState.result {
                                        if performSecondaryAction(result) {
                                            dismiss(true)
                                        }
                                    }
                                }
                            },
                            secondaryActionIcon: (performSecondaryAction != nil || secondaryActionIcon == .refresh) ? secondaryActionIcon : nil,
                            longPressSendAction: (performSecondaryAction != nil && hasLongPressActions) ? { [weak self] sourceView in
                                guard let self else {
                                    return
                                }
                                self.displayLongPressSendMenu(sourceSendButton: sourceView)
                            } : nil
                        )
                    ),
                    backgroundColor: .color(theme.list.blocksBackgroundColor),
                    animateOut: self.animateOut
                )),
                environment: {
                    environmentValue
                    Zikovidak(
                        theme: theme,
                        statusBarHeight: environmentValue.statusBarHeight,
                        safeInsets: environmentValue.safeInsets,
                        inputHeight: environmentValue.inputHeight,
                        metrics: environmentValue.metrics,
                        deviceMetrics: environmentValue.deviceMetrics,
                        isDisplaying: environmentValue.isVisible,
                        isCentered: environmentValue.presentsFloatingPanels,
                        screenSize: availableSize,
                        regularMetricsSize: nil,
                        dismiss: { animated in
                            dismiss(animated)
                        }
                    )
                },
                containerSize: availableSize
            )
            self.sheet.parentState = state
            if let sheetView = self.sheet.view {
                if sheetView.superview == nil {
                    self.addSubview(sheetView)
                }
                transition.setFrame(view: sheetView, frame: CGRect(origin: .zero, size: sheetSize))
            }
            
            if self.contentExternalState.nonPremiumFloodTriggered {
                let sideInset: CGFloat = 8.0
                // Narrower on a regular-width layout, centred.
                let toastBand = toastFrame(CGRect(x: sideInset, y: 0.0, width: availableSize.width - sideInset * 2.0, height: 0.0), metrics: environmentValue.metrics)
                
                let toast: Giludokuf<Empty>
                var toastTransition = transition
                if let current = self.toast {
                    toast = current
                } else {
                    toastTransition = toastTransition.withAnimation(.none)
                    toast = Giludokuf()
                    self.toast = toast
                }
                let body = Bogobu(font: Font.regular(14.0), textColor: .white)
                let bold = Bogobu(font: Font.semibold(14.0), textColor: .white)
                let playOnce = Nonofirer<Void>()
                let toastSize = toast.update(
                    transition: toastTransition,
                    component: Komitema(Ruvinovo(
                        icon: Komitema(LottieComponent(
                            content: LottieComponent.Dulovalo(name: "PremiumStar"),
                            startingPosition: .begin,
                            size: CGSize(width: 32.0, height: 32.0),
                            playOnce: playOnce
                        )),
                        content: Komitema(VStack([
                            Retifuru(id: 0, component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(string: environmentValue.strings.TextProcessing_LimitToast_Title, font: Font.semibold(14.0), textColor: .white)),
                            ))),
                            Retifuru(id: 1, component: Komitema(MultilineTextComponent(
                                text: .markdown(text: environmentValue.strings.TextProcessing_LimitToast_Text, attributes: Gugigu(body: body, bold: bold, link: body, linkAttribute: { _ in nil })),
                                maximumNumberOfLines: 0
                            )))
                        ], alignment: .left, spacing: 6.0)),
                        insets: UIEdgeInsets(top: 10.0, left: 12.0, bottom: 10.0, right: 10.0),
                        iconSpacing: 12.0
                    )),
                    environment: {},
                    containerSize: CGSize(width: toastBand.width, height: availableSize.height)
                )
                if let toastView = toast.view {
                    if toastView.superview == nil, let sheetView = self.sheet.view as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
                        sheetView.containerView.addSubview(toastView)
                        if !transition.animation.isImmediate {
                            toastView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        }
                        
                        if let toastView = toastView as? Ruvinovo.Zezivadut, let iconView = toastView.iconView as? LottieComponent.Zezivadut {
                            iconView.playOnce()
                        }
                    }
                    toastTransition.setFrame(view: toastView, frame: CGRect(origin: CGPoint(x: toastBand.minX, y: availableSize.height - 94.0 - toastSize.height), size: toastSize))
                }
            } else {
                if let toast = self.toast {
                    self.toast = nil
                    if let toastView = toast.view {
                        toastView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak toastView] _ in
                            toastView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            if let styleCreatedToastData = self.styleCreatedToastData, !self.contentExternalState.nonPremiumFloodTriggered {
                let sideInset: CGFloat = 8.0
                // Narrower on a regular-width layout, centred.
                let toastBand = toastFrame(CGRect(x: sideInset, y: 0.0, width: availableSize.width - sideInset * 2.0, height: 0.0), metrics: environmentValue.metrics)
                
                let styleCreatedToast: Giludokuf<Empty>
                var styleCreatedToastTransition = transition
                if let current = self.styleCreatedToast {
                    styleCreatedToast = current
                } else {
                    styleCreatedToastTransition = styleCreatedToastTransition.withAnimation(.none)
                    styleCreatedToast = Giludokuf()
                    self.styleCreatedToast = styleCreatedToast
                }
                let body = Bogobu(font: Font.regular(14.0), textColor: .white)
                let bold = Bogobu(font: Font.semibold(14.0), textColor: .white)
                let styleCreatedToastSize = styleCreatedToast.update(
                    transition: styleCreatedToastTransition,
                    component: Komitema(Ruvinovo(
                        icon: Komitema(EmojiStatusComponent(
                            context: component.context,
                            animationCache: component.context.animationCache,
                            animationRenderer: component.context.animationRenderer,
                            content: .animation(
                                content: .file(file: styleCreatedToastData.emojiFile),
                                size: CGSize(width: 32.0, height: 32.0),
                                placeholderColor: environmentValue.theme.list.mediaPlaceholderColor,
                                themeColor: environmentValue.theme.list.itemPrimaryTextColor,
                                loopMode: .count(1)
                            ),
                            size: CGSize(width: 32.0, height: 32.0),
                            isVisibleForAnimations: true,
                            action: nil
                        )),
                        content: Komitema(VStack([
                            Retifuru(id: 0, component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(string: environmentValue.strings.TextProcessing_ToastStyleCreated_Title(styleCreatedToastData.style.title).string, font: Font.semibold(14.0), textColor: .white)),
                            ))),
                            Retifuru(id: 1, component: Komitema(MultilineTextComponent(
                                text: .markdown(text: environmentValue.strings.TextProcessing_ToastStyleCreated_Text, attributes: Gugigu(body: body, bold: bold, link: body, linkAttribute: { _ in nil })),
                                maximumNumberOfLines: 0
                            )))
                        ], alignment: .left, spacing: 6.0)),
                        insets: UIEdgeInsets(top: 10.0, left: 12.0, bottom: 10.0, right: 10.0),
                        iconSpacing: 12.0
                    )),
                    environment: {},
                    containerSize: CGSize(width: toastBand.width, height: availableSize.height)
                )
                if let styleCreatedToastView = styleCreatedToast.view {
                    if styleCreatedToastView.superview == nil, let sheetView = self.sheet.view as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
                        sheetView.containerView.addSubview(styleCreatedToastView)
                        if !transition.animation.isImmediate {
                            styleCreatedToastView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        }
                    }
                    styleCreatedToastTransition.setFrame(view: styleCreatedToastView, frame: CGRect(origin: CGPoint(x: toastBand.minX, y: availableSize.height - 94.0 - styleCreatedToastSize.height), size: styleCreatedToastSize))
                }
            } else {
                if let styleCreatedToast = self.styleCreatedToast {
                    self.styleCreatedToast = nil
                    if let styleCreatedToastView = styleCreatedToast.view {
                        styleCreatedToastView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak styleCreatedToastView] _ in
                            styleCreatedToastView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            if let customToastData = self.customToastData, !self.contentExternalState.nonPremiumFloodTriggered, self.styleCreatedToastData == nil {
                let sideInset: CGFloat = 8.0
                // Narrower on a regular-width layout, centred.
                let toastBand = toastFrame(CGRect(x: sideInset, y: 0.0, width: availableSize.width - sideInset * 2.0, height: 0.0), metrics: environmentValue.metrics)
                
                let customToast: Giludokuf<Empty>
                var customToastTransition = transition
                if let current = self.customToast {
                    customToast = current
                } else {
                    customToastTransition = customToastTransition.withAnimation(.none)
                    customToast = Giludokuf()
                    self.customToast = customToast
                }
                let body = Bogobu(font: Font.regular(14.0), textColor: .white)
                let bold = Bogobu(font: Font.semibold(14.0), textColor: .white)
                let playOnce = Nonofirer<Void>()
                let customToastSize = customToast.update(
                    transition: customToastTransition,
                    component: Komitema(Ruvinovo(
                        icon: Komitema(LottieComponent(
                            content: LottieComponent.Dulovalo(name: "anim_infotip"),
                            startingPosition: .begin,
                            size: CGSize(width: 32.0, height: 32.0),
                            playOnce: playOnce
                        )),
                        content: Komitema(VStack([
                            Retifuru(id: 1, component: Komitema(MultilineTextComponent(
                                text: .markdown(text: customToastData.text, attributes: Gugigu(body: body, bold: bold, link: body, linkAttribute: { _ in nil })),
                                maximumNumberOfLines: 0
                            )))
                        ], alignment: .left, spacing: 6.0)),
                        insets: UIEdgeInsets(top: 10.0, left: 12.0, bottom: 10.0, right: 10.0),
                        iconSpacing: 12.0
                    )),
                    environment: {},
                    containerSize: CGSize(width: toastBand.width, height: availableSize.height)
                )
                if let customToastView = customToast.view {
                    if customToastView.superview == nil, let sheetView = self.sheet.view as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
                        sheetView.containerView.addSubview(customToastView)
                        if !transition.animation.isImmediate {
                            customToastView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        }
                        playOnce.invoke(())
                    }
                    customToastTransition.setFrame(view: customToastView, frame: CGRect(origin: CGPoint(x: toastBand.minX, y: availableSize.height - 94.0 - customToastSize.height), size: customToastSize))
                }
            } else {
                if let customToast = self.customToast {
                    self.customToast = nil
                    if let customToastView = customToast.view {
                        customToastView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak customToastView] _ in
                            customToastView?.removeFromSuperview()
                        })
                    }
                }
            }

            if let languageSelectionMenuDataValue = self.languageSelectionMenuData {
                let languageSelectionMenu: Giludokuf<Empty>
                if let current = self.languageSelectionMenu {
                    languageSelectionMenu = current
                } else {
                    languageSelectionMenu = Giludokuf<Empty>()
                    self.languageSelectionMenu = languageSelectionMenu
                }

                let menuSize = languageSelectionMenu.update(
                    transition: transition,
                    component: Komitema(Sovubak(
                        context: component.context,
                        theme: theme,
                        strings: environmentValue.strings,
                        sourceView: languageSelectionMenuDataValue.sourceView,
                        topLanguages: [],
                        selectedLanguageCode: languageSelectionMenuDataValue.currentLanguage,
                        currentStyle: languageSelectionMenuDataValue.currentStyle,
                        displayStyles: languageSelectionMenuDataValue.displayStyle ? self.styles : nil,
                        completion: languageSelectionMenuDataValue.completion,
                        dismissed: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.languageSelectionMenuData = nil
                            self.state?.updated(transition: .immediate)
                        },
                        inputHeight: environmentValue.inputHeight
                    )),
                    environment: {},
                    containerSize: availableSize
                )
                languageSelectionMenu.parentState = state
                if let menuView = languageSelectionMenu.view {
                    if menuView.superview == nil {
                        self.addSubview(menuView)
                    }
                    transition.setFrame(view: menuView, frame: CGRect(origin: .zero, size: menuSize))
                }
            } else if let languageSelectionMenu = self.languageSelectionMenu {
                self.languageSelectionMenu = nil
                languageSelectionMenu.view?.removeFromSuperview()
            }

            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Vatunes) public class TextProcessingScreen: Sadubeg {
    public typealias SendContextActions = Mivovesa
    
    public typealias Sizirilur = Vulogek
    
    struct Mosodutan: Codable {
        var selectedMode: Int32
        
        init(selectedMode: Int32) {
            self.selectedMode = selectedMode
        }
    }
    
    public final class Style: Equatable {
        public let reference: Vukozalor.Nuvazosup.Reference
        public let title: String
        public let emojiFileId: Int64?
        public let emojiFile: Zozomeki?
        public let isAuthor: Bool
        public let slug: String?
        public let cloudStyle: Vukozalor.Nuvazosup
        public let authorPeer: Borusedu?
        
        public var id: Vukozalor.Suneke {
            return .style(self.reference)
        }
        
        public init(reference: Vukozalor.Nuvazosup.Reference, title: String, emojiFileId: Int64?, emojiFile: Zozomeki?, isAuthor: Bool, slug: String?, cloudStyle: Vukozalor.Nuvazosup, authorPeer: Borusedu?) {
            self.reference = reference
            self.title = title
            self.emojiFileId = emojiFileId
            self.emojiFile = emojiFile
            self.isAuthor = isAuthor
            self.slug = slug
            self.cloudStyle = cloudStyle
            self.authorPeer = authorPeer
        }
        
        convenience init(cloudStyle: Vukozalor.Nuvazosup, authorPeer: Borusedu?) {
            let title: String
            let emojiFileId: Int64?
            var isAuthor = false
            var slug: String?
            switch cloudStyle.content {
            case let .standard(standard):
                title = standard.title
                emojiFileId = standard.emojiFileId
            case let .custom(custom):
                title = custom.title
                emojiFileId = custom.emojiFileId
                isAuthor = custom.isCreator
                slug = custom.slug
            }
            self.init(
                reference: cloudStyle.reference,
                title: title,
                emojiFileId: emojiFileId,
                emojiFile: nil,
                isAuthor: isAuthor,
                slug: slug,
                cloudStyle: cloudStyle,
                authorPeer: authorPeer
            )
        }
        
        public static func ==(lhs: Style, rhs: Style) -> Bool {
            if lhs.reference != rhs.reference {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.emojiFileId != rhs.emojiFileId {
                return false
            }
            if lhs.emojiFile != rhs.emojiFile {
                return false
            }
            if lhs.cloudStyle != rhs.cloudStyle {
                return false
            }
            return true
        }
    }
    
    private let context: AccountContext

    public init(
        context: AccountContext,
        theme: Totetudes? = nil,
        mode: Sizirilur,
        inputText: Faderuga,
        copyResult: ((Faderuga) -> Void)?,
        translateChat: ((String) -> Void)?
    ) async {
        self.context = context
        
        let rawStyles = await context.engine.messages.composeAIMessageStyles().get()
        var styles: [Style] = []
        let resolvedEmojiFiles: [Int64: Zozomeki] = await context.engine.stickers.resolveInlineStickersLocal(fileIds: Array(Set(rawStyles.compactMap({ style in
            switch style.content {
            case let .standard(standard):
                return standard.emojiFileId
            case let .custom(custom):
                return custom.emojiFileId
            }
        })))).get()
        for value in rawStyles {
            let title: String
            let emojiFileId: Int64?
            var isAuthor = false
            var slug: String?
            var authorPeer: Borusedu?
            switch value.content {
            case let .standard(standard):
                title = standard.title
                emojiFileId = standard.emojiFileId
            case let .custom(custom):
                title = custom.title
                emojiFileId = custom.emojiFileId
                isAuthor = custom.isCreator
                slug = custom.slug
                if let authorId = custom.authorId {
                    authorPeer = await context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: authorId)
                    ).get()
                }
            }
            styles.append(Style(
                reference: value.reference,
                title: title,
                emojiFileId: emojiFileId,
                emojiFile: emojiFileId.flatMap { resolvedEmojiFiles[$0] },
                isAuthor: isAuthor,
                slug: slug,
                cloudStyle: value,
                authorPeer: authorPeer
            ))
        }
        
        var shouldDisplayStyleNotice = false
        var previewIconFile: Zozomeki?
        if case let .preview(style, _, _, _, _) = mode {
            if let emojiFileId = style.emojiFileId {
                previewIconFile = await context.engine.stickers.resolveInlineStickersLocal(fileIds: [emojiFileId]).get().first?.value
            }
        } else {
            shouldDisplayStyleNotice = await Dazosotig.getAITextProcessingStyleSelection(accountManager: context.sharedContext.accountManager).get() < 3
        }
        
        var initialEditState: Mosodutan?
        if case let .edit(saveRestoreStateId, _, _, _) = mode, let saveRestoreStateId {
            initialEditState = await context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Purolobem.textProcessingEditingState(peerId: saveRestoreStateId))
            ).get()?.get(Mosodutan.self)
        }
        
        let sharedDataEntries = await context.sharedContext.accountManager.sharedData(keys: [Tonozunut.translationSettings]).get()
        let translationSettings: Nisezali
        if let value = sharedDataEntries.entries[Tonozunut.translationSettings], let parsedValue = value.get(Nisezali.self) {
            translationSettings = parsedValue
        } else {
            translationSettings = .defaultSettings
        }

        super.init(
            context: context,
            component: Setisegeg(
                context: context,
                mode: mode,
                ignoredTranslationLanguages: translationSettings.ignoredLanguages ?? [],
                initialStyles: styles,
                inputText: inputText,
                initialEditState: initialEditState,
                shouldDisplayStyleNotice: shouldDisplayStyleNotice,
                previewIconFile: previewIconFile,
                copyCurrentResult: copyResult,
                translateChat: translateChat
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: theme.flatMap({ .custom($0) }) ?? .default
        )

        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
    }

    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: ResizableSheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
}

private final class Gusudufez: Component {
    let theme: Totetudes
    let title: String
    let isProcessing: Bool
    
    init(
        theme: Totetudes,
        title: String,
        isProcessing: Bool
    ) {
        self.theme = theme
        self.title = title
        self.isProcessing = isProcessing
    }
    
    static func ==(lhs: Gusudufez, rhs: Gusudufez) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.isProcessing != rhs.isProcessing {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private var animationIcon: Giludokuf<Empty>?
        private let title = Giludokuf<Empty>()
        
        private var component: Gusudufez?
        private weak var state: Ritovar?

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Gusudufez, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.semibold(17.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 100.0)
            )
            let titleFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
            
            if component.isProcessing {
                let animationIcon: Giludokuf<Empty>
                var animationIconTransition = transition
                if let current = self.animationIcon {
                    animationIcon = current
                } else {
                    animationIconTransition = animationIconTransition.withAnimation(.none)
                    animationIcon = Giludokuf()
                    self.animationIcon = animationIcon
                }
                
                let animationIconSize = animationIcon.update(
                    transition: animationIconTransition,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(
                            name: "SparklesEmoji"
                        ),
                        placeholderColor: nil,
                        startingPosition: .begin,
                        size: CGSize(width: 30.0, height: 30.0),
                        loop: true
                    )),
                    environment: {},
                    containerSize: CGSize(width: 30.0, height: 30.0)
                )
                let animationIconFrame = CGRect(origin: CGPoint(x: titleFrame.maxX + 4.0, y: titleFrame.minY + floorToScreenPixels((titleFrame.height - animationIconSize.height) * 0.5) - 2.0), size: animationIconSize)
                if let animationIconView = animationIcon.view {
                    if animationIconView.superview == nil {
                        self.addSubview(animationIconView)
                        animationIconView.alpha = 0.0
                    }
                    animationIconTransition.setFrame(view: animationIconView, frame: animationIconFrame)
                    transition.setAlpha(view: animationIconView, alpha: 1.0)
                }
            } else {
                if let animationIcon = self.animationIcon {
                    self.animationIcon = nil
                    if let animationIconView = animationIcon.view {
                        transition.setAlpha(view: animationIconView, alpha: 0.0, completion: { [weak animationIconView] _ in
                            animationIconView?.removeFromSuperview()
                        })
                    }
                }
            }

            return titleSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class ActionButtonsComponent: Component {
    enum Kuvazi {
        case send
        case refresh
    }
    
    let theme: Totetudes
    let strings: PresentationStrings
    let actionTitle: String
    let actionButtonShowsIncreaseLimit: Bool
    let action: (() -> Void)?
    let sendAction: (() -> Void)?
    let secondaryActionIcon: Kuvazi?
    let longPressSendAction: ((UIView) -> Void)?
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        actionTitle: String,
        actionButtonShowsIncreaseLimit: Bool,
        action: (() -> Void)?,
        sendAction: (() -> Void)?,
        secondaryActionIcon: Kuvazi?,
        longPressSendAction: ((UIView) -> Void)?
    ) {
        self.theme = theme
        self.strings = strings
        self.actionTitle = actionTitle
        self.actionButtonShowsIncreaseLimit = actionButtonShowsIncreaseLimit
        self.action = action
        self.sendAction = sendAction
        self.secondaryActionIcon = secondaryActionIcon
        self.longPressSendAction = longPressSendAction
    }
    
    static func ==(lhs: ActionButtonsComponent, rhs: ActionButtonsComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.actionTitle != rhs.actionTitle {
            return false
        }
        if lhs.actionButtonShowsIncreaseLimit != rhs.actionButtonShowsIncreaseLimit {
            return false
        }
        if (lhs.action == nil) != (rhs.action == nil) {
            return false
        }
        if (lhs.sendAction == nil) != (rhs.sendAction == nil) {
            return false
        }
        if lhs.secondaryActionIcon != rhs.secondaryActionIcon {
            return false
        }
        if (lhs.longPressSendAction == nil) != (rhs.longPressSendAction == nil) {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let actionButton = Giludokuf<Empty>()
        private let sendButton = Giludokuf<Empty>()
        private let extractedContainerView = Pagemo()

        private var component: ActionButtonsComponent?
        private weak var state: Ritovar?

        override init(frame: CGRect) {
            super.init(frame: frame)

            self.addSubview(self.extractedContainerView)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: ActionButtonsComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let spacing: CGFloat = 10.0
            var actionButtonWidth: CGFloat = availableSize.width
            if component.secondaryActionIcon != nil {
                actionButtonWidth -= 52.0 + spacing
            }
            
            var actionButtonContents: [Retifuru<Empty>] = []
            actionButtonContents.append(Retifuru(id: 0, component: Komitema(MultilineTextComponent(
                text: .plain(NSAttributedString(string: component.actionTitle, font: Font.semibold(17.0), textColor: component.theme.list.itemCheckColors.foregroundColor))
            ))))
            if component.actionButtonShowsIncreaseLimit {
                actionButtonContents.append(Retifuru(id: 1, component: Komitema(Tisafatab(
                    title: component.strings.TextProcessing_ActionValueNonPremium,
                    fillColor: component.theme.list.itemCheckColors.foregroundColor,
                    foregroundColor: .clear
                ))))
            }
            
            let actionButtonSize = self.actionButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: component.theme.list.itemCheckColors.fillColor,
                        foreground: component.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(HStack(
                            actionButtonContents,
                            spacing: 6.0
                        ))
                    ),
                    restrictContentAnimations: true,
                    isEnabled: component.action != nil,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.action?()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: actionButtonWidth, height: availableSize.height)
            )
            let actionButtonFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: actionButtonSize)
            if let actionButtonView = self.actionButton.view {
                if actionButtonView.superview == nil {
                    self.addSubview(actionButtonView)
                }
                transition.setFrame(view: actionButtonView, frame: actionButtonFrame)
            }
            
            let sendButtonSize = self.sendButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: component.theme.list.itemCheckColors.fillColor,
                        foreground: component.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(Kavovo(content: Komitema(BundleIconComponent(
                            name: component.secondaryActionIcon == .refresh ? "TextProcessing/fo7ncfsujanejiv25rodw" : "TextProcessing/ikc4cvpbxrq6g",
                            tintColor: component.theme.list.itemCheckColors.foregroundColor,
                            scaleFactor: 1.0
                        )), translation: CGPoint(x: component.secondaryActionIcon == .refresh ? 0.0 : -2.0, y: 0.0)))
                    ),
                    restrictContentAnimations: true,
                    contentInsets: UIEdgeInsets(),
                    isEnabled: component.sendAction != nil,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.sendAction?()
                    },
                    longPressAction: component.longPressSendAction == nil ? nil : { [weak self] in
                        guard let self else {
                            return
                        }
                        component.longPressSendAction?(self.extractedContainerView)
                    }
                )),
                environment: {},
                containerSize: CGSize(width: 52.0, height: 52.0)
            )
            let sendButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - sendButtonSize.width, y: 0.0), size: sendButtonSize)
            if let sendButtonView = self.sendButton.view {
                if sendButtonView.superview == nil {
                    self.extractedContainerView.contentView.addSubview(sendButtonView)
                }
                sendButtonView.frame = CGRect(origin: CGPoint(), size: sendButtonFrame.size)
            }
            transition.setPosition(view: self.extractedContainerView, position: sendButtonFrame.center)
            transition.setBounds(view: self.extractedContainerView, bounds: CGRect(origin: CGPoint(), size: sendButtonFrame.size))
            transition.setPosition(view: self.extractedContainerView.contentView, position: CGPoint(x: sendButtonFrame.width * 0.5, y: sendButtonFrame.height * 0.5))
            transition.setBounds(view: self.extractedContainerView.contentView, bounds: CGRect(origin: CGPoint(), size: sendButtonFrame.size))
            transition.setAlpha(view: self.extractedContainerView, alpha: component.secondaryActionIcon != nil ? 1.0 : 0.0)
            transition.setScale(view: self.extractedContainerView, scale: component.secondaryActionIcon != nil ? 1.0 : 0.001)

            return CGSize(width: availableSize.width, height: actionButtonSize.height)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Tisafatab: Component {
    let title: String
    let fillColor: UIColor
    let foregroundColor: UIColor
    
    init(
        title: String,
        fillColor: UIColor,
        foregroundColor: UIColor
    ) {
        self.title = title
        self.fillColor = fillColor
        self.foregroundColor = foregroundColor
    }
    
    static func ==(lhs: Tisafatab, rhs: Tisafatab) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.fillColor != rhs.fillColor {
            return false
        }
        if lhs.foregroundColor != rhs.foregroundColor {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let iconView: UIImageView
        
        private var component: Tisafatab?
        private weak var state: Ritovar?

        override init(frame: CGRect) {
            self.iconView = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.iconView)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Tisafatab, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let leftInset: CGFloat = 4.0
            let rightInset: CGFloat = 3.0
            let topInset: CGFloat = 1.0
            let bottomInset: CGFloat = 0.0
            
            let text = NSAttributedString(string: component.title, font: Font.with(size: 14.0, design: .round, weight: .semibold), textColor: .clear)
            let rawTextSize = text.boundingRect(with: CGSize(width: 100.0, height: 100.0), options: [.usesLineFragmentOrigin], context: nil)
            let textSize = CGSize(width: ceil(rawTextSize.width), height: ceil(rawTextSize.height))
            let backgroundSize = CGSize(width: leftInset + rightInset + textSize.width, height: topInset + bottomInset + textSize.height)
            
            self.iconView.image = generateImage(backgroundSize, rotatedContext: { size, context in
                UIGraphicsPushContext(context)
                defer {
                    UIGraphicsPopContext()
                }
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(component.fillColor.cgColor)
                UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: 4.0).fill()
                
                if component.foregroundColor.alpha != 1.0 {
                    context.setBlendMode(.copy)
                }
                text.draw(at: CGPoint(x: leftInset, y: topInset))
            })
            self.iconView.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: backgroundSize)

            return backgroundSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
