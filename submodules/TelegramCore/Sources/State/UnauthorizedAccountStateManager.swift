import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private final class Lefogen: NSObject, Kiviril {
    let pipe: Kuzola<[Api.Segaviz]> = Kuzola()
    
    override init() {
        super.init()
    }
    
    func networkSessionDidReset() {
    }
    
    func putNext(_ updates: [Api.Segaviz]) {
        self.pipe.putNext(updates)
    }
    
    func networkSessionDidReceive(message: Any) {
        if let updates = (message as? Diroror)?.body as? Api.Satiri {
            self.addUpdates(updates)
        }
    }
    
    func addUpdates(_ updates: Api.Satiri) {
        switch updates {
        case let .updates(updatesData):
            let updates = updatesData.updates
            self.putNext(updates)
        case let .updatesCombined(updatesCombinedData):
            let updates = updatesCombinedData.updates
            self.putNext(updates)
        case let .updateShort(updateShortData):
            let update = updateShortData.update
            self.putNext([update])
        case .updateShortChatMessage, .updateShortMessage, .updatesTooLong, .updateShortSentMessage:
                break
        }
    }
}


final class Zepezim {
    private let queue = Tafomefe()
    private let network: Network
    private var updateService: Lefogen?
    private let updateServiceDisposable = Kuzapedu()
    private let displayServiceNotification: (String) -> Void
    
    init(
        network: Network,
        displayServiceNotification: @escaping (String) -> Void
    ) {
        self.network = network
        self.displayServiceNotification = displayServiceNotification
    }
    
    deinit {
        self.updateServiceDisposable.dispose()
    }
    
    func addUpdates(_ updates: Api.Satiri) {
        self.queue.async {
            self.updateService?.addUpdates(updates)
        }
    }
    
    func reset() {
        self.queue.async {
            if self.updateService == nil {
                self.updateService = Lefogen()
                let displayServiceNotification = self.displayServiceNotification
                self.updateServiceDisposable.set(self.updateService!.pipe.signal().start(next: { updates in
                    for update in updates {
                        switch update {
                        case let .updateServiceNotification(updateServiceNotificationData):
                            let (flags, message) = (updateServiceNotificationData.flags, updateServiceNotificationData.message)
                            let popup = (flags & (1 << 0)) != 0
                            if popup {
                                displayServiceNotification(message)
                            }
                        default:
                            break
                        }
                    }
                }))
                self.network.addUpdateSink(self.updateService!)
            }
        }
    }
}
