import Foundation
import UIKit
import XCTest
@testable import Gobigez

final class ChatMediaEditorToolbarTabTests: XCTestCase {
    func testTabIdsKeepTheirBits() {
        XCTAssertEqual(chatMediaEditorBottomControlsTabId(.cropTab), "tab.1")
        XCTAssertEqual(chatMediaEditorBottomControlsTabId(.paintTab), "tab.8")
        XCTAssertEqual(chatMediaEditorBottomControlsTabId(.toolsTab), "tab.128")
        XCTAssertEqual(chatMediaEditorBottomControlsTabId(.qualityTab), "tab.256")
        XCTAssertEqual(chatMediaEditorBottomControlsTabId(.curvesTab), "tab.8192")
    }

    func testTabIconsComeFromTheAppCatalog() {
        XCTAssertEqual(chatMediaEditorTabIconName(.rotateTab), "Chat Media Editor/hsfsmi34zq")
        XCTAssertEqual(chatMediaEditorTabIconName(.eraserTab), "Chat Media Editor/foldgmln3m")
        XCTAssertEqual(chatMediaEditorTabIconName(.aspectRatioTab), "Chat Media Editor/ixzyjb5xlcbpuodex4")
        XCTAssertEqual(chatMediaEditorTabIconName([]), "Media Editor/kmuhn6y")
    }

    func testStripThumbnailSizeFollowsScreenHeight() {
        XCTAssertEqual(chatMediaEditorStripThumbnailSize(screenSize: CGSize(width: 393.0, height: 852.0), scale: 3.0).width, 129.0 - 1.0 / 3.0, accuracy: 0.0001)
        XCTAssertEqual(chatMediaEditorStripThumbnailSize(screenSize: CGSize(width: 440.0, height: 956.0), scale: 3.0).width, 145.0 + 1.0 / 3.0, accuracy: 0.0001)
        XCTAssertEqual(chatMediaEditorStripThumbnailSize(screenSize: CGSize(width: 320.0, height: 568.0), scale: 2.0).width, 105.5, accuracy: 0.0001)
        XCTAssertEqual(chatMediaEditorStripThumbnailSize(screenSize: CGSize(width: 320.0, height: 568.0), scale: 1.0).width, 106.0, accuracy: 0.0001)
    }

    func testSpringSettlesOnTarget() {
        let steps = chatMediaEditorSpringSteps(from: [0.0, 10.0], to: [100.0, 20.0], damping: 25.0, mass: 0.8)
        XCTAssertGreaterThan(steps.count, 100)
        XCTAssertLessThan(steps.count, 5000)
        XCTAssertEqual(steps.first?[0] ?? -1.0, 0.0, accuracy: 0.0001)
        XCTAssertEqual(steps.last?[0] ?? -1.0, 100.0, accuracy: 0.02)
        XCTAssertEqual(steps.last?[1] ?? -1.0, 20.0, accuracy: 0.002)
    }

    func testSpringWithoutDistanceIsOneFrame() {
        XCTAssertEqual(chatMediaEditorSpringSteps(from: [5.0], to: [5.0], damping: 30.0, mass: 0.8), [[5.0]])
        XCTAssertEqual(chatMediaEditorSpringSteps(from: [], to: [], damping: 30.0, mass: 0.8), [])
    }

    /// ChatMediaEditorScreenTransition.swift@591d0d8f40 chatMediaEditorAddSpringAnimations: `damping = animatingIn ?
    /// 25.0 : 30.0`, `mass = 0.8`, `durationFactor = animatingIn ? 1.8 : 2.0`; JNWSpringAnimation.m@591d0d8f40:
    /// `JNWSpringAnimationDefaultStiffness = 300.f`, `JNWSpringAnimationKeyframeStep = 0.001f`,
    /// `JNWSpringAnimationMinimumThreshold = 0.0001f` (float literals in CGFloat constants).
    func testGallerySpringEqualsStock() {
        XCTAssertEqual(ChatMediaEditorGallerySpring.animatingIn, ChatMediaEditorGallerySpring(damping: 25.0, mass: 0.8, durationFactor: 1.8))
        XCTAssertEqual(ChatMediaEditorGallerySpring.animatingOut, ChatMediaEditorGallerySpring(damping: 30.0, mass: 0.8, durationFactor: 2.0))
        let stiffness: Float = 300.0
        let step: Float = 0.001
        let threshold: Float = 0.0001
        XCTAssertEqual(ChatMediaEditorGallerySpring.stiffness, CGFloat(stiffness))
        XCTAssertEqual(ChatMediaEditorGallerySpring.keyframeStep, CGFloat(step))
        XCTAssertEqual(ChatMediaEditorGallerySpring.minimumThreshold, CGFloat(threshold))
        // `copy.duration = interpolatedValues.count * JNWSpringAnimationKeyframeStep * TGAnimationSpeedFactor() * _durationFactor`.
        XCTAssertEqual(ChatMediaEditorGallerySpring.animatingIn.duration(keyframes: 400), Double(CGFloat(400) * CGFloat(step) * 1.0 * CGFloat(1.8)))
        XCTAssertEqual(ChatMediaEditorGallerySpring.animatingOut.duration(keyframes: 333), Double(CGFloat(333) * CGFloat(step) * 1.0 * CGFloat(2.0)))
    }

    /// A line-by-line copy of JNWSpringAnimation.m@591d0d8f40 valuesFromNumbers:toNumbers:map: with
    /// JNWAbsolutePosition, JNWRelativePosition, JNWAngularFrequency and JNWThresholdReached; the inputs are NSNumbers
    /// read back with `floatValue`.
    private func stockJNWValues(from fromNumbers: [CGFloat], to toNumbers: [CGFloat], damping: CGFloat, mass: CGFloat) -> [[CGFloat]] {
        let stiffness = CGFloat(Float(300.0))
        let count = fromNumbers.count
        var distances = [CGFloat](repeating: 0.0, count: count)
        var thresholds = [CGFloat](repeating: 0.0, count: count)
        for i in 0 ..< count {
            distances[i] = CGFloat(Float(toNumbers[i]) - Float(fromNumbers[i]))
            thresholds[i] = CGFloat(Float(0.0001)) * abs(distances[i])
        }
        let step: Double = Double(CGFloat(Float(0.001)))
        var elapsed: Double = 0.0
        var stepValues = [CGFloat](repeating: 0.0, count: count)
        var stepProposedValues = [CGFloat](repeating: 0.0, count: count)
        var valuesMapped: [[CGFloat]] = []
        func angularFrequency(_ k: CGFloat, _ m: CGFloat, _ b: CGFloat) -> CGFloat {
            let w0 = CGFloat(sqrt(k / m))
            var frequency = CGFloat(sqrt(pow(w0, 2) - (pow(b, 2) / (4 * pow(m, 2)))))
            if frequency.isNaN {
                frequency = 0
            }
            return frequency
        }
        func relativePosition(_ A: CGFloat, _ t: CGFloat, _ phi: CGFloat, _ b: CGFloat, _ m: CGFloat, _ k: CGFloat) -> CGFloat {
            if A == 0 {
                return A
            }
            let ex = (-b / (2 * m) * t)
            let freq = angularFrequency(k, m, b)
            return CGFloat(A * exp(ex) * cos(freq * t + phi))
        }
        while true {
            var thresholdReached = true
            for i in 0 ..< count {
                stepProposedValues[i] = CGFloat(Float(fromNumbers[i])) + distances[i] - relativePosition(distances[i], CGFloat(elapsed), 0, damping, mass, stiffness)
                if thresholdReached {
                    let previousDifference = abs(stepProposedValues[i] - stepValues[i])
                    let finalDifference = abs(stepValues[i] - CGFloat(Float(toNumbers[i])))
                    thresholdReached = previousDifference <= thresholds[i] && finalDifference <= thresholds[i]
                }
            }
            if thresholdReached {
                break
            }
            for i in 0 ..< count {
                stepValues[i] = stepProposedValues[i]
            }
            valuesMapped.append(stepValues)
            elapsed += step
        }
        return valuesMapped
    }

    func testSpringKeyframesEqualStockJNW() {
        let cases: [([CGFloat], [CGFloat])] = [
            ([0.0, 10.0], [100.0, 20.0]),
            ([196.5, 426.0], [201.25, 380.3333333]),
            ([0.37], [1.0]),
            ([1.0], [0.4512]),
            ([5.0], [5.0]),
            ([-12.5, 0.0], [300.0, 0.0])
        ]
        for (from, to) in cases {
            for spring in [ChatMediaEditorGallerySpring.animatingIn, ChatMediaEditorGallerySpring.animatingOut] {
                let ours = chatMediaEditorSpringSteps(from: from, to: to, damping: spring.damping, mass: spring.mass)
                let stock = self.stockJNWValues(from: from, to: to, damping: spring.damping, mass: spring.mass)
                XCTAssertEqual(ours, stock, "\(from) → \(to), damping \(spring.damping)")
            }
        }
    }

    func testDoneButtonMapsToRightItem() {
        XCTAssertEqual(chatMediaEditorBottomControlsRightItem(doneButton: .send), .send)
        XCTAssertEqual(chatMediaEditorBottomControlsRightItem(doneButton: .schedule), .schedule)
        XCTAssertEqual(chatMediaEditorBottomControlsRightItem(doneButton: .done), .check)
    }
}
