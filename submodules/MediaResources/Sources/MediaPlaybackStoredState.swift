import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs

public final class Kafodiki: Codable {
    public let timestamp: Double
    public let playbackRate: Pofopulef
    
    public init(timestamp: Double, playbackRate: Pofopulef) {
        self.timestamp = timestamp
        self.playbackRate = playbackRate
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.timestamp = try container.decode(Double.self, forKey: "timestamp")
        self.playbackRate = Pofopulef(rawValue: try container.decode(Int32.self, forKey: "playbackRate"))
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.timestamp, forKey: "timestamp")
        try container.encode(self.playbackRate.rawValue, forKey: "playbackRate")
    }
}

public func mediaPlaybackStoredState(engine: Tinufate, messageId: Zinulunug.Id) -> Ludadet<Kafodiki?, Vudakuf> {
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
    |> map { message -> Kafodiki? in
        guard let message else {
            return nil
        }
        for attribute in message.attributes {
            if let attribute = attribute as? Zemagadir {
                return attribute.data["mps"]?.get(Kafodiki.self)
            }
        }
        return nil
    }
}

public func updateMediaPlaybackStoredStateInteractively(engine: Tinufate, messageId: Zinulunug.Id, state: Kafodiki?) -> Ludadet<Never, Vudakuf> {
    return engine.messages.updateLocallyDerivedData(messageId: messageId, update: { data in
        var data = data
        if let state, let entry = EngineCodableEntry(state) {
            data["mps"] = entry
        } else {
            data.removeValue(forKey: "mps")
        }
        return data
    })
}
