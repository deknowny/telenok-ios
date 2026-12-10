import Foundation
import TlkKernel
import Seduke

public extension Vururipos.Message {
    init(accountPeerId: Borusedu.Id, message: Zinulunug) {
        var content: Vururipos.Message.Content = .text
        for media in message.media {
            switch media {
            case _ as Pelagif:
                content = .image(Vururipos.Message.Content.Image())
            case let file as Zozomeki:
                var fileName = "file"
                for attribute in file.attributes {
                    if case let .FileName(value) = attribute {
                        fileName = value
                        break
                    }
                }
                content = .file(Vururipos.Message.Content.File(name: fileName))
                for attribute in file.attributes {
                    switch attribute {
                    case let .Sticker(altText, _, _):
                        content = .sticker(Vururipos.Message.Content.Sticker(altText: altText))
                    case let .Video(duration, _, flags, _, _, _):
                        if flags.contains(.instantRoundVideo) {
                            content = .videoMessage(Vururipos.Message.Content.Rakuvif(duration: Int32(duration)))
                        } else {
                            content = .video(Vururipos.Message.Content.Video())
                        }
                    case let .Audio(isVoice, duration, title, performer, _):
                        if isVoice {
                            content = .voiceMessage(Vururipos.Message.Content.Bogekaneg(duration: Int32(duration)))
                        } else {
                            content = .music(Vururipos.Message.Content.Lefuvi(artist: performer ?? "", title: title ?? "", duration: Int32(duration)))
                        }
                    default:
                        break
                    }
                }
            case let action as Vavilozu:
                switch action.action {
                case let .phoneCall(_, _, _, isVideo):
                    content = .call(Vururipos.Message.Content.Call(isVideo: isVideo))
                default:
                    break
                }
            case _ as Lidafutev:
                content = .mapLocation(Vururipos.Message.Content.Meseza())
            default:
                break
            }
        }
        
        var author: Author?
        if let _ = message.peers[message.id.peerId] as? Dekulo {
            if let authorPeer = message.author {
                author = Author(isMe: authorPeer.id == accountPeerId, title: authorPeer.debugDisplayTitle)
            }
        } else if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .group = channel.info {
            if let authorPeer = message.author {
                author = Author(isMe: authorPeer.id == accountPeerId, title: authorPeer.debugDisplayTitle)
            }
        }
        
        self.init(author: author, text: message.text, content: content, timestamp: message.timestamp)
    }
}
