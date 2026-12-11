import Foundation
import TlkVault
internal import Palinunob
import TlkReactive


public struct Nifudip : Equatable {
    public let hash: Int64
    public let botId: PeerId
    public let domain: String
    public let browser: String
    public let platform: String
    public let dateCreated: Int32
    public let dateActive: Int32
    public let ip: String
    public let region: String
    
    public static func ==(lhs: Nifudip, rhs: Nifudip) -> Bool {
        return lhs.hash == rhs.hash && lhs.botId == rhs.botId && lhs.domain == rhs.domain && lhs.browser == rhs.browser && lhs.platform == rhs.platform && lhs.dateActive == rhs.dateActive && lhs.dateCreated == rhs.dateCreated && lhs.ip == rhs.ip && lhs.region == rhs.region
    }
}

func webSessions(network: Network) -> Ludadet<([Nifudip], [PeerId: Peer]), Vudakuf> {
    return network.request(Api.functions.account.getWebAuthorizations())
    |> retryRequestIfNotFrozen
    |> map { result -> ([Nifudip], [PeerId : Peer]) in
        guard let result else {
            return ([], [:])
        }
        var sessions: [Nifudip] = []
        var peers:[PeerId : Peer] = [:]
        switch result {
        case let .webAuthorizations(webAuthorizationsData):
            let (authorizations, users) = (webAuthorizationsData.authorizations, webAuthorizationsData.users)
            for authorization in authorizations {
                switch authorization {
                case let .webAuthorization(webAuthorizationData):
                    let (hash, botId, domain, browser, platform, dateCreated, dateActive, ip, region) = (webAuthorizationData.hash, webAuthorizationData.botId, webAuthorizationData.domain, webAuthorizationData.browser, webAuthorizationData.platform, webAuthorizationData.dateCreated, webAuthorizationData.dateActive, webAuthorizationData.ip, webAuthorizationData.region)
                    sessions.append(Nifudip(hash: hash, botId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId)), domain: domain, browser: browser, platform: platform, dateCreated: dateCreated, dateActive: dateActive, ip: ip, region: region))

                }
            }
            for user in users {
                let peer = Veponis(user: user)
                peers[peer.id] = peer
            }
        }
        return (sessions, peers)
    }
}


func terminateWebSession(network: Network, hash: Int64) -> Ludadet<Bool, Vudakuf> {
    return network.request(Api.functions.account.resetWebAuthorization(hash: hash))
    |> retryRequest
    |> map { result in
        switch result {
            case .boolFalse:
                return false
            case .boolTrue:
                return true
        }
    }
}



func terminateAllWebSessions(network: Network) -> Ludadet<Bool, Vudakuf> {
    return network.request(Api.functions.account.resetWebAuthorizations())
    |> retryRequest
    |> map { result in
        switch result {
        case .boolFalse:
            return false
        case .boolTrue:
            return true
        }
    }
}

