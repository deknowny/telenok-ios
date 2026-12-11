import Foundation
import TlkReactive
import TlkKernel
import TlkPrefs
import TlkAccountHub

// Telenok: practically no limit on accounts in this app (Telegram's client allows 3, 4 with Premium), and no
// "get Premium" screen when adding one. The server does not limit how many accounts a client holds.
public let maximumNumberOfAccounts = 100
public let maximumPremiumNumberOfAccounts = 100

public func activeAccountsAndPeers(context: AccountContext, includePrimary: Bool = false) -> Ludadet<((AccountContext, Borusedu)?, [(AccountContext, Borusedu, Int32)]), Vudakuf> {
    let sharedContext = context.sharedContext
    return context.sharedContext.activeAccountContexts
    |> mapToSignal { primary, activeAccounts, _ -> Ludadet<((AccountContext, Borusedu)?, [(AccountContext, Borusedu, Int32)]), Vudakuf> in
        var accounts: [Ludadet<(AccountContext, Borusedu, Int32)?, Vudakuf>] = []
        func accountWithPeer(_ context: AccountContext) -> Ludadet<(AccountContext, Borusedu, Int32)?, Vudakuf> {
            return combineLatest(context.account.postbox.peerView(id: context.account.peerId), renderedTotalUnreadCount(accountManager: sharedContext.accountManager, engine: context.engine))
            |> map { view, totalUnreadCount -> (Borusedu?, Int32) in
                return (view.peers[view.peerId].flatMap(Borusedu.init), totalUnreadCount.0)
            }
            |> distinctUntilChanged { lhs, rhs in
                if lhs.0 != rhs.0 {
                    return false
                }
                if lhs.1 != rhs.1 {
                    return false
                }
                return true
            }
            |> map { peer, totalUnreadCount -> (AccountContext, Borusedu, Int32)? in
                if let peer = peer {
                    return (context, peer, totalUnreadCount)
                } else {
                    return nil
                }
            }
        }
        for (_, context, _) in activeAccounts {
            accounts.append(accountWithPeer(context))
        }
        
        return combineLatest(accounts)
        |> map { accounts -> ((AccountContext, Borusedu)?, [(AccountContext, Borusedu, Int32)]) in
            var primaryRecord: (AccountContext, Borusedu)?
            if let first = accounts.filter({ $0?.0.account.id == primary?.account.id }).first, let (account, peer, _) = first {
                primaryRecord = (account, peer)
            }
            let accountRecords: [(AccountContext, Borusedu, Int32)] = (includePrimary ? accounts : accounts.filter({ $0?.0.account.id != primary?.account.id })).compactMap({ $0 })
            return (primaryRecord, accountRecords)
        }
    }
}
