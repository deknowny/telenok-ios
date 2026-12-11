import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import Tasemeka
import TlkLook
import Zasoran
import Nemobig
import Pivakod
import Gitatodin
import Derukup
import Forubifet
import ComponentDisplayAdapters
import Fimevuvi
import Kunovo
import Ruronas

private let labelFont = Font.regular(15.0)

final class Voritador: ChatInputPanelNode {
    private struct Salasakes: Equatable {
        var width: CGFloat
        var leftInset: CGFloat
        var rightInset: CGFloat
        var bottomInset: CGFloat
        var additionalSideInsets: UIEdgeInsets
        var maxHeight: CGFloat
        var maxOverlayHeight: CGFloat
        var isSecondary: Bool
        var interfaceState: ChatPresentationInterfaceState
        var metrics: Rutavafub
        var deviceMetrics: Kulebur
        var isMediaInputExpanded: Bool

        init(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, additionalSideInsets: UIEdgeInsets, maxHeight: CGFloat, maxOverlayHeight: CGFloat, isSecondary: Bool, interfaceState: ChatPresentationInterfaceState, metrics: Rutavafub, deviceMetrics: Kulebur, isMediaInputExpanded: Bool) {
            self.width = width
            self.leftInset = leftInset
            self.rightInset = rightInset
            self.bottomInset = bottomInset
            self.additionalSideInsets = additionalSideInsets
            self.maxHeight = maxHeight
            self.maxOverlayHeight = maxOverlayHeight
            self.isSecondary = isSecondary
            self.interfaceState = interfaceState
            self.metrics = metrics
            self.deviceMetrics = deviceMetrics
            self.isMediaInputExpanded = isMediaInputExpanded
        }
    }

    private struct Sopokagir {
        var params: Salasakes
        var height: CGFloat

        init(params: Salasakes, height: CGFloat) {
            self.params = params
            self.height = height
        }
    }

    private let backgroundContainerView: Pagigokev
    private let leftControlsBackgroundView: Nemelosu
    private let rightControlsBackgroundView: Nemelosu
    private let calendarButton = Giludokuf<Empty>()
    private var membersButton: Giludokuf<Empty>?
    private var resultsText: Giludokuf<Empty>?
    private var listModeButton: Giludokuf<Empty>?
    
    private var isUpdating: Bool = false
    
    private var alwaysShowTotalMessagesCount = false
    
    private var currentLayout: Sopokagir?
    
    private var tagMessageCount: (tag: EngineMemoryBuffer, count: Int?, disposable: Zinetu?)?
    
    private var totalMessageCount: Int?
    private var totalMessageCountDisposable: Zinetu?
    
    public var externalSearchResultsCount: Int32? {
        didSet {
            if let params = self.currentLayout?.params {
                let _ = self.update(params: params, transition: .spring(duration: 0.4))
            }
        }
    }
    
    override var interfaceInteraction: Sagizenu? {
        didSet {
        }
    }
    
    init(theme: Totetudes, alwaysShowTotalMessagesCount: Bool) {
        self.alwaysShowTotalMessagesCount = alwaysShowTotalMessagesCount
        
        self.backgroundContainerView = Pagigokev()
        self.leftControlsBackgroundView = Nemelosu()
        self.rightControlsBackgroundView = Nemelosu()
        
        super.init()
        
        self.view.addSubview(self.backgroundContainerView)
        self.backgroundContainerView.contentView.addSubview(self.leftControlsBackgroundView)
        self.backgroundContainerView.contentView.addSubview(self.rightControlsBackgroundView)
    }
    
    deinit {
        self.tagMessageCount?.disposable?.dispose()
        self.totalMessageCountDisposable?.dispose()
    }
    
    override func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, additionalSideInsets: UIEdgeInsets, maxHeight: CGFloat, maxOverlayHeight: CGFloat, isSecondary: Bool, transition: Baseven, interfaceState: ChatPresentationInterfaceState, metrics: Rutavafub, deviceMetrics: Kulebur, isMediaInputExpanded: Bool) -> CGFloat {
        var leftInset = leftInset + 8.0
        var rightInset = rightInset + 8.0
        
        let compactBottomSideInset = self.compactBottomSideInset(bottomInset: bottomInset, deviceMetrics: deviceMetrics)
        leftInset += compactBottomSideInset
        rightInset += compactBottomSideInset
        
        let params = Salasakes(width: width, leftInset: leftInset, rightInset: rightInset, bottomInset: bottomInset, additionalSideInsets: additionalSideInsets, maxHeight: maxHeight, maxOverlayHeight: maxOverlayHeight, isSecondary: isSecondary, interfaceState: interfaceState, metrics: metrics, deviceMetrics: deviceMetrics, isMediaInputExpanded: isMediaInputExpanded)
        if let currentLayout = self.currentLayout, currentLayout.params == params {
            return currentLayout.height
        }

        let height = self.update(params: params, transition: Pefopo(transition))
        self.currentLayout = Sopokagir(params: params, height: height)

        return height
    }
    
    func prepareSwitchToFilter(tag: EngineMemoryBuffer, count: Int) {
        self.tagMessageCount?.disposable?.dispose()
        self.tagMessageCount = (tag, count, nil)
    }
    
    private func update(transition: Pefopo) {
        if self.isUpdating {
            return
        }
        if let params = self.currentLayout?.params {
            let _ = self.update(params: params, transition: transition)
        }
    }

    private func update(params: Salasakes, transition: Pefopo) -> CGFloat {
        self.isUpdating = true
        defer {
            self.isUpdating = false
        }
        
        if self.totalMessageCountDisposable == nil, let context = self.context, case let .peer(peerId) = params.interfaceState.chatLocation, peerId == context.account.peerId {
            self.totalMessageCountDisposable = (context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Messages.Fefefo(
                    peerId: peerId,
                    threadId: nil,
                    tag: []
                )
            )
            |> distinctUntilChanged
            |> deliverOnMainQueue).start(next: { [weak self] value in
                guard let self else {
                    return
                }
                if self.totalMessageCount != value {
                    self.totalMessageCount = value
                    if !self.isUpdating {
                        self.update(transition: .easeInOut(duration: 0.25))
                    }
                }
            })
        }
        
        if let historyFilter = params.interfaceState.historyFilter, let reaction = Fodamez.reactionFromMessageTag(tag: historyFilter.customTag) {
            let tag = historyFilter.customTag
            
            if let current = self.tagMessageCount, current.tag == tag {
            } else {
                self.tagMessageCount = (tag, nil, nil)
            }
            
            if self.tagMessageCount?.disposable == nil {
                if let context = self.context {
                    self.tagMessageCount?.disposable = (context.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Messages.Betafidaz(peerId: context.account.peerId, threadId: params.interfaceState.chatLocation.threadId, reaction: reaction)
                    )
                    |> deliverOnMainQueue).startStrict(next: { [weak self] count in
                        guard let self else {
                            return
                        }
                        if self.tagMessageCount?.tag == tag {
                            if self.tagMessageCount?.count != count {
                                self.tagMessageCount?.count = count
                                if !self.isUpdating {
                                    self.update(transition: .easeInOut(duration: 0.25))
                                }
                            }
                        }
                    })
                }
            }
        } else {
            if let tagMessageCount = self.tagMessageCount {
                self.tagMessageCount = nil
                tagMessageCount.disposable?.dispose()
            }
        }
        
        
        var canSearchMembers = false
        if let search = params.interfaceState.search {
            if case .everything = search.domain {
                if let _ = params.interfaceState.renderedPeer?.peer as? Dekulo {
                    canSearchMembers = true
                } else if let peer = params.interfaceState.renderedPeer?.peer as? Rovekuzon, case .group = peer.info, !peer.isMonoForum {
                    canSearchMembers = true
                }
            } else {
                canSearchMembers = false
            }
        }
        let displaySearchMembers = (params.interfaceState.search?.query.isEmpty ?? true) && canSearchMembers
        
        var canChangeListMode = false
        
        var resultsTextString: [AnimatedTextComponent.Zepikok] = []
        if let externalSearchResultsCount = self.externalSearchResultsCount {
            let value = presentationStringsFormattedNumber(externalSearchResultsCount, params.interfaceState.dateTimeFormat.groupingSeparator)
            let suffix = params.interfaceState.strings.Chat_BottomSearchPanel_StoryCount(externalSearchResultsCount)
            resultsTextString = [AnimatedTextComponent.Zepikok(
                id: "stories",
                isUnbreakable: true,
                content: .text(params.interfaceState.strings.Chat_BottomSearchPanel_MessageCountFormat(value, suffix).string)
            )]
        } else if let results = params.interfaceState.search?.resultsState {
            let displayTotalCount = results.completed ? results.messageIndices.count : Int(results.totalCount)
            if let position = chatSearchResultsPosition(messageIndices: results.messageIndices, currentId: results.currentId) {
                canChangeListMode = true
                
                if self.alwaysShowTotalMessagesCount {
                    let value = presentationStringsFormattedNumber(Int32(displayTotalCount), params.interfaceState.dateTimeFormat.groupingSeparator)
                    let suffix = params.interfaceState.strings.Chat_BottomSearchPanel_MessageCount(Int32(displayTotalCount))
                    resultsTextString = [AnimatedTextComponent.Zepikok(
                        id: "text",
                        isUnbreakable: true,
                        content: .text(params.interfaceState.strings.Chat_BottomSearchPanel_MessageCountFormat(value, suffix).string)
                    )]
                } else if params.interfaceState.displayHistoryFilterAsList {
                    resultsTextString = AnimatedTextComponent.extractAnimatedTextString(string: params.interfaceState.strings.Chat_BottomSearchPanel_MessageCountFormat(
                        ".",
                        "."
                    ), id: "total_count", mapping: [
                        0: .number(displayTotalCount, minDigits: 1),
                        1: .text(params.interfaceState.strings.Chat_BottomSearchPanel_MessageCount(Int32(displayTotalCount)))
                    ])
                } else {
                    resultsTextString = AnimatedTextComponent.extractAnimatedTextString(string: params.interfaceState.strings.Items_NOfM(
                        ".",
                        "."
                    ), id: "position", mapping: [
                        0: .number(position, minDigits: 1),
                        1: .number(displayTotalCount, minDigits: 1)
                    ])
                }
            } else {
                canChangeListMode = false
                
                resultsTextString.append(AnimatedTextComponent.Zepikok(id: AnyHashable(tlkLit("tvfy6w5espnuzlwozj6amgf5hr3a")), isUnbreakable: true, content: .text(params.interfaceState.strings.Conversation_SearchNoResults)))
            }
        } else if let count = self.tagMessageCount?.count ?? self.totalMessageCount {
            canChangeListMode = count != 0
            
            resultsTextString = AnimatedTextComponent.extractAnimatedTextString(string: params.interfaceState.strings.Chat_BottomSearchPanel_MessageCountFormat(
                ".",
                "."
            ), id: "total_count", mapping: [
                0: .number(count, minDigits: 1),
                1: .text(params.interfaceState.strings.Chat_BottomSearchPanel_MessageCount(Int32(count)))
            ])
        } else if let context = self.context, case .peer(context.account.peerId) = params.interfaceState.chatLocation {
            canChangeListMode = true
        }
        
        if let channel = params.interfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum, params.interfaceState.chatLocation.threadId == nil, let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = params.interfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.sendSomething) {
            canChangeListMode = false
        }
        
        let height: CGFloat
        if case .regular = params.metrics.widthClass {
            height = 40.0
        } else {
            height = 40.0
        }
        
        var modeButtonTitle: [AnimatedTextComponent.Zepikok] = []
        modeButtonTitle = AnimatedTextComponent.extractAnimatedTextString(string: params.interfaceState.strings.Chat_BottomSearchPanel_DisplayModeFormat("."), id: "mode", mapping: [
            0: params.interfaceState.displayHistoryFilterAsList ? .text(params.interfaceState.strings.Chat_BottomSearchPanel_DisplayModeChat) : .text(params.interfaceState.strings.Chat_BottomSearchPanel_DisplayModeList)
        ])

        let size = CGSize(width: params.width - params.additionalSideInsets.left * 2.0 - params.leftInset * 2.0, height: height)
        
        var listModeButtonFrameValue: CGRect?
        if canChangeListMode {
            var listModeButtonTransition = transition
            let listModeButton: Giludokuf<Empty>
            if let current = self.listModeButton {
                listModeButton = current
            } else {
                listModeButtonTransition = listModeButtonTransition.withAnimation(.none)
                listModeButton = Giludokuf()
                self.listModeButton = listModeButton
            }
            
            let buttonSize = listModeButton.update(
                transition: listModeButtonTransition,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(AnimatedTextComponent(
                        font: Font.regular(15.0),
                        color: params.interfaceState.theme.chat.inputPanel.panelControlColor,
                        items: modeButtonTitle
                    )),
                    effectAlignment: .right,
                    minSize: CGSize(width: 1.0, height: 40.0),
                    contentInsets: UIEdgeInsets(top: 0.0, left: 4.0, bottom: 0.0, right: 4.0),
                    action: { [weak self] in
                        guard let self, let params = self.currentLayout?.params else {
                            return
                        }
                        self.interfaceInteraction?.updateDisplayHistoryFilterAsList(!params.interfaceState.displayHistoryFilterAsList)
                    },
                    animateScale: false,
                    animateContents: true
                )),
                environment: {},
                containerSize: size
            )
            if let buttonView = listModeButton.view {
                if buttonView.superview == nil {
                    buttonView.layer.anchorPoint = CGPoint(x: 1.0, y: 0.5)
                    buttonView.alpha = 0.0
                    self.view.addSubview(buttonView)
                }
                let listModeFrame = CGRect(origin: CGPoint(x: params.width - params.rightInset - 8.0 - buttonSize.width, y: floor((size.height - buttonSize.height) * 0.5)), size: buttonSize)
                listModeButtonFrameValue = listModeFrame
                listModeButtonTransition.setPosition(view: buttonView, position: CGPoint(x: listModeFrame.minX + listModeFrame.width * buttonView.layer.anchorPoint.x, y: listModeFrame.minY + listModeFrame.height * buttonView.layer.anchorPoint.y))
                listModeButtonTransition.setBounds(view: buttonView, bounds: CGRect(origin: CGPoint(), size: listModeFrame.size))
                transition.setAlpha(view: buttonView, alpha: 1.0)
            }
        } else {
            if let listModeButton = self.listModeButton {
                self.listModeButton = nil
                if let listModeButtonView = listModeButton.view {
                    transition.setAlpha(view: listModeButtonView, alpha: 0.0, completion: { [weak listModeButtonView] _ in
                        listModeButtonView?.removeFromSuperview()
                    })
                }
            }
        }
        
        var nextLeftX: CGFloat = params.leftInset + 4.0
        
        var calendarButtonFrameValue: CGRect?
        var membersButtonFrameValue: CGRect?
        var resultsTextFrameValue: CGRect?
        
        if !self.alwaysShowTotalMessagesCount && self.externalSearchResultsCount == nil {
            nextLeftX -= 4.0
            let calendarButtonSize = self.calendarButton.update(
                transition: .immediate,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(BundleIconComponent(
                        name: "Chat/Input/Search/kka4gvggxnx76",
                        tintColor: params.interfaceState.theme.chat.inputPanel.panelControlColor
                    )),
                    effectAlignment: .center,
                    minSize: CGSize(width: 40.0, height: 40.0),
                    action: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.interfaceInteraction?.openCalendarSearch()
                    }
                )),
                environment: {},
                containerSize: size
            )
            let calendarButtonFrame = CGRect(origin: CGPoint(x: nextLeftX, y: floor((size.height - calendarButtonSize.height) * 0.5)), size: calendarButtonSize)
            calendarButtonFrameValue = calendarButtonFrame
            if let calendarButtonView = self.calendarButton.view {
                if calendarButtonView.superview == nil {
                    self.view.addSubview(calendarButtonView)
                    
                    if !transition.animation.isImmediate {
                        calendarButtonView.alpha = 1.0
                        transition.animateAlpha(view: calendarButtonView, from: 0.0, to: 1.0)
                        transition.animateScale(view: calendarButtonView, from: 0.01, to: 1.0)
                    }
                }
                transition.setFrame(view: calendarButtonView, frame: calendarButtonFrame)
            }
            nextLeftX += calendarButtonSize.width + 0.0
        } else if let calendarButtonView = self.calendarButton.view {
            if transition.animation.isImmediate {
                calendarButtonView.removeFromSuperview()
            } else {
                transition.setAlpha(view: calendarButtonView, alpha: 0.0, completion: { finished in
                    if finished {
                        calendarButtonView.removeFromSuperview()
                    }
                    calendarButtonView.alpha = 1.0
                })
                transition.animateScale(view: calendarButtonView, from: 1.0, to: 0.01)
            }
        }
        
        if displaySearchMembers {
            let membersButton: Giludokuf<Empty>
            if let current = self.membersButton {
                membersButton = current
            } else {
                membersButton = Giludokuf()
                self.membersButton = membersButton
            }
            
            let buttonSize = membersButton.update(
                transition: .immediate,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(BundleIconComponent(
                        name: "Chat/Input/Search/s3256g3cnkcq",
                        tintColor: params.interfaceState.theme.chat.inputPanel.panelControlColor
                    )),
                    effectAlignment: .center,
                    minSize: CGSize(width: 40.0, height: 40.0),
                    action: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.interfaceInteraction?.toggleMembersSearch(true)
                    }
                )),
                environment: {},
                containerSize: size
            )
            if let buttonView = membersButton.view {
                var membersButtonTransition = transition
                var animateIn = false
                if buttonView.superview == nil {
                    membersButtonTransition = membersButtonTransition.withAnimation(.none)
                    buttonView.alpha = 0.0
                    animateIn = true
                    self.view.addSubview(buttonView)
                }
                let membersButtonFrame = CGRect(origin: CGPoint(x: nextLeftX, y: floor((size.height - buttonSize.height) * 0.5)), size: buttonSize)
                membersButtonFrameValue = membersButtonFrame
                membersButtonTransition.setFrame(view: buttonView, frame: membersButtonFrame)
                
                transition.setAlpha(view: buttonView, alpha: 1.0)
                if animateIn {
                    transition.animateScale(view: buttonView, from: 0.001, to: 1.0)
                }
            }
            nextLeftX += buttonSize.width + 0.0
        } else {
            if let membersButton = self.membersButton {
                self.membersButton = nil
                if let membersButtonView = membersButton.view {
                    transition.setAlpha(view: membersButtonView, alpha: 0.0, completion: { [weak membersButtonView] _ in
                        membersButtonView?.removeFromSuperview()
                    })
                    transition.setScale(view: membersButtonView, scale: 0.001)
                }
            }
        }
        
        if !resultsTextString.isEmpty {
            var resultsTextTransition = transition
            let resultsText: Giludokuf<Empty>
            if let current = self.resultsText {
                resultsText = current
            } else {
                resultsTextTransition = resultsTextTransition.withAnimation(.none)
                resultsText = Giludokuf()
                self.resultsText = resultsText
            }
            
            if self.alwaysShowTotalMessagesCount {
                resultsTextTransition = .immediate
            }
            
            let resultsTextSize = resultsText.update(
                transition: resultsTextTransition,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(AnimatedTextComponent(
                        font: Font.regular(15.0),
                        color: params.interfaceState.theme.rootController.navigationBar.secondaryTextColor,
                        items: resultsTextString
                    )),
                    effectAlignment: .center,
                    action: { [weak self] in
                        guard let self, let params = self.currentLayout?.params else {
                            return
                        }
                        self.interfaceInteraction?.updateDisplayHistoryFilterAsList(!params.interfaceState.displayHistoryFilterAsList)
                    },
                    isEnabled: params.interfaceState.displayHistoryFilterAsList && canChangeListMode
                )),
                environment: {},
                containerSize: CGSize(width: 200.0, height: 100.0)
            )
            var resultsTextFrame = CGRect(origin: CGPoint(x: nextLeftX - 3.0, y: floor((size.height - resultsTextSize.height) * 0.5)), size: resultsTextSize)
            if !displaySearchMembers && !(!self.alwaysShowTotalMessagesCount && self.externalSearchResultsCount == nil) {
                resultsTextFrame.origin.x += 8.0
            }
            resultsTextFrameValue = resultsTextFrame
            if let resultsTextView = resultsText.view {
                if resultsTextView.superview == nil {
                    resultsTextView.alpha = 0.0
                    self.view.addSubview(resultsTextView)
                }
                resultsTextTransition.setFrame(view: resultsTextView, frame: resultsTextFrame)
                transition.setAlpha(view: resultsTextView, alpha: 1.0)
            }
            nextLeftX += -3.0 + resultsTextSize.width
        } else {
            if let resultsText = self.resultsText {
                self.resultsText = nil
                if let resultsTextView = resultsText.view {
                    transition.setAlpha(view: resultsTextView, alpha: 0.0, completion: { [weak resultsTextView] _ in
                        resultsTextView?.removeFromSuperview()
                    })
                }
            }
        }
        
        let adjustedResultsTextFrameValue = resultsTextFrameValue.flatMap { rect in
            var rect = rect
            rect.size.width += 8.0
            return rect
        }
        
        let leftControlsFrames: [CGRect?] = [
            calendarButtonFrameValue,
            membersButtonFrameValue,
            adjustedResultsTextFrameValue
        ]
        var leftControlsRect = CGRect()
        for rect in leftControlsFrames {
            guard let rect else {
                continue
            }
            if leftControlsRect.isEmpty {
                leftControlsRect = rect
            } else {
                leftControlsRect = leftControlsRect.union(rect)
            }
        }
        
        var leftControlsBackgroundFrame = CGRect(origin: CGPoint(x: params.leftInset, y: floor((height - 40.0) * 0.5)), size: CGSize(width: 0.0, height: 40.0))
        leftControlsBackgroundFrame.size.width = max(40.0, leftControlsRect.maxX - leftControlsBackgroundFrame.minX)
        transition.setFrame(view: self.leftControlsBackgroundView, frame: leftControlsBackgroundFrame)
        self.leftControlsBackgroundView.update(size: leftControlsBackgroundFrame.size, cornerRadius: leftControlsBackgroundFrame.height * 0.5, isDark: params.interfaceState.theme.overallDarkAppearance, tintColor: .init(kind: params.interfaceState.preferredGlassType == .clear ? .clear : .panel), transition: transition)
        transition.setAlpha(view: self.leftControlsBackgroundView, alpha: leftControlsRect.isEmpty ? 0.0 : 1.0)
        
        let rightControlsFrames: [CGRect?] = [
            listModeButtonFrameValue
        ]
        var rightControlsRect = CGRect()
        for rect in rightControlsFrames {
            guard let rect else {
                continue
            }
            if rightControlsRect.isEmpty {
                rightControlsRect = rect
            } else {
                rightControlsRect = rightControlsRect.union(rect)
            }
        }
        
        var rightControlsBackgroundFrame = CGRect(origin: CGPoint(x: params.width - params.rightInset, y: floor((height - 40.0) * 0.5)), size: CGSize(width: 0.0, height: 40.0))
        rightControlsBackgroundFrame.size.width = max(40.0, rightControlsRect.maxX - rightControlsRect.minX + 8.0 * 2.0)
        rightControlsBackgroundFrame.origin.x -= rightControlsBackgroundFrame.width
        transition.setFrame(view: self.rightControlsBackgroundView, frame: rightControlsBackgroundFrame)
        self.rightControlsBackgroundView.update(size: rightControlsBackgroundFrame.size, cornerRadius: rightControlsBackgroundFrame.height * 0.5, isDark: params.interfaceState.theme.overallDarkAppearance, tintColor: .init(kind: params.interfaceState.preferredGlassType == .clear ? .clear : .panel), transition: transition)
        self.rightControlsBackgroundView.isHidden = rightControlsRect.isEmpty
        
        transition.setFrame(view: self.backgroundContainerView, frame: CGRect(origin: CGPoint(), size: CGSize(width: params.width, height: height)))
        self.backgroundContainerView.update(size: CGSize(width: params.width, height: height), isDark: params.interfaceState.theme.overallDarkAppearance, transition: transition)

        return height
    }
    
    override func minimalHeight(interfaceState: ChatPresentationInterfaceState, metrics: Rutavafub) -> CGFloat {
        return defaultHeight(metrics: metrics)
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
