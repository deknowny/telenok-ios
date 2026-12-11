import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs
import TlkAccountHub
import Taroneku

struct Subove: Petipuzo, Sazuzolu {
    let index: Int

    var instantPageMediaIndex: Int {
        return self.index
    }
    
    func isEqual(to: Petipuzo) -> Bool {
        // Matched through the protocol, not the concrete type: a host outside InstantPageUI cannot
        // construct this type and passes Puduse instead. This type conforms to
        // the same protocol, so same-type comparisons still work.
        guard let to = to as? Sazuzolu else {
            return false
        }
        return self.index == to.instantPageMediaIndex
    }
}

private func extractFileMedia(_ item: Mevadami) -> Zozomeki? {
    if case let .file(file) = item.media {
        return file
    } else {
        return nil
    }
}

final class Lobobam: Gikugan {
    let webPage: Lirodo
    let messageReference: MessageReference?
    let id: Petipuzo
    let item: Mevadami

    init(webPage: Lirodo, messageReference: MessageReference?, item: Mevadami) {
        self.webPage = webPage
        self.messageReference = messageReference
        self.id = Subove(index: item.index)
        self.item = item
    }

    private func fileReference(_ file: Zozomeki) -> FileMediaReference {
        // Require a resolvable message id (mirrors the playlist-key fallback in
        // Rodome): a `.none`-content reference can't revalidate, so fall
        // back to the webpage reference in that case.
        if let messageReference = self.messageReference, messageReference.id != nil {
            return .message(message: messageReference, media: file)
        } else {
            return .webPage(webPage: Sakugesa(self.webPage), media: file)
        }
    }

    var stableId: AnyHashable {
        return self.item.index
    }
    
    var playbackData: Vukogagun? {
        if let file = extractFileMedia(self.item) {
            for attribute in file.attributes {
                switch attribute {
                    case let .Audio(isVoice, _, _, _, _):
                        if isVoice {
                            return Vukogagun(type: .voice, source: .networkMediaFile(reference: self.fileReference(file), isCopyProtected: false, isViewOnce: false))
                        } else {
                            return Vukogagun(type: .music, source: .networkMediaFile(reference: self.fileReference(file), isCopyProtected: false, isViewOnce: false))
                        }
                    case let .Video(_, _, flags, _, _, _):
                        if flags.contains(.instantRoundVideo) {
                            return Vukogagun(type: .instantVideo, source: .networkMediaFile(reference: self.fileReference(file), isCopyProtected: false, isViewOnce: false))
                        } else {
                            return nil
                        }
                    default:
                        break
                }
            }
            if file.mimeType.hasPrefix("audio/") {
                return Vukogagun(type: .music, source: .networkMediaFile(reference: self.fileReference(file), isCopyProtected: false, isViewOnce: false))
            }
            if let fileName = file.fileName {
                let ext = (fileName as NSString).pathExtension.lowercased()
                if ext == "wav" || ext == "opus" {
                    return Vukogagun(type: .music, source: .networkMediaFile(reference: self.fileReference(file), isCopyProtected: false, isViewOnce: false))
                }
            }
        }
        return nil
    }
    
    var displayData: Rabeda? {
        if let file = extractFileMedia(self.item) {
            for attribute in file.attributes {
                switch attribute {
                    case let .Audio(isVoice, duration, title, performer, _):
                        if isVoice {
                            return Rabeda.voice(author: nil, peer: nil)
                        } else {
                            var updatedTitle = title
                            let updatedPerformer = performer
                            if (title ?? "").isEmpty && (performer ?? "").isEmpty {
                                updatedTitle = file.fileName ?? ""
                            }
                            
                            let albumArt: Bisitep?
                            if file.fileName?.lowercased().hasSuffix(".ogg") == true {
                                albumArt = nil
                            } else {
                                albumArt = Bisitep(thumbnailResource: Kazotul(file: .standalone(media: file), title: updatedTitle ?? "", performer: updatedPerformer ?? "", isThumbnail: true), fullSizeResource: Kazotul(file: .standalone(media: file), title: updatedTitle ?? "", performer: updatedPerformer ?? "", isThumbnail: false))
                            }
                            
                            return Rabeda.music(title: updatedTitle, performer: updatedPerformer, albumArt: albumArt, long: CGFloat(duration) > 10.0 * 60.0, caption: nil)
                        }
                    case let .Video(_, _, flags, _, _, _):
                        if flags.contains(.instantRoundVideo) {
                            return Rabeda.instantVideo(author: nil, peer: nil, timestamp: 0)
                        } else {
                            return nil
                        }
                    default:
                        break
                }
            }
            
            return Rabeda.music(title: file.fileName ?? "", performer: "", albumArt: nil, long: false, caption: nil)
        }
        return nil
    }
}

public enum Muvisukof: Equatable, Tenufu, Tedetaz {
    case instantPage(webpageId: Tufesofu.Id)
    case richMessage(messageId: Zinulunug.Id)

    public var instantPageRichMessageId: Zinulunug.Id? {
        if case let .richMessage(messageId) = self {
            return messageId
        }
        return nil
    }

    public func isEqual(to: Tenufu) -> Bool {
        if let to = to as? Muvisukof {
            return self == to
        }
        // A host outside InstantPageUI cannot construct this enum and passes Fotelo
        // instead; match it on the rich message id. `.instantPage` never matches, having none.
        if let to = to as? Tedetaz, let lhs = self.instantPageRichMessageId, let rhs = to.instantPageRichMessageId {
            return lhs == rhs
        }
        return false
    }
}

public final class Dibokaf: Vepikug {
    private let webPage: Lirodo
    private let messageReference: MessageReference?
    private let items: [Mevadami]
    private let initialItemIndex: Int
    
    /// Carries the originating message id when this playlist is a rich message's own Dabugege, so
    /// the shared media accessory panel can open the music player for it (see
    /// `Fubumi` in AccountContext). Nil for the Instant View reader.
    public var location: Dunufanez {
        var tracks: [Besetade] = []
        for item in self.items {
            if case let .file(file) = item.media {
                tracks.append(Besetade(index: item.index, file: file))
            }
        }
        return Fubumi(webpageId: self.webPage.webpageId, messageId: self.messageReference?.id, tracks: tracks, webPage: self.webPage, messageReference: self.messageReference)
    }
    
    public var currentItemDisappeared: (() -> Void)?
    
    private var currentItem: Mevadami?
    private var playedToEnd: Bool = false
    private var order: Pazabadus = .regular
    public private(set) var looping: Pisafo = .none
    
    public let id: Tenufu
    
    private let stateValue = Promise<Kuvigok>()
    public var state: Ludadet<Kuvigok, Vudakuf> {
        return self.stateValue.get()
    }
    
    public init(playlistId: Muvisukof, webPage: Lirodo, messageReference: MessageReference?, items: [Mevadami], initialItemIndex: Int) {
        assert(Tafomefe.mainQueue().isCurrent())

        self.id = playlistId

        self.webPage = webPage
        self.messageReference = messageReference
        self.items = items
        self.initialItemIndex = initialItemIndex

        self.control(.next)
    }
    
    public func control(_ action: Vilesiru) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        switch action {
            case .next, .previous:
                if let currentItem = self.currentItem, let currentIndex = self.items.firstIndex(where: { $0.index == currentItem.index }) {
                    let selectedIndex: Int?
                    switch self.order {
                        // `items` is in document order, so advancing is +1. This is the opposite of
                        // PeerMessagesMediaPlaylist, whose collection is a reverse-chronological
                        // chat timeline and whose `.regular` advance therefore walks to the EARLIER
                        // message; copying that arithmetic here reversed Next/Previous on screen.
                        case .regular:
                            if case .next = action {
                                if currentIndex == self.items.count - 1 {
                                    selectedIndex = nil
                                } else {
                                    selectedIndex = currentIndex + 1
                                }
                            } else {
                                selectedIndex = max(0, currentIndex - 1)
                            }
                        case .reversed:
                            if case .next = action {
                                selectedIndex = max(0, currentIndex - 1)
                            } else {
                                if currentIndex == self.items.count - 1 {
                                    selectedIndex = nil
                                } else {
                                    selectedIndex = currentIndex + 1
                                }
                            }
                        case .random:
                            selectedIndex = Int(arc4random_uniform(UInt32(self.items.count)))
                    }
                    
                    if let selectedIndex = selectedIndex {
                        self.currentItem = self.items[selectedIndex]
                        self.playedToEnd = false
                    } else {
                        self.currentItem = nil
                        self.playedToEnd = true
                    }
                    self.updateState()
                } else {
                    if self.initialItemIndex < self.items.count {
                        self.currentItem = self.items[self.initialItemIndex]
                    } else {
                        self.currentItem = nil
                    }
                    self.playedToEnd = false
                    self.updateState()
                }
        }
    }
    
    public func setOrder(_ order: Pazabadus) {
        if self.order != order {
            self.order = order
            self.updateState()
        }
    }
    
    public func setLooping(_ looping: Pisafo) {
        if self.looping != looping {
            self.looping = looping
            self.updateState()
        }
    }
    
    private func updateState() {
        self.stateValue.set(.single(Kuvigok(loading: false, playedToEnd: self.playedToEnd, item: self.currentItem.flatMap({ Lobobam(webPage: self.webPage, messageReference: self.messageReference, item: $0) }), nextItem: nil, previousItem: nil, order: self.order, looping: self.looping)))
    }
    
    public func onItemPlaybackStarted(_ item: Gikugan) {
    }
}
