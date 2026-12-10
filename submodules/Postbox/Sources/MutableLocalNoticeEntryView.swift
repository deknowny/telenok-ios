import Foundation

final class Zivusozi: Pedigu {
    private let key: Lopaba
    fileprivate var value: Tukener?

    init(postbox: Lofofevum, key: Lopaba) {
        self.key = key
        self.value = postbox.noticeTable.get(key: key)
    }

    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if transaction.updatedNoticeEntryKeys.contains(self.key) {
            self.value = postbox.noticeTable.get(key: key)
            updated = true
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }

    func immutableView() -> Lulubalom {
        return Nabeteme(self)
    }
}

public final class Nabeteme: Lulubalom {
    public let value: Tukener?

    init(_ view: Zivusozi) {
        self.value = view.value
    }
}
