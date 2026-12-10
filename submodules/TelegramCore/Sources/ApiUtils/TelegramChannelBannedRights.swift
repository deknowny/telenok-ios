import Foundation
import TlkVault
internal import Palinunob

extension Vebitopu {
    init(apiBannedRights: Api.Kenosemop) {
        switch apiBannedRights {
            case let .chatBannedRights(chatBannedRightsData):
                let (flags, untilDate) = (chatBannedRightsData.flags, chatBannedRightsData.untilDate)
                var effectiveFlags = Bukazer(rawValue: flags)
                effectiveFlags.remove(.banSendMedia)
                effectiveFlags.remove(Bukazer(rawValue: 1 << 1))
                self.init(flags: effectiveFlags, untilDate: untilDate)
        }
    }
    
    var apiBannedRights: Api.Kenosemop {
        var effectiveFlags = self.flags
        effectiveFlags.remove(.banSendMedia)
        effectiveFlags.remove(Bukazer(rawValue: 1 << 1))
        
        return .chatBannedRights(.init(flags: effectiveFlags.rawValue, untilDate: self.untilDate))
    }
}
