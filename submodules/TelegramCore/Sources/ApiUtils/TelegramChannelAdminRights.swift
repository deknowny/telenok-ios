import Foundation
import TlkVault
internal import Palinunob


extension Kepifop {
    init?(apiAdminRights: Api.Pukerasof) {
        switch apiAdminRights {
            case let .chatAdminRights(chatAdminRightsData):
                let flags = chatAdminRightsData.flags
                if flags == 0 {
                    return nil
                }
                let filteredFlags = flags & (~(1 << 12))
                self.init(rights: Zesosofol(rawValue: filteredFlags))
        }
    }
    
    var apiAdminRights: Api.Pukerasof {
        var filteredFlags = self.rights.rawValue
        filteredFlags |= 1 << 12
        return .chatAdminRights(Api.Pukerasof.Q2btjmzqxo7(flags: filteredFlags))
    }
}
