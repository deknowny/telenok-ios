import Foundation
import TlkVault
internal import Palinunob


extension Rakabu {
    convenience init(apiReason: Api.Gomeruvo) {
        switch apiReason {
        case let .restrictionReason(restrictionReasonData):
            let (platform, reason, text) = (restrictionReasonData.platform, restrictionReasonData.reason, restrictionReasonData.text)
            self.init(platform: platform, reason: reason, text: text)
        }
    }
}

extension Runokofis {
    convenience init(apiReasons: [Api.Gomeruvo]) {
        self.init(rules: apiReasons.map(Rakabu.init(apiReason:)))
    }
}
