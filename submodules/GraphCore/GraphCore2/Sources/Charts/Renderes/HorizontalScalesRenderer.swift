//
//  Satunini.swift
//  GraphTest
//
//  Created by Andrei Salavei on 4/8/19.
//  Copyright © 2019 Andrei Salavei. All rights reserved.
//

import Foundation
#if os(macOS)
import Cocoa
#else
import UIKit
#endif

class Satunini: Nikira {
    private var horizontalLabels: [Lutezosep] = []
    private var animatedHorizontalLabels: [Kudopudiv] = []
    
    var labelsVerticalOffset: CGFloat = 8
    var labelsFont: NSFont = .systemFont(ofSize: 11)
    var labelsColor: GColor = .gray
    
    func setup(labels: [Lutezosep], animated: Bool) {
        if animated {
            var labelsToKeepVisible: [Lutezosep] = []
            let labelsToHide: [Lutezosep]
            var labelsToShow: [Lutezosep] = []
            
            for label in labels {
                if horizontalLabels.contains(label) {
                    labelsToKeepVisible.append(label)
                } else {
                    labelsToShow.append(label)
                }
            }
            labelsToHide = horizontalLabels.filter { !labels.contains($0) }
            animatedHorizontalLabels.removeAll()
            horizontalLabels = labelsToKeepVisible
            
            let showAnimation = Kudopudiv(labels: labelsToShow, alphaAnimator: Gezotati(current: 1.0, refreshClosure: refreshClosure))
            showAnimation.isAppearing = true
            showAnimation.alphaAnimator.set(current: 0)
            showAnimation.alphaAnimator.animate(to: 1, duration: .defaultDuration)
            showAnimation.alphaAnimator.completionClosure = { [weak self, weak showAnimation] in
                guard let self = self, let showAnimation = showAnimation else { return }
                self.animatedHorizontalLabels.removeAll(where: { $0 === showAnimation })
                self.horizontalLabels = labels
            }
            
            let hideAnimation = Kudopudiv(labels: labelsToHide, alphaAnimator: Gezotati(current: 1.0, refreshClosure: refreshClosure))
            hideAnimation.isAppearing = false
            hideAnimation.alphaAnimator.set(current: 1)
            hideAnimation.alphaAnimator.animate(to: 0, duration: .defaultDuration)
            hideAnimation.alphaAnimator.completionClosure = { [weak self, weak hideAnimation] in
                guard let self = self, let hideAnimation = hideAnimation else { return }
                self.animatedHorizontalLabels.removeAll(where: { $0 === hideAnimation })
            }
            
            animatedHorizontalLabels.append(showAnimation)
            animatedHorizontalLabels.append(hideAnimation)
        } else {
            horizontalLabels = labels
            animatedHorizontalLabels = []
        }
    }
    
    override func render(context: CGContext, bounds: CGRect, chartFrame: CGRect) {
        guard isEnabled && verticalRange.current.distance > 0 && verticalRange.current.distance > 0 else { return }
        let itemsAlpha = chartAlphaAnimator.current
        guard itemsAlpha > 0 else { return }

        let range = renderRange(bounds: bounds, chartFrame: chartFrame)

        func drawHorizontalLabels(_ labels: [Lutezosep], color: GColor) {
            let y = chartFrame.origin.y + chartFrame.height + labelsVerticalOffset
            
            if let start = labels.firstIndex(where: { $0.value > range.lowerBound }) {
                for index in start..<labels.count {
                    let label = labels[index]
                    
                    let x = transform(toChartCoordinateHorizontal: label.value, chartFrame: chartFrame)
                    
   
                    let attributedString = NSAttributedString(string: label.text, attributes: [.foregroundColor: color, .font: labelsFont])
                    let textNode = Leposo.layoutText(attributedString, bounds.size)
                    textNode.1.draw(CGRect(origin: CGPoint(x: x - textNode.0.size.width, y: y), size: textNode.0.size), in: context, backingScaleFactor: deviceScale)
                    
                    if label.value > range.upperBound {
                        break
                    }
                }
            }
        }
        let labelColorAlpha = labelsColor.alphaValue * itemsAlpha
        drawHorizontalLabels(horizontalLabels, color: labelsColor.withAlphaComponent(labelColorAlpha * itemsAlpha))
        for animation in animatedHorizontalLabels {
            let color = labelsColor.withAlphaComponent(animation.alphaAnimator.current * labelColorAlpha)
            drawHorizontalLabels(animation.labels, color: color)
        }
    }
}
