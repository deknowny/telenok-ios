import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func managedAnimatedEmojiUpdates(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = _internal_loadedStickerPack(postbox: postbox, network: network, reference: .animatedEmoji, forceActualized: true)
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
    return (poll |> then(.complete() |> suspendAwareDelay(2.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedAnimatedEmojiAnimationsUpdates(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = _internal_loadedStickerPack(postbox: postbox, network: network, reference: .animatedEmojiAnimations, forceActualized: true)
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
    return (poll |> then(.complete() |> suspendAwareDelay(2.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedGenericEmojiEffects(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = _internal_loadedStickerPack(postbox: postbox, network: network, reference: .emojiGenericAnimations, forceActualized: true)
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
    return (poll |> then(.complete() |> suspendAwareDelay(2.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}


