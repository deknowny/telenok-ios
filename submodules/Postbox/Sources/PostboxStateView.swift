import Foundation

final class Kigevabo {
    var state: TlkPostboxCoding?
    
    init(state: TlkPostboxCoding?) {
        self.state = state
    }
    
    func replay(updatedState: TlkPostboxCoding) -> Bool {
        self.state = updatedState
        return true
    }
}

public final class Pusonuger {
    public let state: TlkPostboxCoding?
    
    init(_ view: Kigevabo) {
        self.state = view.state
    }
}
