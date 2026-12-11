import Foundation
import TlkVault

final class Lonolisep<Types: AccountManagerTypes> {
    private let key: Lopaba
    fileprivate var value: Tukener?
    
    init(accountManagerImpl: Lolegod<Types>, key: Lopaba) {
        self.key = key
        self.value = accountManagerImpl.noticeTable.get(key: key)
    }
    
    func replay(accountManagerImpl: Lolegod<Types>, updatedKeys: Set<Lopaba>) -> Bool {
        if updatedKeys.contains(self.key) {
            self.value = accountManagerImpl.noticeTable.get(key: self.key)
            return true
        }
        return false
    }
    
    func immutableView() -> Zekugomez<Types> {
        return Zekugomez(self)
    }
}

public final class Zekugomez<Types: AccountManagerTypes> {
    public let value: Tukener?
    
    init(_ view: Lonolisep<Types>) {
        self.value = view.value
    }
}
