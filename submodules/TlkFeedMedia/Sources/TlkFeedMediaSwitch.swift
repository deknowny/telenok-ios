import Foundation
import UIKit
import TlkKernel
import TlkLook
import TlkAccountHub
import Laboseman
import Rebesosov
import Saforifod
import Negedezut
import TlkModel
import TlkFeedCore

/// The chat feed's media bubbles on our own drawer (S2a step 1, task t-telenok-ui-s2a-messages): the internal build
/// switch and the rule for which messages it draws. Off by default; nothing of it runs while it is off. Turned on by
/// the `-telenokFeedMedia YES` launch argument (UserDefaults' argument domain). Not a setting for people.
public enum TlkFeedMediaSwitch {
    /// Read on the list's threads; written only before a chat is shown.
    public static var isEnabled: Bool = UserDefaults.standard.bool(forKey: "telenokFeedMedia")

    /// Whether the photo bubble draws this message: one photo without a caption in a one-to-one chat with bubbles,
    /// its full size already on the device, drawn exactly as the chat's own photo bubble (OD-345). The decision on the
    /// message's content is the core's (`TlkFeedRoute` on the K1 snapshot); the chat's own context is checked here.
    /// Everything else (albums, videos, captions, replies, forwards, reactions, spoilers, timers, a photo still
    /// downloading, groups and channels, bubbles off) stays on the chat's own bubble in the same feed.
    public static func canDraw(_ item: ChatMessageItem) -> Bool {
        if !self.isEnabled {
            return false
        }
        guard case let .message(message, _, _, attributes, _) = item.content else {
            return false
        }
        if case .generic = attributes.contentTypeHint {
        } else {
            return false
        }
        let presentationData = item.presentationData
        if !presentationData.chatBubbleCorners.bubbleMode || !presentationData.chatBubbleCorners.hasTails || presentationData.isPreview {
            return false
        }
        if item.bubbleStyle != .bubble || item.associatedData.subject != nil || item.associatedData.presentsChannelPostAuthor || item.associatedData.isSuspiciousPeer || item.associatedData.hidesBubbleBackground {
            return false
        }
        guard case .peer = item.chatLocation else {
            return false
        }
        let accountPeerId = item.context.account.peerId
        if message.id.peerId.namespace != Namespaces.Peer.CloudUser || message.id.peerId == accountPeerId || message.id.peerId.isRepliesOrVerificationCodes {
            return false
        }
        if message.id.namespace != Namespaces.Message.Cloud {
            return false
        }
        if message.forwardInfo != nil || message.containsSecretMedia {
            return false
        }
        if message.flags.contains(.Failed) || (message.flags.isSending && !message.isSentOrAcknowledged) || attributes.updatingMedia != nil {
            return false
        }
        if message.isRestricted(platform: "ios", contentSettings: item.context.currentContentSettings.with { $0 }) {
            return false
        }
        if let author = message.author as? Veponis, author.botInfo != nil {
            return false
        }
        if message.tags.contains(.pinned) {
            return false
        }
        for attribute in message.attributes {
            if let attribute = attribute as? Fodamez {
                if !attribute.reactions.isEmpty {
                    return false
                }
            } else if attribute is Mozulivam || attribute is Fozivuti || attribute is Mozogos || attribute is Vefulane || attribute is Bazaze || attribute is Fenutur || attribute is Fozusera || attribute is Gipuki || attribute is Zatedog || attribute is Lomalit || attribute is Zofasisim || attribute is Genepa || attribute is Turulegir || attribute is Sogusafi || attribute is Feponob || attribute is Munefabel || attribute is Gikunuzo {
                return false
            }
        }

        // The content, decided on the core's snapshot.
        guard case .photo = TlkFeedRoute.cell(for: self.snapshot(message)) else {
            return false
        }
        guard let image = message.media.first as? Pelagif, image.video == nil, let representation = largestImageRepresentation(image.representations) else {
            return false
        }
        // Only a photo already on the device: the chat's download and progress states stay the chat's.
        if item.context.engine.resources.completedResourcePath(id: Pibapit.Id(representation.resource.id)) == nil {
            return false
        }
        return true
    }

    /// The message as the core's data contract sees it (K1). The photo's size is its largest picture's, as the chat
    /// lays it out.
    static func snapshot(_ message: EngineRawMessage) -> TlkMessage {
        var replyTo: TlkMessageID?
        for attribute in message.attributes {
            if let attribute = attribute as? Mozulivam {
                replyTo = self.messageID(attribute.messageId)
                break
            }
        }
        return TlkMessage(
            id: self.messageID(message.id),
            date: message.timestamp,
            author: message.author.map { TlkPeerID(rawValue: $0.id.toInt64()) },
            delivery: TlkDeliveryState.resolve(isIncoming: message.flags.contains(.Incoming), isFailed: message.flags.contains(.Failed), isUnsent: message.flags.contains(.Unsent)),
            text: message.text,
            media: message.media.map { self.mediaItem($0) },
            replyTo: replyTo,
            albumKey: message.groupingKey
        )
    }

    private static func messageID(_ id: Zinulunug.Id) -> TlkMessageID {
        return TlkMessageID(chat: TlkPeerID(rawValue: id.peerId.toInt64()), space: id.namespace, serial: id.id)
    }

    private static func mediaItem(_ media: EngineRawMedia) -> TlkMediaItem {
        let mediaId = media.id.map { TlkMediaID(space: $0.namespace, serial: $0.id) }
        if let image = media as? Pelagif {
            let dimensions = largestImageRepresentation(image.representations)?.dimensions
            return TlkMediaItem(id: mediaId, kind: .photo, pixelSize: dimensions.map { TlkPixelSize(width: $0.width, height: $0.height) })
        }
        if let file = media as? Zozomeki {
            let kind = TlkMediaKind.classify(mimeType: file.mimeType, isVoice: file.isVoice, isRoundVideo: file.isInstantVideo, isVideo: file.isVideo, isSticker: file.isSticker, isAnimation: file.isAnimated, isMusic: file.isMusic)
            return TlkMediaItem(id: mediaId, kind: kind, mimeType: file.mimeType, byteSize: file.size, pixelSize: file.dimensions.map { TlkPixelSize(width: $0.width, height: $0.height) }, duration: file.duration, fileName: file.fileName)
        }
        return TlkMediaItem(id: mediaId, kind: .other)
    }
}
