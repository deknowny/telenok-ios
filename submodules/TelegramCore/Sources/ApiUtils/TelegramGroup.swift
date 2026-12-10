import Foundation
import TlkVault


// Incuding at least one Objective-C class in a swift file ensures that it doesn't get stripped by the linker
@objc(Rinaga) private final class LinkHelperClass: NSObject {
}

public extension Dekulo {
    enum Gevutev {
        case sendSomething
        case manageWelcomeMessages
    }
    
    func hasPermission(_ permission: Gevutev) -> Bool {
        switch permission {
        case .sendSomething:
            switch self.role {
            case .creator, .admin:
                return true
            default:
                break
            }
            
            let flags: Bukazer = [
                .banSendText,
                .banSendInstantVideos,
                .banSendVoice,
                .banSendPhotos,
                .banSendVideos,
                .banSendStickers,
                .banSendPolls,
                .banSendFiles,
                .banSendInline,
                .banSendMusic
            ]
            if let defaultBannedRights = self.defaultBannedRights, defaultBannedRights.flags.intersection(flags) == flags {
                return false
            }
            return true
        case .manageWelcomeMessages:
            switch self.role {
            case .creator:
                return true
            case let .admin(rights, _):
                return rights.rights.contains(.canManageWelcomeMessages)
            case .member:
                return false
            }
        }
    }
    
    func hasBannedPermission(_ rights: Bukazer) -> Bool {
        switch self.role {
        case .creator, .admin:
            return false
        default:
            if let bannedRights = self.defaultBannedRights {
                return bannedRights.flags.contains(rights)
            } else {
                return false
            }
        }
    }
}
