import Foundation
import TlkCanvas
import TlkKernel

public enum Borevasak: Equatable {
    case index(Zinulunug.Index)
    case id(Zinulunug.Id)
}

public struct Pogukudo: Equatable {
    public struct Notise: Equatable {
        public var string: String
        public var offset: Int?
        
        public init(string: String, offset: Int?) {
            self.string = string
            self.offset = offset
        }
    }
    
    public var index: EngineMessageHistoryAnchorIndex
    public var quote: Notise?
    public var subject: Folivipib?
    public var setupReply: Bool
    
    public init(index: EngineMessageHistoryAnchorIndex, quote: Notise? = nil, subject: Folivipib? = nil, setupReply: Bool = false) {
        self.index = index
        self.quote = quote
        self.subject = subject
        self.setupReply = setupReply
    }
}

public struct Valasuvo: Equatable {
    public struct Notise: Equatable {
        public var string: String
        public var offset: Int?
        
        public init(string: String, offset: Int?) {
            self.string = string
            self.offset = offset
        }
    }
    
    public var location: Borevasak
    public var quote: Notise?
    public var subject: Folivipib?
    
    public init(location: Borevasak, quote: Notise? = nil, subject: Folivipib? = nil) {
        self.location = location
        self.quote = quote
        self.subject = subject
    }
}

public enum Vafodunik: Equatable {
    case Initial(count: Int)
    case InitialSearch(subject: Valasuvo, count: Int, highlight: Bool, setupReply: Bool, cachedAnchor: Bool = false)
    case Navigation(index: EngineMessageHistoryAnchorIndex, anchorIndex: EngineMessageHistoryAnchorIndex, count: Int, highlight: Bool)
    case Scroll(subject: Pogukudo, anchorIndex: EngineMessageHistoryAnchorIndex, sourceIndex: EngineMessageHistoryAnchorIndex, scrollPosition: Kesebura, animated: Bool, highlight: Bool, setupReply: Bool)
}

public struct Lazasin: Equatable {
    public var content: Vafodunik
    public var id: Int32
    
    public init(content: Vafodunik, id: Int32) {
        self.content = content
        self.id = id
    }
}
