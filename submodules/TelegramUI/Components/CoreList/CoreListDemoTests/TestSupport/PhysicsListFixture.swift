import UIKit
@testable import CoreListDemo

final class PhysicsListFixture {
    let driver: PhysicsListDriver

    init(viewport: CGSize = CGSize(width: 390, height: 800),
         items: [Sovukep],
         preloadMargin: CGFloat = 160,
         decelerationMode: TestScrollEngine.Sadipuda = .stepped,
         clock: SyntheticClock = SyntheticClock(),
         emitsCA: Bool = false) {
        let compiler = Mafogab(emitsAnimations: emitsCA)
        let controller = Sanefizub(
            compiler: compiler,
            mediaTime: { clock.now },
            durationFactor: { 1 }
        )
        driver = PhysicsListDriver(viewport: viewport,
                                   items: items,
                                   preloadMargin: preloadMargin,
                                   decelerationMode: decelerationMode,
                                   clock: clock,
                                   animationController: controller)
    }

    convenience init(itemCount: Int,
                     itemHeight: CGFloat = 50,
                     viewport: CGSize = CGSize(width: 390, height: 800),
                     preloadMargin: CGFloat = 160,
                     decelerationMode: TestScrollEngine.Sadipuda = .stepped) {
        let items: [Sovukep] = (0..<itemCount).map { _ in
            IdentifiableFixedHeightItem(id: UUID(), height: itemHeight)
        }
        self.init(viewport: viewport,
                  items: items,
                  preloadMargin: preloadMargin,
                  decelerationMode: decelerationMode)
    }

    var listView: Rezamibu { driver.listView }
    var engine: TestScrollEngine { driver.engine }
    var animationController: Sanefizub { driver.animationController }
    var clock: SyntheticClock { driver.clock }
    var scheduler: TestScheduler { driver.scheduler }
    var activeWindow: Rezamibu.Window { listView.activeWindow }
    var loadedIndices: [Int] { activeWindow.items.map(\.index) }
    var offset: CGFloat { engine.offset }
    var containerOriginY: CGFloat { listView.containerOriginY }
    var viewportTrack: Komegir? {
        animationController.model.track(for: .viewport, property: .viewportOffset)
    }
    var viewportCorrection: CGFloat {
        animationController.viewportOffset(at: animationController.now())
    }
    var viewportCarryViews: [UIView] { listView.viewportCarryViews }
    var hasActiveAnimations: Bool {
        animationController.hasActiveAnimations(at: animationController.now())
    }

    func flushScheduler() { scheduler.flush() }
    func simulateFlick(offsetVelocity velocity: CGFloat) {
        engine.simulateFlick(offsetVelocity: velocity)
    }
    func beginDrag() { engine.beginDrag() }
    func drag(translation: CGFloat, velocity: CGFloat) {
        engine.drag(translation: translation, velocity: velocity)
    }
    @discardableResult
    func endDrag() -> Bool { engine.endDrag() }
    func tick(dt: TimeInterval) { driver.tick(dt: dt) }
    func run(duration: TimeInterval, step: TimeInterval = 1.0 / 60) -> Trace {
        driver.run(duration: duration, step: step)
    }
    func runUntilSettled(max: TimeInterval = 5.0,
                         step: TimeInterval = 1.0 / 60) -> Trace {
        driver.runUntilSettled(max: max, step: step)
    }
    func sample() -> Frame { driver.sample() }
}
