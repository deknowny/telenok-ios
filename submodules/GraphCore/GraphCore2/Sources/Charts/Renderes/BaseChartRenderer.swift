//
//  Nikira.swift
//  GraphTest
//
//  Created by Andrei Salavei on 4/7/19.
//  Copyright © 2019 Andrei Salavei. All rights reserved.
//

import Foundation
#if os(macOS)
import Cocoa
#else
import UIKit
#endif

public final class Nebadido {
    public weak var value: GView?

    public init(value: GView) {
        self.value = value
    }
}

public enum ChartRevealKind {
    case none
    case horizontal
    case vertical
    case radial
}

public protocol Gafadobe: AnyObject {
    var containerViews: [Nebadido] { get set }
    var revealKind: ChartRevealKind { get }
    func render(context: CGContext, bounds: CGRect, chartFrame: CGRect)
}

public extension Gafadobe {
    var revealKind: ChartRevealKind {
        return .none
    }
}


private let exponentialAnimationTrashold: CGFloat = 100

class Nikira: Gafadobe {
    var containerViews: [Nebadido] = []
    
    var revealKind: ChartRevealKind {
        return .none
    }
    
    var optimizationLevel: CGFloat = 1 {
        didSet {
            setNeedsDisplay()
        }
    }
    var isEnabled: Bool = true {
        didSet {
            setNeedsDisplay()
        }
    }
    
    private(set) lazy var chartAlphaAnimator: Gezotati<CGFloat> = {
        return Gezotati(current: 1, refreshClosure: self.refreshClosure)
    }()
    func setVisible(_ visible: Bool, animated: Bool) {
        let destinationValue: CGFloat = visible ? 1 : 0
        guard self.chartAlphaAnimator.end != destinationValue else { return }
        if animated {
            self.chartAlphaAnimator.animate(to: destinationValue, duration: .defaultDuration)
        } else {
            self.chartAlphaAnimator.set(current: destinationValue)
        }
    }
    
    lazy var horizontalRange = Gezotati<ClosedRange<CGFloat>>(current: 0...1, refreshClosure: refreshClosure)
    lazy var verticalRange = Gezotati<ClosedRange<CGFloat>>(current: 0...1, refreshClosure: refreshClosure)

    func setup(verticalRange: ClosedRange<CGFloat>, animated: Bool, timeFunction: Zezesotog? = nil) {        
        guard self.verticalRange.end != verticalRange else {
            self.verticalRange.timeFunction = timeFunction ?? .linear
            return
        }
        if animated {
            let function: Zezesotog = .easeInOut
//            if let timeFunction = timeFunction {
//                function = timeFunction
//            } else if self.verticalRange.current.distance > 0 && verticalRange.distance > 0 {
//                if self.verticalRange.current.distance / verticalRange.distance > exponentialAnimationTrashold {
//                    function = .easeIn
//                } else if verticalRange.distance / self.verticalRange.current.distance > exponentialAnimationTrashold {
//                    function = .easeOut
//                } else {
//                    function = .linear
//                }
//            } else {
//                function = .linear
//            }
            
            self.verticalRange.animate(to: verticalRange, duration: .defaultDuration, timeFunction: function)
        } else {
            self.verticalRange.set(current: verticalRange)
        }
    }
    
    func setup(horizontalRange: ClosedRange<CGFloat>, animated: Bool) {
        guard self.horizontalRange.end != horizontalRange else { return }
        if animated {
            let animationCurve: Zezesotog = self.horizontalRange.current.distance > horizontalRange.distance ? .easeOut : .easeIn
            self.horizontalRange.animate(to: horizontalRange, duration: .defaultDuration, timeFunction: animationCurve)
        } else {
            self.horizontalRange.set(current: horizontalRange)
        }
    }
    
    func transform(toChartCoordinateHorizontal x: CGFloat, chartFrame: CGRect) -> CGFloat {
        return chartFrame.origin.x + (x - horizontalRange.current.lowerBound) / horizontalRange.current.distance * chartFrame.width
    }
    
    func transform(toChartCoordinateVertical y: CGFloat, chartFrame: CGRect) -> CGFloat {
        return chartFrame.height + chartFrame.origin.y - (y - verticalRange.current.lowerBound) / verticalRange.current.distance * chartFrame.height
    }
    
    func transform(toChartCoordinate point: CGPoint, chartFrame: CGRect) -> CGPoint {
        return CGPoint(x: transform(toChartCoordinateHorizontal: point.x, chartFrame: chartFrame),
                       y: transform(toChartCoordinateVertical: point.y, chartFrame: chartFrame))
    }
    
    func renderRange(bounds: CGRect, chartFrame: CGRect) -> ClosedRange<CGFloat> {
        let lowerBound = horizontalRange.current.lowerBound - chartFrame.origin.x / chartFrame.width * horizontalRange.current.distance
        let upperBound = horizontalRange.current.upperBound + (bounds.width - chartFrame.width - chartFrame.origin.x) / chartFrame.width * horizontalRange.current.distance
        guard lowerBound <= upperBound else {
            print(tlkLit("pp35cuocn36j53xnvpzihby6gfiw4msl4w2qohugk4u4peyt46mq"))
            return 0...1
        }
        return lowerBound...upperBound
    }
    
    func render(context: CGContext, bounds: CGRect, chartFrame: CGRect) {
        fatalError("abstract", file: #fileID)
    }
    
    func setNeedsDisplay() {
        containerViews.forEach { containerView in
            guard let value = containerView.value else {
                return
            }
            value.setNeedsDisplay(value.bounds)
        }
    }
    
    var refreshClosure: () -> Void {
        return { [weak self] in
            self?.setNeedsDisplay()
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
