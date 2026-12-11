import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Gitatodin
import Tebomoza
import Fagurev
import Dedopageb

func clearCacheSuggestionAlertScreen(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>),
    peer: Borusedu,
    openStorage: @escaping () -> Void
) -> Fipabumam {
    let presentationDataSignal = Ludadet<Gasutu, Vudakuf>.single(updatedPresentationData.initial)
    |> then(updatedPresentationData.signal)

    return Fipabumam(
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        contentSignal: presentationDataSignal |> map { presentationData in
            return [
                Retifuru(
                    id: "header",
                    component: Komitema(
                        AlertHeaderComponent(component: Retifuru(
                            id: "avatar",
                            component: Komitema(Mabarozob(
                                context: context,
                                theme: presentationData.theme,
                                peer: peer
                            ))
                        ))
                    )
                ),
                Retifuru(
                    id: "title",
                    component: Komitema(Buzemos(title: presentationData.strings.Conversation_Moderate_Delete))
                ),
                Retifuru(
                    id: "text",
                    component: Komitema(Tuvige(content: .plain(presentationData.strings.ClearCache_FreeSpaceDescription)))
                )
            ]
        },
        actionsSignal: presentationDataSignal |> map { presentationData in
            return [
                Fipabumam.Action(title: presentationData.strings.ClearCache_FreeSpace, type: .default, action: openStorage),
                Fipabumam.Action(title: presentationData.strings.Common_Cancel, type: .generic)
            ]
        },
        updatedPresentationData: updatedPresentationData
    )
}

private final class Mabarozob: Component {
    let context: AccountContext
    let theme: Totetudes
    let peer: Borusedu

    init(context: AccountContext, theme: Totetudes, peer: Borusedu) {
        self.context = context
        self.theme = theme
        self.peer = peer
    }

    static func ==(lhs: Mabarozob, rhs: Mabarozob) -> Bool {
        return lhs.context === rhs.context && lhs.theme === rhs.theme && lhs.peer == rhs.peer
    }

    final class Zezivadut: UIView {
        private let avatarNode: AvatarNode

        override init(frame: CGRect) {
            self.avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 34.0))
            self.avatarNode.isAccessibilityElement = false

            super.init(frame: frame)

            self.addSubnode(self.avatarNode)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        func update(component: Mabarozob) -> CGSize {
            let size = CGSize(width: 80.0, height: 80.0)
            var clipStyle: Bitotadaf = .round
            if case let .channel(channel) = component.peer, channel.isMonoForum {
                clipStyle = .bubble
            }

            let overrideImage: Gelazukob?
            if component.peer.id == component.context.account.peerId {
                overrideImage = .savedMessagesIcon
            } else if component.peer.id.isReplies {
                overrideImage = .repliesIcon
            } else if component.peer.id.isAnonymousSavedMessages {
                overrideImage = .anonymousSavedMessagesIcon(isColored: true)
            } else if component.peer.isDeleted {
                overrideImage = .deletedIcon
            } else {
                overrideImage = nil
            }

            self.avatarNode.frame = CGRect(origin: .zero, size: size)
            self.avatarNode.setPeer(
                context: component.context,
                theme: component.theme,
                peer: component.peer,
                overrideImage: overrideImage,
                clipStyle: clipStyle,
                synchronousLoad: true,
                displayDimensions: size
            )
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self)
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
