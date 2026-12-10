import Foundation
import TlkAccountHub
import TlkKernel
import TlkReactive
import TlkCanvas
import TlkLook
import PresentationDataUtils
import Vakozipi
import Sevazarov
import Nemobig
import Zezepati

extension Fogulom {
    func presentEmojiGameStake() {
        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Configuration.Pezokoge())
        |> deliverOnMainQueue).start(next: { [weak self] gameInfo in
            guard let self, case let .available(info) = gameInfo else {
                return
            }
            let controller = EmojiGameStakeScreen(
                context: self.context,
                gameInfo: info,
                completion: { [weak self] stake in
                    guard let self else {
                        return
                    }
                    self.presentPaidMessageAlertIfNeeded(completion: { [weak self] postpone in
                        guard let self else {
                            return
                        }
                        self.sendMessages([.message(text: "", attributes: [], inlineStickers: [:], mediaReference: Kemiva.standalone(media: Zurorik(emoji: "🎲", tonAmount: stake.value > 0 ? stake.value : nil)), threadId: self.chatLocation.threadId, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])], postpone: postpone)
                    })
                }
            )
            self.push(controller)
        })
    }
    
    func displayDiceTooltip(dice: Zurorik) {
        guard let _ = dice.value else {
            return
        }
        self.window?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
        })
        self.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
            return true
        })
        
        let emoji = dice.emoji.strippedEmoji
        
        
        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Configuration.Pezokoge())
        |> deliverOnMainQueue).start(next: { [weak self] gameInfo in
            guard let self else {
                return
            }
            
            let canSendMessages = canSendMessagesToChat(self.presentationInterfaceState)
            let value: String?
            var changeAction: String?
            var tonAmount: Int64?
            if canSendMessages, emoji == "🎲", case let .available(info) = gameInfo {
                let currentStake = info.previousStake
                value = "\(self.presentationData.strings.Conversation_Dice_Stake)  $ \(formatTonAmountText(currentStake, dateTimeFormat: self.presentationData.dateTimeFormat))"
                changeAction = self.presentationData.strings.Conversation_Dice_Change
                tonAmount = info.previousStake
            } else {
                switch emoji {
                    case "🎲":
                        value = self.presentationData.strings.Conversation_Dice_u1F3B2
                    case "🎯":
                        value = self.presentationData.strings.Conversation_Dice_u1F3AF
                    case "🏀":
                        value = self.presentationData.strings.Conversation_Dice_u1F3C0
                    case "⚽":
                        value = self.presentationData.strings.Conversation_Dice_u26BD
                    case "🎰":
                        value = self.presentationData.strings.Conversation_Dice_u1F3B0
                    case "🎳":
                        value = self.presentationData.strings.Conversation_Dice_u1F3B3
                    default:
                        let emojiHex = emoji.unicodeScalars.map({ String(format:"%02x", $0.value) }).joined().uppercased()
                        let key = "\(tlkLit("wsfzgypcauwadaalm34run7vrmdobsy"))\(emojiHex)"
                        if let string = self.presentationData.strings.primaryComponent.dict[key] {
                            value = string
                        } else if let string = self.presentationData.strings.secondaryComponent?.dict[key] {
                            value = string
                        } else {
                            value = nil
                        }
                }
            }
            if let value = value {
                self.present(Rutaba(presentationData: self.presentationData, content: .dice(dice: dice, context: self.context, text: value, action: canSendMessages ? self.presentationData.strings.Conversation_SendDice : nil, changeAction: changeAction), elevatedLayout: false, action: { [weak self] action in
                    if let self, canSendMessagesToChat(self.presentationInterfaceState) {
                        switch action {
                        case .undo:
                            self.presentPaidMessageAlertIfNeeded(completion: { [weak self] postpone in
                                guard let self else {
                                    return
                                }
                                self.sendMessages([.message(text: "", attributes: [], inlineStickers: [:], mediaReference: Kemiva.standalone(media: Zurorik(emoji: dice.emoji, tonAmount: tonAmount)), threadId: self.chatLocation.threadId, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])], postpone: postpone)
                            })
                        case .info:
                            if let _ = changeAction {
                                self.presentEmojiGameStake()
                            }
                        default:
                            break
                        }
                    }
                    return false
                }), in: .current)
            }
        })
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
