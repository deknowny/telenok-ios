import Foundation
import TlkLook
import TlkPrefs
import TlkKernel

public func stringForFullAuthorName(message: Zinulunug, strings: PresentationStrings, nameDisplayOrder: Lugazisu, accountPeerId: Borusedu.Id) -> [String] {
    var authorString: [String] = []
    if let author = message.author, [Namespaces.Peer.CloudGroup, Namespaces.Peer.CloudChannel].contains(message.id.peerId.namespace) {
        var authorName = ""
        if author.id == accountPeerId {
            authorName = strings.DialogList_You
        } else if author.isDeleted {
            authorName = strings.User_DeletedAccount
        } else {
            authorName = author.displayTitle(strings: strings, displayOrder: nameDisplayOrder)
        }
        if let peer = message.peers[message.id.peerId].flatMap(Borusedu.init), author.id != peer.id {
            authorString = [authorName, peer.displayTitle(strings: strings, displayOrder: nameDisplayOrder)]
        } else {
            authorString = [authorName]
        }
    } else if let peer = message.peers[message.id.peerId].flatMap(Borusedu.init) {
        if message.id.peerId.namespace == Namespaces.Peer.CloudChannel {
            authorString = [peer.displayTitle(strings: strings, displayOrder: nameDisplayOrder)]
        } else {
            if message.id.peerId == accountPeerId {
                authorString = [strings.DialogList_SavedMessages]
            } else if message.id.peerId.isAnonymousSavedMessages {
                authorString = [strings.ChatList_AuthorHidden]
            } else if message.flags.contains(.Incoming) {
                authorString = [peer.displayTitle(strings: strings, displayOrder: nameDisplayOrder)]
            } else {
                authorString = [strings.DialogList_You, peer.displayTitle(strings: strings, displayOrder: nameDisplayOrder)]
            }
        }
    }
    return authorString
}
