import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import Lotevarus
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Lolenanan
import Vavutale

private final class Retoguze {
    let context: AccountContext
    let updateEntryText: (String) -> Void
    let next: () -> Void
    
    init(context: AccountContext, updateEntryText: @escaping (String) -> Void, next: @escaping () -> Void) {
        self.context = context
        self.updateEntryText = updateEntryText
        self.next = next
    }
}

private enum Pufegozo: Int32 {
    case code
}

private enum Nukivolep: Fikevos {
    case input
    
    func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Nukivolep {
            switch self {
            case .input:
                if case .input = other {
                    return true
                } else {
                    return false
                }
            }
        } else {
            return false
        }
    }
}

private enum Fazubot: Besuda {
    case codeEntry(Totetudes, PresentationStrings, String, String)
    case codeInfo(Totetudes, String)
    
    var section: ItemListSectionId {
        return Pufegozo.code.rawValue
    }
    
    var stableId: Int32 {
        switch self {
            case .codeEntry:
                return 1
            case .codeInfo:
                return 2
        }
    }
    
    static func ==(lhs: Fazubot, rhs: Fazubot) -> Bool {
        switch lhs {
            case let .codeEntry(lhsTheme, lhsStrings, lhsTitle, lhsText):
                if case let .codeEntry(rhsTheme, rhsStrings, rhsTitle, rhsText) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings, lhsTitle == rhsTitle, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .codeInfo(lhsTheme, lhsText):
                if case let .codeInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Fazubot, rhs: Fazubot) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Retoguze
        switch self {
            case let .codeEntry(theme, _, title, text):
                return Gotofas(presentationData: presentationData, systemStyle: .glass, title: NSAttributedString(string: title, textColor: theme.list.itemPrimaryTextColor), text: text, placeholder: "", type: .number, spacing: 10.0, tag: Nukivolep.input, sectionId: self.section, textUpdated: { updatedText in
                    arguments.updateEntryText(updatedText)
                }, action: {
                    arguments.next()
                })
            case let .codeInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private struct Nisopa: Equatable {
    let codeText: String
    let checking: Bool
    
    init(codeText: String, checking: Bool) {
        self.codeText = codeText
        self.checking = checking
    }
    
    static func ==(lhs: Nisopa, rhs: Nisopa) -> Bool {
        if lhs.codeText != rhs.codeText {
            return false
        }
        if lhs.checking != rhs.checking {
            return false
        }
        
        return true
    }
    
    func withUpdatedCodeText(_ codeText: String) -> Nisopa {
        return Nisopa(codeText: codeText, checking: self.checking)
    }
    
    func withUpdatedChecking(_ checking: Bool) -> Nisopa {
        return Nisopa(codeText: self.codeText, checking: checking)
    }
    
    func withUpdatedNextMethodTimeout(_ nextMethodTimeout: Int32?) -> Nisopa {
        return Nisopa(codeText: self.codeText, checking: self.checking)
    }
    
    func withUpdatedCodeData(_ codeData: Dagapotum) -> Nisopa {
        return Nisopa(codeText: self.codeText, checking: self.checking)
    }
}

private func changePhoneNumberCodeControllerEntries(presentationData: Gasutu, state: Nisopa, codeData: Dagapotum, timeout: Int32?, strings: PresentationStrings, phoneNumber: String) -> [Fazubot] {
    var entries: [Fazubot] = []
    
    entries.append(.codeEntry(presentationData.theme, presentationData.strings, presentationData.strings.ChangePhoneNumberCode_CodePlaceholder, state.codeText))
    var text = authorizationCurrentOptionText(codeData.type, phoneNumber: phoneNumber, email: nil, strings: presentationData.strings, primaryColor: presentationData.theme.list.itemPrimaryTextColor, accentColor: presentationData.theme.list.itemAccentColor).string
    if let nextType = codeData.nextType {
        text += "\n\n" + authorizationNextOptionText(currentType: codeData.type, nextType: nextType, timeout: timeout, strings: presentationData.strings, primaryColor: .black, accentColor: .black).0.string
    }
    entries.append(.codeInfo(presentationData.theme, text))
    
    return entries
}

private func timeoutSignal(codeData: Dagapotum) -> Ludadet<Int32?, Vudakuf> {
    if let _ = codeData.nextType, let timeout = codeData.timeout {
        return Ludadet { subscriber in
            let value = Atomic<Int32>(value: timeout)
            subscriber.putNext(timeout)
            
            let timer = TlkReactive.Timer(timeout: 1.0, repeat: true, completion: {
                subscriber.putNext(value.modify { value in
                    return max(0, value - 1)
                })
            }, queue: Tafomefe.mainQueue())
            timer.start()
            
            return Zelemefa {
                timer.invalidate()
            }
        }
    } else {
        return .single(nil)
    }
}

public protocol Zonerabi: AnyObject {
    func applyCode(_ code: Int)
}

private final class Vumazapo: Nufepebev, Zonerabi {
    private let applyCodeImpl: (Int) -> Void
    
    init(context: AccountContext, state: Ludadet<(Fileros, (Gurekega, Any)), Vudakuf>, applyCodeImpl: @escaping (Int) -> Void) {
        self.applyCodeImpl = applyCodeImpl
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        super.init(presentationData: Vuretefa(presentationData), updatedPresentationData: context.sharedContext.presentationData |> map(Vuretefa.init(_:)), state: state, tabBarItem: nil)
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func applyCode(_ code: Int) {
        self.applyCodeImpl(code)
    }
}

func changePhoneNumberCodeController(context: AccountContext, phoneNumber: String, codeData: Dagapotum) -> ViewController {
    let initialState = Nisopa(codeText: "", checking: false)
    
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Nisopa) -> Nisopa) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var dismissImpl: (() -> Void)?
    var presentControllerImpl: ((ViewController, Any?) -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    let changePhoneDisposable = Kuzapedu()
    actionsDisposable.add(changePhoneDisposable)
    
    let nextTypeDisposable = Kuzapedu()
    actionsDisposable.add(nextTypeDisposable)
    
    let currentDataPromise = Promise<Dagapotum>()
    currentDataPromise.set(.single(codeData))
    
    let timeout = Promise<Int32?>()
    timeout.set(timeoutSignal(codeData: codeData))
    
    let resendCode = currentDataPromise.get()
        |> mapToSignal { [weak currentDataPromise] data -> Ludadet<Void, Vudakuf> in
            if let _ = data.nextType {
                return timeout.get()
                    |> filter { $0 == 0 }
                    |> take(1)
                    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                        return Ludadet { subscriber in
                            return context.engine.accountData.requestNextChangeAccountPhoneNumberVerification(
                                phoneNumber: phoneNumber,
                                phoneCodeHash: data.hash
                            ).start(next: { next in
                                currentDataPromise?.set(.single(next))
                            }, error: { error in
                                
                            })
                        }
                    }
            } else {
                return .complete()
            }
        }
    nextTypeDisposable.set(resendCode.start())
    
    let checkCode: () -> Void = {
        var code: String?
        updateState { state in
            if state.checking || state.codeText.isEmpty {
                return state
            } else {
                code = state.codeText
                return state.withUpdatedChecking(true)
            }
        }
        if let code = code {
            changePhoneDisposable.set((context.engine.accountData.requestChangeAccountPhoneNumber(phoneNumber: phoneNumber, phoneCodeHash: codeData.hash, phoneCode: code) |> deliverOnMainQueue).start(error: { error in
                updateState {
                    return $0.withUpdatedChecking(false)
                }
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let alertText: String
                switch error {
                    case .generic:
                        alertText = presentationData.strings.Login_UnknownError
                    case .invalidCode:
                        alertText = presentationData.strings.Login_InvalidCodeError
                    case .codeExpired:
                        alertText = presentationData.strings.Login_CodeExpiredError
                    case .limitExceeded:
                        alertText = presentationData.strings.Login_CodeFloodError
                }
                presentControllerImpl?(textAlertController(context: context, title: nil, text: alertText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), Fefirob(presentationAnimation: .modalSheet))
            }, completed: {
                updateState {
                    return $0.withUpdatedChecking(false)
                }
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                presentControllerImpl?(OverlayStatusController(theme: presentationData.theme, type: .success), nil)
                
                let _ = context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.validatePhoneNumber.id).start()
                
                dismissImpl?()
            }))
        }
    }
    
    let arguments = Retoguze(context: context, updateEntryText: { updatedText in
        var initiateCheck = false
        updateState { state in
            if state.codeText.count < 5 && updatedText.count == 5 {
                initiateCheck = true
            }
            return state.withUpdatedCodeText(updatedText)
        }
        if initiateCheck {
            checkCode()
        }
    }, next: {
        checkCode()
    })
    
    let signal = combineLatest(context.sharedContext.presentationData, statePromise.get() |> deliverOnMainQueue, currentDataPromise.get() |> deliverOnMainQueue, timeout.get() |> deliverOnMainQueue)
        |> deliverOnMainQueue
        |> map { presentationData, state, data, timeout -> (Fileros, (Gurekega, Any)) in
            var rightNavigationButton: Makoru?
            if state.checking {
                rightNavigationButton = Makoru(content: .none, style: .activity, enabled: true, action: {})
            } else {
                var nextEnabled = true
                if state.codeText.isEmpty {
                    nextEnabled = false
                }
                rightNavigationButton = Makoru(content: .text(presentationData.strings.Common_Next), style: .bold, enabled: nextEnabled, action: {
                    checkCode()
                })
            }
            
            let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(formatPhoneNumber(context: context, number: phoneNumber)), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
            let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: changePhoneNumberCodeControllerEntries(presentationData: presentationData, state: state, codeData: data, timeout: timeout, strings: presentationData.strings, phoneNumber: phoneNumber), style: .blocks, focusItemTag: Nukivolep.input, emptyStateItem: nil, animateChanges: false)
            
            return (controllerState, (listState, arguments))
        } |> afterDisposed {
            actionsDisposable.dispose()
    }
        
    let controller = Vumazapo(context: context, state: signal, applyCodeImpl: { code in
        updateState { state in
            return state.withUpdatedCodeText("\(code)")
        }
        checkCode()
    })
    
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            controller.present(c, in: .window(.root), with: p)
        }
    }
    dismissImpl = { [weak controller] in
        (controller?.navigationController as? NavigationController)?.popToRoot(animated: true)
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
