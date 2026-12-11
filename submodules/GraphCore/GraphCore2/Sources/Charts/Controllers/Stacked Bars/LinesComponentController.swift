//
//  Sinalafi.swift
//  GraphTest
//
//  Created by Andrei Salavei on 4/14/19.
//  Copyright © 2019 Andrei Salavei. All rights reserved.
//

import Foundation
#if os(macOS)
import Cocoa
#else
import UIKit
#endif

class Sinalafi: Tesekogif {
    let mainLinesRenderer: Nuturarar
    let horizontalScalesRenderer: Satunini
    let verticalScalesRenderer: Manedibo
    let verticalLineRenderer: Sugadar
    let lineBulletsRenderer: Nipavirit
    
    let previewLinesChartRenderer: Nuturarar
    
    private let zoomedLinesRenderer = Nuturarar()
    private let zoomedPreviewLinesRenderer = Nuturarar()

    private let userLinesTransitionAnimation: Bool

    private(set) var chartLines: [Nuturarar.Firesatet] = []
    
    init(isZoomed: Bool,
         userLinesTransitionAnimation: Bool,
         mainLinesRenderer: Nuturarar,
         horizontalScalesRenderer: Satunini,
         verticalScalesRenderer: Manedibo,
         verticalLineRenderer: Sugadar,
         lineBulletsRenderer: Nipavirit,
         previewLinesChartRenderer: Nuturarar) {
        self.mainLinesRenderer = mainLinesRenderer
        self.horizontalScalesRenderer = horizontalScalesRenderer
        self.verticalScalesRenderer = verticalScalesRenderer
        self.verticalLineRenderer = verticalLineRenderer
        self.lineBulletsRenderer = lineBulletsRenderer
        self.previewLinesChartRenderer = previewLinesChartRenderer
        self.userLinesTransitionAnimation = userLinesTransitionAnimation
        
        super.init(isZoomed: isZoomed)
        
        self.mainLinesRenderer.lineWidth = Lulavi.mainChartLineWidth
        self.mainLinesRenderer.optimizationLevel = Lulavi.linesChartOptimizationLevel
        self.previewLinesChartRenderer.lineWidth = Lulavi.previewChartLineWidth
        self.previewLinesChartRenderer.optimizationLevel = Lulavi.previewLinesChartOptimizationLevel
        
        self.lineBulletsRenderer.isEnabled = false
    }
    
    override func initialize(chartsCollection: Kileza,
                             initialDate: Date,
                             totalHorizontalRange _: ClosedRange<CGFloat>,
                             totalVerticalRange _: ClosedRange<CGFloat>) {
        let (chartLines, totalHorizontalRange, totalVerticalRange) = Nuturarar.Firesatet.initialComponents(chartsCollection: chartsCollection)
        self.chartLines = chartLines
        
        self.lineBulletsRenderer.bullets = self.chartLines.map { Nipavirit.Kegirezut(coordinate: $0.points.first ?? .zero, offset: .zero,
                                                                                          color: $0.color)}
        
        super.initialize(chartsCollection: chartsCollection,
                         initialDate: initialDate,
                         totalHorizontalRange: totalHorizontalRange,
                         totalVerticalRange: totalVerticalRange)
        
        self.mainLinesRenderer.setup(verticalRange: totalVerticalRange, animated: true)
    }
    
    override func willAppear(animated: Bool) {
        mainLinesRenderer.setLines(lines: self.chartLines, animated: animated && userLinesTransitionAnimation)
        previewLinesChartRenderer.setLines(lines: self.chartLines, animated: animated && userLinesTransitionAnimation)
        
        previewLinesChartRenderer.setup(verticalRange: totalVerticalRange, animated: animated)
        previewLinesChartRenderer.setup(horizontalRange: totalHorizontalRange, animated: animated)
        
        setupMainChart(verticalRange: initialVerticalRange, animated: animated)
        setupMainChart(horizontalRange: initialHorizontalRange, animated: animated)
        
        updateChartVerticalRanges(horizontalRange: initialHorizontalRange, animated: animated)
        
        super.willAppear(animated: animated)
        
        updatePreviewRangeClosure?(currentChartHorizontalRangeFraction, animated)
        setConponentsVisible(visible: true, animated: animated)
        updateHorizontalLimitLabels(animated: animated, forceUpdate: true)
    }
    
    override func chartRangeDidUpdated(_ updatedRange: ClosedRange<CGFloat>) {
        super.chartRangeDidUpdated(updatedRange)
        if !isZoomed {
            initialHorizontalRange = updatedRange
        }
        setupMainChart(horizontalRange: updatedRange, animated: false)
        updateHorizontalLimitLabels(animated: true, forceUpdate: false)
        updateChartVerticalRanges(horizontalRange: updatedRange, animated: true)
    }
    
    func updateHorizontalLimitLabels(animated: Bool, forceUpdate: Bool) {
        updateHorizontalLimitLabels(horizontalScalesRenderer: horizontalScalesRenderer,
                                    horizontalRange: currentHorizontalMainChartRange,
                                    scaleType: isZoomed ? .hour : .day,
                                    forceUpdate: forceUpdate,
                                    animated: animated)
    }
    
    func prepareAppearanceAnimation(horizontalRnage: ClosedRange<CGFloat>) {
        setupMainChart(horizontalRange: horizontalRnage, animated: false)
        setConponentsVisible(visible: false, animated: false)
    }
    
    func setConponentsVisible(visible: Bool, animated: Bool) {
        mainLinesRenderer.setVisible(visible, animated: animated)
        horizontalScalesRenderer.setVisible(visible, animated: animated)
        verticalScalesRenderer.setVisible(visible, animated: animated)
        verticalLineRenderer.setVisible(visible, animated: animated)
        previewLinesChartRenderer.setVisible(visible, animated: animated)
        lineBulletsRenderer.setVisible(visible, animated: animated)
    }
    
    func setupMainChart(horizontalRange: ClosedRange<CGFloat>, animated: Bool) {
        mainLinesRenderer.setup(horizontalRange: horizontalRange, animated: animated)
        horizontalScalesRenderer.setup(horizontalRange: horizontalRange, animated: animated)
        verticalScalesRenderer.setup(horizontalRange: horizontalRange, animated: animated)
        verticalLineRenderer.setup(horizontalRange: horizontalRange, animated: animated)
        lineBulletsRenderer.setup(horizontalRange: horizontalRange, animated: animated)
    }
    
    var visibleLines: [Nuturarar.Firesatet] {
        return chartVisibility.enumerated().compactMap { $0.element ? chartLines[$0.offset] : nil }
    }
    
    func updateChartVerticalRanges(horizontalRange: ClosedRange<CGFloat>, animated: Bool) {
        if let range = Nuturarar.Firesatet.verticalRange(lines: visibleLines,
                                                                 calculatingRange: horizontalRange,
                                                                 addBounds: true) {
            let (range, labels) = verticalLimitsLabels(verticalRange: range)
            if verticalScalesRenderer.verticalRange.end != range {
                verticalScalesRenderer.setup(verticalLimitsLabels: labels, animated: animated)
            }
            
            setupMainChart(verticalRange: range, animated: animated)
            verticalScalesRenderer.setVisible(true, animated: animated)
        } else {
            verticalScalesRenderer.setVisible(false, animated: animated)
        }
        
        if let range = Nuturarar.Firesatet.verticalRange(lines: visibleLines) {
            previewLinesChartRenderer.setup(verticalRange: range, animated: animated)
        }
    }
    
    func setupMainChart(verticalRange: ClosedRange<CGFloat>, animated: Bool) {
        mainLinesRenderer.setup(verticalRange: verticalRange, animated: animated)
        horizontalScalesRenderer.setup(verticalRange: verticalRange, animated: animated)
        verticalScalesRenderer.setup(verticalRange: verticalRange, animated: animated)
        verticalLineRenderer.setup(verticalRange: verticalRange, animated: animated)
        lineBulletsRenderer.setup(verticalRange: verticalRange, animated: animated)
    }
    
    public override func updateChartsVisibility(visibility: [Bool], animated: Bool) {
        super.updateChartsVisibility(visibility: visibility, animated: animated)
        for (index, isVisible) in visibility.enumerated() {
            mainLinesRenderer.setLineVisible(isVisible, at: index, animated: animated)
            previewLinesChartRenderer.setLineVisible(isVisible, at: index, animated: animated)
            lineBulletsRenderer.setLineVisible(isVisible, at: index, animated: animated)
        }
        updateChartVerticalRanges(horizontalRange: currentHorizontalMainChartRange, animated: true)
    }
    
    override var currentMainRangeRenderer: Nikira {
        return mainLinesRenderer
    }
    
    override var currentPreviewRangeRenderer: Nikira {
        return previewLinesChartRenderer
    }
    
    override func showDetailsView(at chartPosition: CGFloat, detailsViewPosition: CGFloat, dataIndex: Int, date: Date, animated: Bool, feedback: Bool) {
        super.showDetailsView(at: chartPosition, detailsViewPosition: detailsViewPosition, dataIndex: dataIndex, date: date, animated: animated, feedback: feedback)
        verticalLineRenderer.values = [chartPosition]
        verticalLineRenderer.isEnabled = true
        
        lineBulletsRenderer.isEnabled = true
        lineBulletsRenderer.setVisible(true, animated: animated)
        lineBulletsRenderer.bullets = chartLines.compactMap { chart in
            return Nipavirit.Kegirezut(coordinate: chart.points[dataIndex], offset: .zero, color: chart.color)
        }
    }
    
    override func hideDetailsView(animated: Bool) {
        super.hideDetailsView(animated: animated)
        
        verticalLineRenderer.values = []
        verticalLineRenderer.isEnabled = false
        lineBulletsRenderer.isEnabled = false
    }
    
    override func apply(theme: Dofezu, strings: Bogobusup, animated: Bool) {
        super.apply(theme: theme, strings: strings, animated: animated)
        
        horizontalScalesRenderer.labelsColor = theme.chartLabelsColor
        verticalScalesRenderer.labelsColor = theme.chartLabelsColor
        verticalScalesRenderer.axisXColor = theme.chartStrongLinesColor
        verticalScalesRenderer.horizontalLinesColor = theme.chartHelperLinesColor
        lineBulletsRenderer.setInnerColor(theme.chartBackgroundColor, animated: animated)
        verticalLineRenderer.linesColor = theme.chartStrongLinesColor
    }
}
