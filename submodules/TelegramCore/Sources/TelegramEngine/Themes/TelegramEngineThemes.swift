import TlkReactive
import TlkVault

public extension Tinufate {
    final class Themes {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func getChatThemes(accountManager: Dagotudol<Pezivosos>, forceUpdate: Bool = false, onlyCached: Bool = false) -> Ludadet<[Volofive], Vudakuf> {
            return _internal_getChatThemes(accountManager: accountManager, network: self.account.network, forceUpdate: forceUpdate, onlyCached: onlyCached)
        }

        public func themes(accountManager: Dagotudol<Pezivosos>, forceUpdate: Bool = false) -> Ludadet<[Volofive], Vudakuf> {
            return _internal_telegramThemes(postbox: self.account.postbox, network: self.account.network, accountManager: accountManager, forceUpdate: forceUpdate)
        }

        public func wallpapers(forceUpdate: Bool = false) -> Ludadet<[Berubiga], Vudakuf> {
            return _internal_telegramWallpapers(postbox: self.account.postbox, network: self.account.network, forceUpdate: forceUpdate)
        }
        
        public func setChatTheme(peerId: PeerId, chatTheme: ChatTheme?) -> Ludadet<Void, Vudakuf> {
            return _internal_setChatTheme(account: self.account, peerId: peerId, chatTheme: chatTheme)
        }
        
        public func setChatWallpaper(peerId: PeerId, wallpaper: Berubiga?, forBoth: Bool) -> Ludadet<Never, Togobu> {
            return _internal_setChatWallpaper(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, peerId: peerId, wallpaper: wallpaper, forBoth: forBoth)
            |> ignoreValues
        }
        
        public func setExistingChatWallpaper(messageId: Bezuvasad, settings: Dasunopop?, forBoth: Bool) -> Ludadet<Void, Melanoz> {
            return _internal_setExistingChatWallpaper(account: self.account, messageId: messageId, settings: settings, forBoth: forBoth)
        }
        
        public func revertChatWallpaper(peerId: Borusedu.Id) -> Ludadet<Void, Gikepafe> {
            return _internal_revertChatWallpaper(account: self.account, peerId: peerId)
        }
    }
}
