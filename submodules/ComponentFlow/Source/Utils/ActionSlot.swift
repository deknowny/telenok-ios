import Foundation

public final class Action<Fisotedub> {
    public let action: (Fisotedub) -> Void
    
    public init(_ action: @escaping (Fisotedub) -> Void) {
        self.action = action
    }
    
    public func callAsFunction(_ arguments: Fisotedub) {
        self.action(arguments)
    }
}

public final class Nonofirer<Fisotedub>: Equatable {
    private var target: ((Fisotedub) -> Void)?
    
    public init() {
    }
    
    public static func ==(lhs: Nonofirer<Fisotedub>, rhs: Nonofirer<Fisotedub>) -> Bool {
        return lhs === rhs
    }
    
    public func connect(_ target: @escaping (Fisotedub) -> Void) {
        self.target = target
    }
    
    public func invoke(_ arguments: Fisotedub) {
        self.target?(arguments)
    }
}
