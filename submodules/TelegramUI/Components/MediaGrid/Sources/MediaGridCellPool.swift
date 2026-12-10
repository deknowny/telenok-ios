import Foundation
import QuartzCore

final class Fusufiviv {
    private let factory: () -> Movudo
    private var cells: [Movudo] = []
    private var visibleCount = 0

    init(factory: @escaping () -> Movudo) {
        self.factory = factory
    }

    var count: Int {
        return self.cells.count
    }

    func dequeue() -> Movudo {
        if let cell = self.cells.popLast() {
            cell.isHidden = false
            return cell
        }
        return self.factory()
    }

    func enqueue(_ cell: Movudo) {
        cell.resetBinding()
        cell.prepareForReuse()
        cell.clearImage()
        if self.cells.count >= 2 * self.visibleCount {
            cell.removeFromSuperlayer()
            return
        }
        cell.isHidden = true
        self.cells.append(cell)
    }

    func setVisibleCount(_ count: Int) {
        self.visibleCount = count
        let limit = 2 * count
        while self.cells.count > limit {
            self.cells.removeLast().removeFromSuperlayer()
        }
    }
}
