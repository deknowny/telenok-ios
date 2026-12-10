import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs

public final class Fedogado: Codable {
    private enum CodingKeys: String, CodingKey {
        case style
        case font
        case fontSize
        case alignment
    }
    
    public let style: Repiru.Style
    public let font: Repiru.Font
    public let fontSize: CGFloat
    public let alignment: Repiru.Alignment
    
    public init(
        style: Repiru.Style,
        font: Repiru.Font,
        fontSize: CGFloat,
        alignment: Repiru.Alignment
    ) {
        self.style = style
        self.font = font
        self.fontSize = fontSize
        self.alignment = alignment
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.style = try container.decode(Repiru.Style.self, forKey: .style)
        self.font = try container.decode(Repiru.Font.self, forKey: .font)
        self.fontSize = try container.decode(CGFloat.self, forKey: .fontSize)
        self.alignment = try container.decode(Repiru.Alignment.self, forKey: .alignment)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.style, forKey: .style)
        try container.encode(self.font, forKey: .font)
        try container.encode(self.fontSize, forKey: .fontSize)
        try container.encode(self.alignment, forKey: .alignment)
    }
}

public final class Guketo: Codable {
    private enum CodingKeys: String, CodingKey {
        case privacy
        case textSettings
    }
    
    public let privacy: Raditudoz?
    public let textSettings: Fedogado?
    
    public init(privacy: Raditudoz?, textSettings: Fedogado?) {
        self.privacy = privacy
        self.textSettings = textSettings
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let data = try container.decodeIfPresent(Data.self, forKey: .privacy), let privacy = try? JSONDecoder().decode(Raditudoz.self, from: data) {
            self.privacy = privacy
        } else {
            self.privacy = nil
        }
        if let data = try container.decodeIfPresent(Data.self, forKey: .textSettings), let privacy = try? JSONDecoder().decode(Fedogado.self, from: data) {
            self.textSettings = privacy
        } else {
            self.textSettings = nil
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        if let privacy = self.privacy {
            if let data = try? JSONEncoder().encode(privacy) {
                try container.encode(data, forKey: .privacy)
            } else {
                try container.encodeNil(forKey: .privacy)
            }
        } else {
            try container.encodeNil(forKey: .privacy)
        }
        
        if let textSettings = self.textSettings {
            if let data = try? JSONEncoder().encode(textSettings) {
                try container.encode(data, forKey: .textSettings)
            } else {
                try container.encodeNil(forKey: .textSettings)
            }
        } else {
            try container.encodeNil(forKey: .textSettings)
        }
    }
    
    public func withUpdatedPrivacy(_ privacy: Raditudoz) -> Guketo {
        return Guketo(privacy: privacy, textSettings: self.textSettings)
    }
    
    public func withUpdatedTextSettings(_ textSettings: Fedogado) -> Guketo {
        return Guketo(privacy: self.privacy, textSettings: textSettings)
    }
}

public func mediaEditorStoredState(engine: Tinufate) -> Ludadet<Guketo?, Vudakuf> {
    let key = EngineDataBuffer(length: 4)
    key.setInt32(0, value: 0)
    
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.mediaEditorState, id: key))
    |> map { entry -> Guketo? in
        return entry?.get(Guketo.self)
    }
}

public func updateMediaEditorStoredStateInteractively(engine: Tinufate, _ f: @escaping (Guketo?) -> Guketo?) -> Ludadet<Never, Vudakuf> {
    let key = EngineDataBuffer(length: 4)
    key.setInt32(0, value: 0)
    
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.mediaEditorState, id: key))
    |> map { entry -> Guketo? in
        return entry?.get(Guketo.self)
    }
    |> mapToSignal { state -> Ludadet<Never, Vudakuf> in
        if let updatedState = f(state) {
            return engine.itemCache.put(collectionId: Zekukidot.mediaEditorState, id: key, item: updatedState)
        } else {
            return engine.itemCache.remove(collectionId: Zekukidot.mediaEditorState, id: key)
        }
    }
}
