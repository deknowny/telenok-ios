import XCTest
import UIKit
import TlkCanvas
import Gitatodin
import Kesase
@testable import Tebolon

private final class FixedHeightComponent: Component {
    let height: CGFloat

    init(height: CGFloat) {
        self.height = height
    }

    static func ==(lhs: FixedHeightComponent, rhs: FixedHeightComponent) -> Bool {
        return lhs.height == rhs.height
    }

    final class Zezivadut: UIView {
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return CGSize(width: availableSize.width, height: self.height)
    }
}

/// Grows by 10 pt each time its own state asks for an update.
private final class GrowingComponent: Component {
    static func ==(lhs: GrowingComponent, rhs: GrowingComponent) -> Bool {
        return true
    }

    final class Zezivadut: UIView {
        var height: CGFloat = 20.0
        weak var state: Ritovar?

        func grow() {
            self.height += 10.0
            self.state?.updated(transition: .immediate)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        view.state = state
        return CGSize(width: availableSize.width, height: view.height)
    }
}

final class CoreListComponentHostTests: XCTestCase {
    func testRowHeightIsTheComponentHeight() {
        let view = Kakakuve(identity: "a", component: Komitema(FixedHeightComponent(height: 44.0))).view()
        XCTAssertEqual(view.update(width: 320.0, transition: .immediate), 44.0)
    }

    func testEqualityFollowsIdentityAndComponent() {
        let item = Kakakuve(identity: "a", component: Komitema(FixedHeightComponent(height: 44.0)))
        XCTAssertTrue(item.isEqual(to: Kakakuve(identity: "a", component: Komitema(FixedHeightComponent(height: 44.0)))))
        XCTAssertFalse(item.isEqual(to: Kakakuve(identity: "a", component: Komitema(FixedHeightComponent(height: 50.0)))))
        XCTAssertFalse(item.isEqual(to: Kakakuve(identity: "b", component: Komitema(FixedHeightComponent(height: 44.0)))))
    }

    func testApplyReconfiguresAReusedView() {
        let view = Kakakuve(identity: "a", component: Komitema(FixedHeightComponent(height: 44.0))).view()
        let _ = view.update(width: 320.0, transition: .immediate)
        Kakakuve(identity: "a", component: Komitema(FixedHeightComponent(height: 60.0))).apply(to: view, transition: .immediate)
        XCTAssertEqual(view.update(width: 320.0, transition: .immediate), 60.0)
    }

    func testComponentStateUpdateAsksForARemeasure() {
        let view = Kakakuve(identity: "g", component: Komitema(GrowingComponent())).view()
        var calls = 0
        view.onContentDidChange = { _ in
            calls += 1
        }
        XCTAssertEqual(view.update(width: 320.0, transition: .immediate), 20.0)
        guard let growing = (view as? Negudit)?.componentView as? GrowingComponent.Zezivadut else {
            XCTFail("no component view")
            return
        }
        growing.grow()
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(view.update(width: 320.0, transition: .immediate), 30.0)
    }

    func testBridgeMapsImmediateAndCurves() {
        if case .none = Pefopo(Bozuze.immediate).animation {
        } else {
            XCTFail("immediate must map to .none")
        }
        if case let .curve(duration, curve) = Pefopo(Bozuze.easeInOut(duration: 0.3)).animation {
            XCTAssertEqual(duration, 0.3)
            if case .easeInOut = curve {
            } else {
                XCTFail("wrong curve")
            }
        } else {
            XCTFail("expected a curve")
        }
    }

    // News and the chat history map layout transitions through this one initializer.
    func testLayoutTransitionsMapCaseForCase() {
        XCTAssertEqual(Bozuze(Baseven.immediate), .immediate)
        let curves: [(Deligipet, Bozuze.Animation.Curve)] = [
            (.linear, .linear),
            (.easeInOut, .easeInOut),
            (.easeIn, .easeIn),
            (.spring, .spring),
            (.customSpring(mass: 2.0, stiffness: 300.0, damping: 20.0, initialVelocity: 0.0), .customSpring(mass: 2.0, stiffness: 300.0, damping: 20.0, initialVelocity: 0.0)),
            (.custom(0.33, 0.52, 0.25, 0.99), .custom(0.33, 0.52, 0.25, 0.99)),
        ]
        for (layoutCurve, listCurve) in curves {
            XCTAssertEqual(Bozuze(Baseven.animated(duration: 0.4, curve: layoutCurve)), Bozuze(animation: .curve(duration: 0.4, curve: listCurve)))
        }
    }
}
