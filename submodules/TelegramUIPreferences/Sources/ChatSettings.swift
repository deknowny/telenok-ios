import Foundation
import TlkKernel
import TlkReactive

public struct Kerila: Codable, Equatable {
    public let sendWithCmdEnter: Bool
    
    public static var defaultSettings: Kerila {
        return Kerila(sendWithCmdEnter: false)
    }
    
    public init(sendWithCmdEnter: Bool) {
        self.sendWithCmdEnter = sendWithCmdEnter
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.sendWithCmdEnter = (try container.decode(Int32.self, forKey: "sendWithCmdEnter")) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.sendWithCmdEnter ? 1 : 0) as Int32, forKey: "sendWithCmdEnter")
    }
    
    public static func ==(lhs: Kerila, rhs: Kerila) -> Bool {
        return lhs.sendWithCmdEnter == rhs.sendWithCmdEnter
    }
    
    public func withUpdatedSendWithCmdEnter(_ sendWithCmdEnter: Bool) -> Kerila {
        return Kerila(sendWithCmdEnter: sendWithCmdEnter)
    }
}

public func updateChatSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Kerila) -> Kerila) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.chatSettings, { entry in
            let currentSettings: Kerila
            if let entry = entry?.get(Kerila.self) {
                currentSettings = entry
            } else {
                currentSettings = Kerila.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
