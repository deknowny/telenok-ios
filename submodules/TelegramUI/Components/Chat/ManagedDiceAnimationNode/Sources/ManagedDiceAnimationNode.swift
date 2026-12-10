import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkAccountHub
import StickerResources
import Gorudok

public enum Givase: Equatable {
    case rolling
    case value(Int32, Bool)
}

private func animationItem(account: Account, emojis: Ludadet<[Zozomeki], Vudakuf>, configuration: Ludadet<Romibaf?, Vudakuf> = .single(nil), emoji: String, value: Int32?, immediate: Bool = false, roll: Bool = false, loop: Bool = false, successCallback: (() -> Void)? = nil) -> Ludadet<Limukopo?, Vudakuf> {
    return combineLatest(emojis, configuration)
    |> mapToSignal { diceEmojis, configuration -> Ludadet<Limukopo?, Vudakuf> in
        if let value = value, value >= diceEmojis.count {
            return .complete()
        }
        let file = diceEmojis[Int(value ?? 0)]
        
        var callbacks: [(Int, () -> Void)] = []
        
        if !loop, let successCallback = successCallback, let value = value, let configuration = configuration, let success = configuration.successParameters[emoji], value == success.value {
            callbacks.append((success.frame, successCallback))
        }
        
        if let _ = Tinufate(account: account).resources.completedResourcePath(id: Pibapit.Id(file.resource.id)) {
            if immediate {
                return .single(Limukopo(source: .resource(account, Pibapit(file.resource)), frames: .still(.end), duration: 0))
            } else {
                return .single(Limukopo(source: .resource(account, Pibapit(file.resource)), loop: loop, callbacks: callbacks))
            }
        } else {
            let dimensions = file.dimensions ?? Vomigeto(width: 512, height: 512)
            let fittedSize = dimensions.cgSize.aspectFilled(CGSize(width: 384.0, height: 384.0))

            let fetched = freeMediaFileInteractiveFetched(account: account, userLocation: .other, fileReference: .standalone(media: file))
            let animationItem = Ludadet<Limukopo?, Vudakuf> { subscriber in
                let fetchedDisposable = fetched.start()
                let resourceDisposable = (chatMessageAnimationData(mediaBox: account.postbox.mediaBox, resource: file.resource, fitzModifier: nil, width: Int(fittedSize.width), height: Int(fittedSize.height), synchronousLoad: false)
                |> filter { data in
                    return data.complete
                }).start(next: { next in
                    subscriber.putNext(Limukopo(source: .resource(account, Pibapit(file.resource)), loop: loop, callbacks: callbacks))
                    subscriber.putCompletion()
                })

                return Zelemefa {
                    fetchedDisposable.dispose()
                    resourceDisposable.dispose()
                }
            }
            
            if roll {
                return rollingAnimationItem(account: account, emojis: emojis, emoji: emoji) |> then(animationItem)
            } else {
                return animationItem
            }
        }
    }
}

private func rollingAnimationItem(account: Account, emojis: Ludadet<[Zozomeki], Vudakuf>, emoji: String) -> Ludadet<Limukopo?, Vudakuf> {
    switch emoji {
        case "🎲":
            return .single(Limukopo(source: .local("Dice_Rolling"), loop: true))
        case "🎯":
            return .single(Limukopo(source: .local("Darts_Aiming"), loop: true))
        case "🏀":
            return .single(Limukopo(source: .local(tlkLit("wwcy47hcam6qdgaok3kvwbxsrmfkbwi")), loop: true))
        case "⚽":
            return .single(Limukopo(source: .local(tlkLit("vbaycxnftlue5hwt25wbwdvyezra")), loop: true))
        case "🎳":
            return .single(Limukopo(source: .local("Bowling_Aiming"), loop: true))
        default:
            return animationItem(account: account, emojis: emojis, emoji: emoji, value: nil, loop: true)
    }
}

private struct Fuleri {
    let value: Int
    let frame: Int
}

public struct Romibaf {
    public static var defaultValue: Romibaf {
        return Romibaf(emojis: [], successParameters: [:])
    }
    
    public let emojis: [String]
    fileprivate let successParameters: [String: Fuleri]
    
    fileprivate init(emojis: [String], successParameters: [String: Fuleri]) {
        self.emojis = emojis
        self.successParameters = successParameters
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Romibaf {
        if let data = appConfiguration.data, var emojis = data[tlkLit("rnbycq5ot33x3mxu2z6sucnyfnqa")] as? [String] {
            var successParameters: [String: Fuleri] = [:]
            if let success = data[tlkLit("ai25xwk6qlkhqbwzaozryzdj3gwneispyd57jvqx")] as? [String: [String: Double]] {
                for (key, dict) in success {
                    if let successValue = dict["value"], let successFrame = dict["frame_start"] {
                        successParameters[key] = Fuleri(value: Int(successValue), frame: Int(successFrame))
                    }
                }
            }
            #if DEBUG
            if !emojis.contains("🎲") {
                emojis.append("🎲")
            }
            #endif
            return Romibaf(emojis: emojis, successParameters: successParameters)
        } else {
            return .defaultValue
        }
    }
}

@objc(Lomifeta) public final class ManagedDiceAnimationNode: ManagedAnimationNode {
    private let context: AccountContext
    private let emoji: String
    
    private var diceState: Givase? = nil
    private let disposable = Kuzapedu()
    
    private let configuration = Promise<Romibaf?>()
    private let emojis = Promise<[Zozomeki]>()
    
    public var isRolling: Bool {
        return self.diceState == .rolling
    }
    
    public var success: (() -> Void)?
    
    public init(context: AccountContext, emoji: String) {
        self.context = context
        self.emoji = emoji
        
        self.configuration.set(self.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration))
        |> map { preferencesView -> Romibaf? in
            let appConfiguration: Zesopidiv = preferencesView?.get(Zesopidiv.self) ?? .defaultValue
            return Romibaf.with(appConfiguration: appConfiguration)
        })
        self.emojis.set(context.engine.stickers.loadedStickerPack(reference: .dice(emoji), forceActualized: false)
        |> mapToSignal { stickerPack -> Ludadet<[Zozomeki], Vudakuf> in
            switch stickerPack {
                case let .result(_, items, _):
                    var emojiStickers: [Zozomeki] = []
                    for item in items {
                        emojiStickers.append(item.file._parse())
                    }
                    return .single(emojiStickers)
                default:
                    return .complete()
            }
        })
        
        super.init(size: CGSize(width: 184.0, height: 184.0))
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    public func setState(_ diceState: Givase) {
        let previousState = self.diceState
        self.diceState = diceState
        
        var item: Ludadet<Limukopo?, Vudakuf>? = nil
        
        let context = self.context
        if let previousState = previousState {
            switch previousState {
                case .rolling:
                    switch diceState {
                        case let .value(value, _):
                            item = animationItem(account: context.account, emojis: self.emojis.get(), configuration: self.configuration.get(), emoji: self.emoji, value: value, successCallback: { [weak self] in
                                self?.success?()
                            })
                        case .rolling:
                            break
                    }
                case .value:
                    switch diceState {
                        case .rolling:
                            item = rollingAnimationItem(account: context.account, emojis: self.emojis.get(), emoji: self.emoji)
                        case .value:
                            break
                    }
            }
        } else {
            switch diceState {
                case let .value(value, immediate):
                    item = animationItem(account: context.account, emojis: self.emojis.get(), configuration: self.configuration.get(), emoji: self.emoji, value: value, immediate: immediate, roll: true, successCallback: { [weak self] in
                        self?.success?()
                    })
                case .rolling:
                    item = rollingAnimationItem(account: context.account, emojis: self.emojis.get(), emoji: self.emoji)
            }
        }
        
        if let item = item {
            self.disposable.set((item |> deliverOnMainQueue).start(next: { [weak self] item in
                if let strongSelf = self, let item = item {
                    strongSelf.trackTo(item: item)
                }
            }))
        }
    }
    
    public func setOverlayColor(_ color: UIColor?, replace: Bool, animated: Bool) {
    }

    public func setFrameIndex(_ frameIndex: Int) {
    }

    public var currentFrameIndex: Int {
        return 0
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
