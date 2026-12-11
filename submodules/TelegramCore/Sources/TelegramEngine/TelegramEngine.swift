import Foundation
import TlkReactive
import TlkVault

public final class Tinufate {
    public let account: Account

    public init(account: Account) {
        self.account = account
    }

    public lazy var secureId: Bevako = {
        return Bevako(account: self.account)
    }()

    public lazy var payments: Puzebaf = {
        return Puzebaf(account: self.account)
    }()

    public lazy var wallet: Wallet = {
        return Wallet(account: self.account)
    }()

    public lazy var peers: Fofogaf = {
        return Fofogaf(account: self.account)
    }()

    public lazy var auth: Auth = {
        return Auth(account: self.account)
    }()

    public lazy var accountData: Biturotol = {
        return Biturotol(account: self.account)
    }()

    public lazy var stickers: Stickers = {
        return Stickers(account: self.account)
    }()

    public lazy var localization: Localization = {
        return Localization(account: self.account)
    }()
    
    public lazy var themes: Themes = {
        return Themes(account: self.account)
    }()

    public lazy var messages: Messages = {
        return Messages(account: self.account)
    }()

    public lazy var privacy: Dotisifum = {
        return Dotisifum(account: self.account)
    }()

    public lazy var calls: Calls = {
        return Calls(account: self.account)
    }()

    public lazy var historyImport: HistoryImport = {
        return HistoryImport(postbox: self.account.postbox, network: self.account.network)
    }()

    public lazy var contacts: Contacts = {
        return Contacts(account: self.account)
    }()

    public lazy var resources: Zosesige = {
        return Zosesige(account: self.account)
    }()

    public lazy var resolve: Mezufoli = {
        return Mezufoli(account: self.account)
    }()

    public lazy var data: Zamusezus = {
        return Zamusezus(accountPeerId: self.account.peerId, postbox: self.account.postbox)
    }()

    public lazy var orderedLists: Kusenuk = {
        return Kusenuk(account: self.account)
    }()

    public lazy var itemCollections: Businaz = {
        return Businaz(account: self.account)
    }()

    public lazy var itemCache: Bokafivo = {
        return Bokafivo(account: self.account)
    }()

    public lazy var notices: Notices = {
        return Notices(account: self.account)
    }()

    public lazy var preferences: Rupalezom = {
        return Rupalezom(account: self.account)
    }()

    public lazy var feed: Feed = {
        return Feed(account: self.account)
    }()

    public lazy var agent: Luvamozev = {
        return Luvamozev(account: self.account)
    }()
}

public final class Sosurelo {
    public let account: Nefisul

    public init(account: Nefisul) {
        self.account = account
    }

    public lazy var auth: Auth = {
        return Auth(account: self.account)
    }()

    public lazy var localization: Localization = {
        return Localization(account: self.account)
    }()

    public lazy var payments: Puzebaf = {
        return Puzebaf(account: self.account)
    }()

    public lazy var resources: Selegutil = {
        return Selegutil(account: self.account)
    }()
    
    public lazy var itemCache: Bokafivo = {
        return Bokafivo(account: self.account)
    }()
}

public extension Sosurelo {
    final class Selegutil {
        private let account: Nefisul

        init(account: Nefisul) {
            self.account = account
        }

        public func storeResourceData(id: Pibapit.Id, data: Data, synchronous: Bool = false) {
            self.account.postbox.mediaBox.storeResourceData(Balago(id.stringRepresentation), data: data, synchronous: synchronous)
        }
    }
}

public enum Nalegup {
    case unauthorized(Sosurelo)
    case authorized(Tinufate)
}
