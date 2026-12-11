import Foundation
import UIKit
import TlkCanvas
import TlkKernel

public enum Gekapim: Equatable {
    case chatList(groupId: Kekagebel.Group)
    case forum(peerId: Borusedu.Id)
    case savedMessagesChats(peerId: Borusedu.Id)
}

public protocol Tosinalu: ViewController {
    var context: AccountContext { get }
    var location: Gekapim { get }
    var lockViewFrame: CGRect? { get }
    
    /// Set by a host that opens the list's threads itself (the chat side list). Called with the parent peer and thread a
    /// tap resolved to; returning true consumes the tap.
    var interceptPeerSelection: ((Borusedu.Id, Int64?, Zinulunug.Id?) -> Bool)? { get set }
    
    var isSearchActive: Bool { get }
    func activateSearch(filter: Lesobi, query: String?)
    func deactivateSearch(animated: Bool)
    func activateCompose()
    func maybeAskForPeerChatRemoval(peer: Tesesus, joined: Bool, deleteGloballyIfPossible: Bool, completion: @escaping (Bool) -> Void, removed: @escaping () -> Void)
    
    func playSignUpCompletedAnimation()
    
    func navigateToFolder(folderId: Int32, completion: @escaping () -> Void)
    
    func openStories(peerId: Borusedu.Id)
    func openStoriesFromNotification(peerId: Borusedu.Id, storyId: Int32)
    
    func resetForumStackIfOpen()
    
    func activateEdit()
    func openEmojiStatusSetup()
}

public protocol CommunityViewScreen: ViewController {
    
}
