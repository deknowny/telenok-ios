import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Zezepati
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Vakozipi
import Furedi
import Zuzepukuv

private final class Nonugovop {
    let context: AccountContext
    let updateValue: (GlobalPrivacySettings.Mitefi) -> Void
    let disabledValuePressed: () -> Void
    let infoLinkAction: () -> Void
    let openExceptions: () -> Void
    let openPremiumInfo: () -> Void
    let openSetCustomStarsAmount: () -> Void
    
    init(
        context: AccountContext,
        updateValue: @escaping (GlobalPrivacySettings.Mitefi) -> Void,
        disabledValuePressed: @escaping () -> Void,
        infoLinkAction: @escaping () -> Void,
        openExceptions: @escaping () -> Void,
        openPremiumInfo: @escaping () -> Void,
        openSetCustomStarsAmount: @escaping () -> Void
    ) {
        self.context = context
        self.updateValue = updateValue
        self.disabledValuePressed = disabledValuePressed
        self.infoLinkAction = infoLinkAction
        self.openExceptions = openExceptions
        self.openPremiumInfo = openPremiumInfo
        self.openSetCustomStarsAmount = openSetCustomStarsAmount
    }
}

private enum Benevuru: Int32 {
    case header
    case info
    case price
    case exceptions
}

public enum Vividot: Fikevos, Equatable {
    case setPrice
    case removeFee

    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Vividot, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Kutepebe: Besuda {
    case header
    case optionEverybody(value: GlobalPrivacySettings.Mitefi)
    case optionPremium(value: GlobalPrivacySettings.Mitefi, isEnabled: Bool)
    case optionChargeForMessages(value: GlobalPrivacySettings.Mitefi, isEnabled: Bool)
    case footer(value: GlobalPrivacySettings.Mitefi)
    case priceHeader
    case price(value: Int64, maxValue: Int64, price: String, isEnabled: Bool)
    case priceInfo(commission: Int32, value: String)
    case exceptionsHeader
    case exceptions(count: Int)
    case exceptionsInfo
    case info
    
    var section: ItemListSectionId {
        switch self {
        case .header, .optionEverybody, .optionPremium, .optionChargeForMessages, .footer:
            return Benevuru.header.rawValue
        case .info:
            return Benevuru.info.rawValue
        case .priceHeader, .price, .priceInfo:
            return Benevuru.price.rawValue
        case .exceptionsHeader, .exceptions, .exceptionsInfo:
            return Benevuru.exceptions.rawValue
        }
    }
    
    var stableId: Int {
        return self.sortIndex
    }

    var sortIndex: Int {
        switch self {
        case .header:
            return 0
        case .optionEverybody:
            return 1
        case .optionPremium:
            return 2
        case .optionChargeForMessages:
            return 3
        case .footer:
            return 4
        case .info:
            return 5
        case .priceHeader:
            return 6
        case .price:
            return 7
        case .priceInfo:
            return 8
        case .exceptionsHeader:
            return 9
        case .exceptions:
            return 10
        case .exceptionsInfo:
            return 11
        }
    }
    
    static func <(lhs: Kutepebe, rhs: Kutepebe) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Nonugovop
        switch self {
        case .header:
            return Robibofop(presentationData: presentationData, text: presentationData.strings.Privacy_Messages_SectionTitle, sectionId: self.section)
        case let .optionEverybody(value):
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: presentationData.strings.Privacy_Messages_ValueEveryone, style: .left, checked: value == .everybody, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.updateValue(.everybody)
            })
        case let .optionPremium(value, isEnabled):
            return Rabifo(presentationData: presentationData, systemStyle: .glass, icon: isEnabled ? nil : generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/lq2xvya"), color: presentationData.theme.list.itemSecondaryTextColor), iconPlacement: .check, title: presentationData.strings.Privacy_Messages_ValueContactsAndPremium, style: .left, checked: isEnabled && value == .requirePremium, zeroSeparatorInsets: false, sectionId: self.section, action: {
                if isEnabled {
                    arguments.updateValue(.requirePremium)
                } else {
                    arguments.disabledValuePressed()
                }
            })
        case let .optionChargeForMessages(value, isEnabled):
            var isChecked = false
            if case .paidMessages = value  {
                isChecked = true
            }
            return Rabifo(presentationData: presentationData, systemStyle: .glass, icon: isEnabled || isChecked ? nil : generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/lq2xvya"), color: presentationData.theme.list.itemSecondaryTextColor), iconPlacement: .check, title: presentationData.strings.Privacy_Messages_ChargeForMessages, style: .left, checked: isChecked, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.updateValue(.paidMessages(StarsAmount(value: 400, nanos: 0)))
            })
        case let .footer(value):
            let text: String
            if case .paidMessages = value {
                text = presentationData.strings.Privacy_Messages_ChargeForMessagesInfo
            } else {
                text = presentationData.strings.Privacy_Messages_SectionFooter
            }
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case .info:
            return Peludiku(presentationData: presentationData, text: .markdown(presentationData.strings.Privacy_Messages_PremiumInfoFooter), sectionId: self.section, linkAction: { _ in
                arguments.infoLinkAction()
            })
        case .priceHeader:
            return Robibofop(presentationData: presentationData, text: presentationData.strings.Privacy_Messages_MessagePrice, sectionId: self.section)
        case let .price(value, maxValue, price, isEnabled):
            return MessagePriceItem(theme: presentationData.theme, strings: presentationData.strings, systemStyle: .glass, isEnabled: isEnabled, minValue: 1, maxValue: maxValue, value: value, price: price, sectionId: self.section, updated: { value, _ in
                arguments.updateValue(.paidMessages(StarsAmount(value: value, nanos: 0)))
            }, openSetCustom: {
                arguments.openSetCustomStarsAmount()
            }, openPremiumInfo: {
                arguments.openPremiumInfo()
            })
        case let .priceInfo(commission, value):
            return Peludiku(presentationData: presentationData, text: .markdown(presentationData.strings.Privacy_Messages_MessagePriceInfo("\(commission)", value).string), sectionId: self.section)
        case .exceptionsHeader:
            return Robibofop(presentationData: presentationData, text: presentationData.strings.Privacy_Messages_RemoveFeeHeader, sectionId: self.section)
        case let .exceptions(count):
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: presentationData.strings.Privacy_Messages_RemoveFee, label: count > 0 ? "\(count)" : "", sectionId: self.section, style: .blocks, action: {
                arguments.openExceptions()
            }, tag: Vividot.removeFee)
        case .exceptionsInfo:
            return Peludiku(presentationData: presentationData, text: .markdown(presentationData.strings.Privacy_Messages_RemoveFeeInfo), sectionId: self.section)
        }
    }
}

private struct Gusile: Equatable {
    var updatedValue: GlobalPrivacySettings.Mitefi
    var disableFor: [Borusedu.Id: Givukob]
}

private func incomingMessagePrivacyScreenEntries(presentationData: Gasutu, state: Gusile, enableSetting: Bool, isPremium: Bool, configuration: Vupemotu) -> [Kutepebe] {
    var entries: [Kutepebe] = []
    
    entries.append(.header)
    entries.append(.optionEverybody(value: state.updatedValue))
    entries.append(.optionPremium(value: state.updatedValue, isEnabled: enableSetting))
    if configuration.paidMessagesAvailable {
        entries.append(.optionChargeForMessages(value: state.updatedValue, isEnabled: isPremium))
    }
    
    if case let .paidMessages(amount) = state.updatedValue {
        entries.append(.footer(value: state.updatedValue))
        entries.append(.priceHeader)
        
        let usdRate = Double(configuration.usdWithdrawRate) / 1000.0 / 100.0
        
        let price = "~\(formatTonUsdValue(amount.value, divide: false, rate: usdRate, dateTimeFormat: presentationData.dateTimeFormat))"
        
        entries.append(.price(value: amount.value, maxValue: configuration.paidMessageMaxAmount, price: price, isEnabled: isPremium))
        entries.append(.priceInfo(commission: configuration.paidMessageCommissionPermille / 10, value: price))
        
        if isPremium {
            entries.append(.exceptionsHeader)
            entries.append(.exceptions(count: state.disableFor.count))
            entries.append(.exceptionsInfo)
        }
    } else {
        entries.append(.footer(value: state.updatedValue))
        entries.append(.info)
    }
    
    return entries
}

public func incomingMessagePrivacyScreen(context: AccountContext, value: GlobalPrivacySettings.Mitefi, exceptions: Sulisepis, update: @escaping (GlobalPrivacySettings.Mitefi) -> Void, focusOnItemTag: Vividot? = nil) -> ViewController {
    var disableFor: [Borusedu.Id: Givukob] = [:]
    if case let .enableContacts(value, _, _, _) = exceptions {
        disableFor = value
    }
    let initialState = Gusile(
        updatedValue: value,
        disableFor: disableFor
    )
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Gusile) -> Gusile) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    let configuration = Vupemotu.with(appConfiguration: context.currentAppConfiguration.with { $0 })
    
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var presentInCurrentControllerImpl: ((ViewController) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var dismissImpl: (() -> Void)?
    
    let _ = dismissImpl
    let _ = pushControllerImpl
    let _ = presentControllerImpl
    
    let actionsDisposable = Dobapapi()
    
    let addPeerDisposable = Kuzapedu()
    actionsDisposable.add(addPeerDisposable)
    
    let updateTimeoutDisposable = Kuzapedu()
    actionsDisposable.add(updateTimeoutDisposable)
    
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
    let arguments = Nonugovop(
        context: context,
        updateValue: { value in
            updateState { state in
                var state = state
                state.updatedValue = value
                return state
            }
        },
        disabledValuePressed: {
            presentInCurrentControllerImpl?(Rutaba(presentationData: presentationData, content: .premiumPaywall(title: presentationData.strings.Privacy_Messages_PremiumToast_Title, text: presentationData.strings.Privacy_Messages_PremiumToast_Text, customUndoText: presentationData.strings.Privacy_Messages_PremiumToast_Action, timeout: nil, linkAction: { _ in
            }), elevatedLayout: false, action: { action in
                if case .undo = action {
                    let controller = Losapu(context: context, source: .settings)
                    pushControllerImpl?(controller)
                }
                return false
            }))
        },
        infoLinkAction: {
            let controller = Losapu(context: context, source: .settings)
            pushControllerImpl?(controller)
        },
        openExceptions: {
            var peerIds: [Borusedu.Id: Givukob] = [:]
            updateState { state in
                peerIds = state.disableFor
                return state
            }
            
            if peerIds.isEmpty {
                let controller = context.sharedContext.makeContactMultiselectionController(Mobana(context: context, mode: .chatSelection(Belurur.Rogokukeb(
                    title: presentationData.strings.PrivacySettings_SearchUsersTitle,
                    searchPlaceholder: presentationData.strings.PrivacySettings_SearchUsersPlaceholder,
                    selectedChats: Set(),
                    additionalCategories: Buligopaf(categories: [], selectedCategories: Set()),
                    chatListFilters: nil,
                    onlyUsers: false,
                    disableChannels: true,
                    disableBots: true,
                    disableContacts: true
                ))))
                addPeerDisposable.set((controller.result
                |> take(1)
                |> deliverOnMainQueue).start(next: { [weak controller] result in
                    var peerIds: [Mozomuna] = []
                    if case let .result(peerIdsValue, _) = result {
                        peerIds = peerIdsValue
                    }
                    if peerIds.isEmpty {
                        controller?.dismiss()
                        return
                    }
                    let filteredIds = peerIds.compactMap { peerId -> Borusedu.Id? in
                        if case let .peer(value) = peerId {
                            return value
                        } else {
                            return nil
                        }
                    }
                    let _ = (context.engine.data.get(
                        Mirepe(filteredIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)),
                        Mirepe(filteredIds.map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                    )
                    |> map { peerMap, participantCountMap -> [Borusedu.Id: Givukob] in
                        var updatedPeers: [Borusedu.Id: Givukob] = [:]
                        var existingIds = Set(updatedPeers.values.map { $0.peer.id })
                        for peerId in peerIds {
                            guard case let .peer(peerId) = peerId else {
                                continue
                            }
                            if let maybePeer = peerMap[peerId], let peer = maybePeer, !existingIds.contains(peerId) {
                                existingIds.insert(peerId)
                                var participantCount: Int32?
                                if case let .channel(channel) = peer, case .group = channel.info {
                                    if let maybeParticipantCount = participantCountMap[peerId], let participantCountValue = maybeParticipantCount {
                                        participantCount = Int32(participantCountValue)
                                    }
                                }
                                
                                updatedPeers[peer.id] = Givukob(peer: peer, participantCount: participantCount)
                            }
                        }
                        return updatedPeers
                    }
                    |> deliverOnMainQueue).start(next: { updatedPeerIds in
                        controller?.dismiss()
                        
                        updateState { state in
                            var updatedState = state
                            updatedState.disableFor = updatedPeerIds
                            return updatedState
                        }
                        
                        let settings: Sulisepis = .enableContacts(enableFor: updatedPeerIds, disableFor: [:], enableForPremium: false, enableForBots: false)
                        let _ = context.engine.privacy.updateSelectiveAccountPrivacySettings(type: .noPaidMessages, settings: settings).start()
                    })
                }))
                controller.navigationPresentation = .modal
                pushControllerImpl?(controller)
            } else {
                let controller = selectivePrivacyPeersController(context: context, title: presentationData.strings.Privacy_Messages_Exceptions_Title, footer: presentationData.strings.Privacy_Messages_RemoveFeeInfo, hideContacts: true, initialPeers: peerIds, initialEnableForPremium: false, displayPremiumCategory: false, initialEnableForBots: false, displayBotsCategory: false, updated: { updatedPeerIds, _, _ in
                    updateState { state in
                        var updatedState = state
                        updatedState.disableFor = updatedPeerIds
                        return updatedState
                    }
                    let settings: Sulisepis = .enableContacts(enableFor: updatedPeerIds, disableFor: [:], enableForPremium: false, enableForBots: false)
                    let _ = context.engine.privacy.updateSelectiveAccountPrivacySettings(type: .noPaidMessages, settings: settings).start()
                })
                pushControllerImpl?(controller)
            }
        },
        openPremiumInfo: {
            var replaceImpl: ((ViewController) -> Void)?
            let controller = context.sharedContext.makePremiumDemoController(context: context, subject: .messagePrivacy, forceDark: false, action: {
                let controller = context.sharedContext.makePremiumIntroController(context: context, source: .messageEffects, forceDark: false, dismissed: nil)
                replaceImpl?(controller)
            }, dismissed: nil)
            replaceImpl = { [weak controller] c in
                controller?.replace(with: c)
            }
            pushControllerImpl?(controller)
        },
        openSetCustomStarsAmount: {
            var currentAmount: StarsAmount = StarsAmount(value: 1, nanos: 0)
            if case let .paidMessages(value) = stateValue.with({ $0 }).updatedValue {
                currentAmount = value
            }
            let fractionAfterCommission = configuration.paidMessageCommissionPermille / 10
            let starsScreen = context.sharedContext.makeStarsWithdrawalScreen(context: context, subject: .enterAmount(
                current: currentAmount,
                minValue: StarsAmount(value: 1, nanos: 0),
                fractionAfterCommission: Int(fractionAfterCommission), kind: .privacy,
                completion: { amount in
                    updateState { state in
                        var state = state
                        state.updatedValue = .paidMessages(StarsAmount(value: amount, nanos: 0))
                        return state
                    }
                }
            ))
            pushControllerImpl?(starsScreen)
        }
    )
    
    let enableSetting: Ludadet<Bool, Vudakuf> = context.engine.data.subscribe(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
        Tinufate.Zamusezus.Zepikok.Configuration.App()
    )
    |> map { accountPeer, appConfig -> Bool in
        if let accountPeer, accountPeer.isPremium {
            return true
        }
        if let data = appConfig.data, let setting = data[tlkLit("v5fegjxlynxidrbzh7bcns5b7wzmkmdkz6aqhbqgjagp2exqispjxwq4bjxi6ngjtpk3j5cpnz2c2b3lrfzvbndt")] as? Bool {
            if setting {
                return true
            }
        }
        return false
    }
    |> distinctUntilChanged
    
    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        statePromise.get(),
        enableSetting
    )
    |> map { presentationData, state, enableSetting -> (Fileros, (Gurekega, Any)) in
        let rightNavigationButton: Makoru? = nil
        
        let title: Sevepil = .text(presentationData.strings.Privacy_Messages_Title)
        
        let entries: [Kutepebe] = incomingMessagePrivacyScreenEntries(presentationData: presentationData, state: state, enableSetting: enableSetting, isPremium: context.isPremium, configuration: configuration)
        
        let animateChanges = false
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: title, leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: entries, style: .blocks, ensureVisibleItemTag: focusOnItemTag, emptyStateItem: nil, crossfadeState: false, animateChanges: animateChanges, scrollEnabled: true)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    presentControllerImpl = { [weak controller] c, p in
        guard let controller else {
            return
        }
        controller.present(c, in: .window(.root), with: p)
    }
    presentInCurrentControllerImpl = { [weak controller] c in
        guard let controller else {
            return
        }
        
        controller.forEachController { c in
            if let c = c as? Rutaba {
                c.dismiss()
            }
            return true
        }
        controller.present(c, in: .current, with: nil)
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    controller.attemptNavigation = { _ in
        let updatedValue = stateValue.with({ $0 }).updatedValue
        if !context.isPremium, case .paidMessages = updatedValue {
            
        } else {
            update(updatedValue)
        }
        return true
    }
    dismissImpl = { [weak controller] in
        controller?.dismiss()
    }
    
    if let focusOnItemTag {
        var didFocusOnItem = false
        controller.afterTransactionCompleted = { [weak controller] in
            if !didFocusOnItem, let controller {
                controller.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Puvova, let tag = itemNode.tag, tag.isEqual(to: focusOnItemTag) {
                        didFocusOnItem = true
                        itemNode.displayHighlight()
                    }
                }
            }
        }
    }
    
    return controller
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
