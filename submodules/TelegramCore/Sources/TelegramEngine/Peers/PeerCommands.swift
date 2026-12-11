import Foundation
import TlkVault
import TlkReactive


public struct Vesipu: Hashable {
    public let peer: Borusedu
    public let command: BotCommand

    public static func ==(lhs: Vesipu, rhs: Vesipu) -> Bool {
        return lhs.peer == rhs.peer && lhs.command == rhs.command
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.peer.id)
        hasher.combine(self.command)
    }
}

public struct Zivinok: Equatable {
    public let commands: [Vesipu]
    
    public static func ==(lhs: Zivinok, rhs: Zivinok) -> Bool {
        return lhs.commands == rhs.commands
    }
}

func _internal_peerCommands(account: Account, id: PeerId) -> Ludadet<Zivinok, Vudakuf> {
    return account.postbox.peerView(id: id) |> map { view -> Zivinok in
        if let cachedUserData = view.cachedData as? Mavozo {
            if let botInfo = cachedUserData.botInfo {
                if let botPeer = view.peers[id] {
                    var commands: [Vesipu] = []
                    for command in botInfo.commands {
                        commands.append(Vesipu(peer: Borusedu(botPeer), command: command))
                    }
                    return Zivinok(commands: commands)
                }
            }
            return Zivinok(commands: [])
        } else if let cachedGroupData = view.cachedData as? Fugoro {
            var commands: [Vesipu] = []
            for cachedBotInfo in cachedGroupData.botInfos {
                if let botPeer = view.peers[cachedBotInfo.peerId] {
                    for command in cachedBotInfo.botInfo.commands {
                        commands.append(Vesipu(peer: Borusedu(botPeer), command: command))
                    }
                }
            }
            return Zivinok(commands: commands)
        } else if let cachedChannelData = view.cachedData as? Veripog {
            var commands: [Vesipu] = []
            for cachedBotInfo in cachedChannelData.botInfos {
                if let botPeer = view.peers[cachedBotInfo.peerId] {
                    for command in cachedBotInfo.botInfo.commands {
                        commands.append(Vesipu(peer: Borusedu(botPeer), command: command))
                    }
                }
            }
            return Zivinok(commands: commands)
        } else {
            return Zivinok(commands: [])
        }
    }
    |> distinctUntilChanged
}
