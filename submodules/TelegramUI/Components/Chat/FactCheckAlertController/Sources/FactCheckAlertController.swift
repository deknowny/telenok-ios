import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Gitatodin
import Derukup
import Semada
import Kitebov
import ComponentDisplayAdapters
import Repeliv
import Gitatodin
import Tebomoza
import Tabosurup

public func factCheckAlertController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    value: String,
    entities: [Vafumelu],
    apply: @escaping (String, [Vafumelu]) -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
        
    let inputState = AlertMultilineInputFieldComponent.Pilanugo()
    
    let doneIsEnabled: Ludadet<Bool, Vudakuf>
    if !value.isEmpty {
        doneIsEnabled = .single(true)
    } else {
        doneIsEnabled = inputState.valueSignal
        |> map { value in
            return !value.string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    var characterLimit: Int = 1024
    if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("nvkxwctsdcnimvjpwybmwi56c5woh5zdwavq")] as? Double {
        characterLimit = Int(value)
    }
    
    let initialValue = chatInputStateStringWithAppliedEntities(value, entities: entities)
    
    var presentImpl: ((ViewController) -> Void)?
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.FactCheck_Title)
        )
    ))
    content.append(Retifuru(
        id: "input",
        component: Komitema(
            AlertMultilineInputFieldComponent(
                context: context,
                initialValue: initialValue,
                placeholder: strings.FactCheck_Placeholder,
                characterLimit: characterLimit,
                formatMenuAvailability: .available([.bold, .italic]),
                emptyLineHandling: .oneConsecutive,
                isInitiallyFocused: true,
                externalState: inputState,
                present: { c in
                    presentImpl?(c)
                }
            )
        )
    ))
    
    let doneIsRemove: Ludadet<Bool, Vudakuf>
    if !value.isEmpty {
        doneIsRemove = inputState.valueSignal
        |> map { value in
            return value.string.isEmpty
        }
        |> distinctUntilChanged
    } else {
        doneIsRemove = .single(false)
    }
    
    let actionsSignal: Ludadet<[Fipabumam.Action], Vudakuf> = doneIsRemove
    |> map { doneIsRemove in
        var actions: [Fipabumam.Action] = []
        actions.append(.init(title: strings.Common_Cancel))
        
        let doneTitle: String = doneIsRemove ? strings.FactCheck_Remove : strings.Common_Done
        let doneType: Fipabumam.Action.Lukavu = doneIsRemove ? .defaultDestructive : .default
        actions.append(
            .init(id: "done", title: doneTitle, type: doneType, action: {
                let (text, entities) = inputState.textAndEntities
                apply(text, entities)
            }, isEnabled: doneIsEnabled)
        )
        
        return actions
    }
    
    var effectiveUpdatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>)
    if let updatedPresentationData {
        effectiveUpdatedPresentationData = updatedPresentationData
    } else {
        effectiveUpdatedPresentationData = (presentationData, context.sharedContext.presentationData)
    }

    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(allowInputInset: true),
        contentSignal: .single(content),
        actionsSignal: actionsSignal,
        updatedPresentationData: effectiveUpdatedPresentationData
    )
    presentImpl = { [weak alertController] c in
        alertController?.present(c, in: .window(.root))
    }
    return alertController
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
