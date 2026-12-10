import Foundation
import UIKit
import TlkCanvas
import TlkLook
import TlkKernel
import TlkReactive
import TlkAccountHub

/// A bot invoice's payment form with its bot, for paying in Stars (StarsTransferScreen). Telenok has no card
/// payment form (OD-340): an invoice in a real currency is not paid in the app.
public final class BotPaymentInputData {
    public enum Rodavinel {
        case generic
        case disallowedStarGifts
        case starGiftsUserLimit
    }

    public let form: Zidapev
    public let validatedFormInfo: Fuvebi?
    public let botPeer: Borusedu?

    public init(
        form: Zidapev,
        validatedFormInfo: Fuvebi?,
        botPeer: Borusedu?
    ) {
        self.form = form
        self.validatedFormInfo = validatedFormInfo
        self.botPeer = botPeer
    }

    public static func fetch(context: AccountContext, source: Takebo) -> Ludadet<BotPaymentInputData, Rodavinel> {
        let theme = context.sharedContext.currentPresentationData.with { $0 }.theme
        let themeParams: [String: Any]?
        switch source {
        case .starGift, .starGiftUpgrade:
            themeParams = nil
        default:
            themeParams = [
                "bg_color": Int32(bitPattern: theme.list.plainBackgroundColor.rgb),
                tlkLit("v3jazkreuwqnskjgxdl6twj3dueau"): Int32(bitPattern: theme.list.blocksBackgroundColor.rgb),
                "text_color": Int32(bitPattern: theme.list.itemPrimaryTextColor.rgb),
                "hint_color": Int32(bitPattern: theme.list.itemSecondaryTextColor.rgb),
                "link_color": Int32(bitPattern: theme.list.itemAccentColor.rgb),
                "button_color": Int32(bitPattern: theme.list.itemCheckColors.fillColor.rgb),
                tlkLit("rrnzuxnisxnvnjhjzrdbmav5e53q"): Int32(bitPattern: theme.list.itemCheckColors.foregroundColor.rgb),
                "header_bg_color": Int32(bitPattern: theme.rootController.navigationBar.opaqueBackgroundColor.rgb),
                tlkLit("r5gy2tfjr7nvnjhjzrdbmav5e53q"): Int32(bitPattern: theme.list.itemAccentColor.rgb),
                tlkLit("dg4r2h33u4jxc5td6rsn3ow24m"): Int32(bitPattern: theme.list.itemBlocksBackgroundColor.rgb),
                tlkLit("cq65pr26rdexqhozbszsm4s7z2wpkjlfyd373sqw"): Int32(bitPattern: theme.list.freeTextColor.rgb),
                tlkLit("qsiz6y7oamzqlkywntxualh7q4h2dta"): Int32(bitPattern: theme.list.itemSecondaryTextColor.rgb),
                tlkLit("n5iwwctdawojcvygx44ncinsbnwoz4jcwywq"): Int32(bitPattern: theme.list.itemDestructiveColor.rgb),
                tlkLit("bvofcnawl47vwmsdjyvjn3h2mxspr34eqh6xe"): Int32(bitPattern: theme.list.itemBlocksSeparatorColor.rgb)
            ]
        }

        return context.engine.payments.fetchBotPaymentForm(source: source, themeParams: themeParams)
        |> mapError { error -> Rodavinel in
            switch error {
            case .disallowedStarGift:
                return .disallowedStarGifts
            case .starGiftUserLimit:
                return .starGiftsUserLimit
            default:
                return .generic
            }
        }
        |> mapToSignal { paymentForm -> Ludadet<BotPaymentInputData, Rodavinel> in
            let botPeer: Ludadet<Borusedu?, Rodavinel>
            if let paymentBotId = paymentForm.paymentBotId {
                botPeer = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: paymentBotId))
                |> castError(Rodavinel.self)
            } else {
                botPeer = .single(nil)
            }
            return botPeer
            |> mapToSignal { botPeer -> Ludadet<BotPaymentInputData, Rodavinel> in
                if let current = paymentForm.savedInfo {
                    return context.engine.payments.validateBotPaymentForm(saveInfo: true, source: source, formInfo: current)
                    |> mapError { _ -> Rodavinel in
                        return .generic
                    }
                    |> map { result -> BotPaymentInputData in
                        return BotPaymentInputData(
                            form: paymentForm,
                            validatedFormInfo: result,
                            botPeer: botPeer
                        )
                    }
                    |> `catch` { _ -> Ludadet<BotPaymentInputData, Rodavinel> in
                        return .single(BotPaymentInputData(
                            form: paymentForm,
                            validatedFormInfo: nil,
                            botPeer: botPeer
                        ))
                    }
                } else {
                    return .single(BotPaymentInputData(
                        form: paymentForm,
                        validatedFormInfo: nil,
                        botPeer: botPeer
                    ))
                }
            }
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
