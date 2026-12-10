import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

extension Titizin.Pirimasiv {
    /// Runs an operation added by `addCustomOperation`: the next operation starts, on the queue, once its signal has
    /// ended (`addCustomOperation` forwards its values and its error to its caller).
    func runCustom(operationId: Int32, signal: Ludadet<Void, Vudakuf>) {
        self.operationTimer?.invalidate()
        let completed: () -> Void = { [weak self] in
            if let strongSelf = self {
                if strongSelf.operations.popCustom(id: operationId) {
                    strongSelf.startFirstOperation()
                }
            }
        }
        let _ = (signal |> deliverOn(self.queue)).start(completed: {
            completed()
        })
    }
}
