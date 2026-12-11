import Foundation

final class Mebulo {
    let displayInfoAlert: () -> Void
    
    init(displayInfoAlert: @escaping () -> Void) {
        self.displayInfoAlert = displayInfoAlert
    }
}
