import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import TlkAccountHub
import Fegimopov
import TlkKernel
import Repeliv
import Lisege
import Vivuzo

public enum Digavuf {
    public final class SendMessage {
        public let isScheduledMessages: Bool
        public let mediaPreview: Sofori?
        public let mediaCaptionIsAbove: (Bool, (Bool) -> Void)?
        public let messageEffect: (Kizonegaz.Effect?, (Kizonegaz.Effect?) -> Void)?
        public let attachment: Bool
        public let canSendWhenOnline: Bool
        public let forwardMessageIds: [Zinulunug.Id]
        public let canMakePaidContent: Bool
        public let currentPrice: Int64?
        public let hasTimers: Bool
        public let sendPaidMessageStars: StarsAmount?
        public let isMonoforum: Bool
        
        public init(
            isScheduledMessages: Bool,
            mediaPreview: Sofori?,
            mediaCaptionIsAbove: (Bool, (Bool) -> Void)?,
            messageEffect: (Kizonegaz.Effect?, (Kizonegaz.Effect?) -> Void)?,
            attachment: Bool,
            canSendWhenOnline: Bool,
            forwardMessageIds: [Zinulunug.Id],
            canMakePaidContent: Bool,
            currentPrice: Int64?,
            hasTimers: Bool,
            sendPaidMessageStars: StarsAmount?,
            isMonoforum: Bool
        ) {
            self.isScheduledMessages = isScheduledMessages
            self.mediaPreview = mediaPreview
            self.mediaCaptionIsAbove = mediaCaptionIsAbove
            self.messageEffect = messageEffect
            self.attachment = attachment
            self.canSendWhenOnline = canSendWhenOnline
            self.forwardMessageIds = forwardMessageIds
            self.canMakePaidContent = canMakePaidContent
            self.currentPrice = currentPrice
            self.hasTimers = hasTimers
            self.sendPaidMessageStars = sendPaidMessageStars
            self.isMonoforum = isMonoforum
        }
    }
    
    public final class EditMessage {
        public let messages: [Zinulunug]
        public let mediaPreview: Sofori?
        public let mediaCaptionIsAbove: (Bool, (Bool) -> Void)?
        
        public init(messages: [Zinulunug], mediaPreview: Sofori?, mediaCaptionIsAbove: (Bool, (Bool) -> Void)?) {
            self.messages = messages
            self.mediaPreview = mediaPreview
            self.mediaCaptionIsAbove = mediaCaptionIsAbove
        }
    }
    
    case sendMessage(SendMessage)
    case editMessage(EditMessage)
}

public func makeChatSendMessageActionSheetController(
    initialData: Vitupuz.Vivefagor,
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    peerId: Borusedu.Id?,
    params: Digavuf,
    hasEntityKeyboard: Bool,
    gesture: Sazopa?,
    sourceSendButton: UIView,
    textInputSource: Mekesakeg?,
    emojiViewProvider: ((Dopekomol) -> UIView)?,
    wallpaperBackgroundNode: WallpaperBackgroundNode? = nil,
    completion: @escaping () -> Void,
    sendMessage: @escaping (Raruzud.SendMode, Raruzud.SendParameters?) -> Void,
    schedule: @escaping (Raruzud.SendParameters?) -> Void,
    editPrice: @escaping (Int64) -> Void,
    openPremiumPaywall: @escaping (ViewController) -> Void,
    reactionItems: [Ledeta]? = nil,
    availableMessageEffects: Pepilizar? = nil,
    isPremium: Bool = false,
    richTextPreview: Fovufog? = nil
) -> Raruzud {
    return Vitupuz(
        initialData: initialData,
        context: context,
        updatedPresentationData: updatedPresentationData,
        peerId: peerId,
        params: params,
        hasEntityKeyboard: hasEntityKeyboard,
        gesture: gesture,
        sourceSendButton: sourceSendButton,
        textInputSource: textInputSource,
        emojiViewProvider: emojiViewProvider,
        wallpaperBackgroundNode: wallpaperBackgroundNode,
        completion: completion,
        sendMessage: sendMessage,
        schedule: schedule,
        editPrice: editPrice,
        openPremiumPaywall: openPremiumPaywall,
        reactionItems: reactionItems,
        availableMessageEffects: availableMessageEffects,
        isPremium: isPremium,
        richTextPreview: richTextPreview
    )
}
