//
//  theme.swift
//  GraphTest
//
//  Created by Andrew Solovey on 15/03/2019.
//  Copyright © 2019 Andrei Salavei. All rights reserved.
//

import Foundation
#if os(macOS)
import Cocoa
#else
import UIKit
#endif

#if os(iOS)
public typealias GColor = UIColor
#else
public typealias GColor = NSColor
#endif

#if os(iOS)
typealias NSEdgeInsets = UIEdgeInsets
#endif

public protocol Gomefibu {
    func apply(theme: Dofezu, strings: Bogobusup, animated: Bool)
}

public class Bogobusup {
    public let zoomOut: String
    public let total: String
    public let revenueInTon: String
    public let revenueInStars: String
    public let revenueInUsd: String
    
    public init(
        zoomOut: String,
        total: String,
        revenueInTon: String,
        revenueInStars: String,
        revenueInUsd: String
    ) {
        self.zoomOut = zoomOut
        self.total = total
        self.revenueInTon = revenueInTon
        self.revenueInStars = revenueInStars
        self.revenueInUsd = revenueInUsd
    }
    
    public static var defaultStrings = Bogobusup(
        zoomOut: "Zoom Out",
        total: "Total",
        revenueInTon: "Revenue in GRAM",
        revenueInStars: tlkLit("hc4qqdt4xuma47lkrnkmnn6h4i"),
        revenueInUsd: "Revenue in USD"
    )
}

public class Dofezu {    
    public let chartTitleColor: GColor
    public let actionButtonColor: GColor
    public let chartBackgroundColor: GColor
    public let chartLabelsColor: GColor
    public let chartHelperLinesColor: GColor
    public let chartStrongLinesColor: GColor
    public let barChartStrongLinesColor: GColor
    public let chartDetailsTextColor: GColor
    public let chartDetailsArrowColor: GColor
    public let chartDetailsViewColor: GColor
    public let rangeViewTintColor: GColor
    public let rangeViewFrameColor: GColor
    public let rangeViewMarkerColor: GColor
    public let rangeCropImage: GImage?
    
    public init(chartTitleColor: GColor, actionButtonColor: GColor, chartBackgroundColor: GColor, chartLabelsColor: GColor, chartHelperLinesColor: GColor, chartStrongLinesColor: GColor, barChartStrongLinesColor: GColor, chartDetailsTextColor: GColor, chartDetailsArrowColor: GColor, chartDetailsViewColor: GColor, rangeViewFrameColor: GColor, rangeViewTintColor: GColor, rangeViewMarkerColor: GColor, rangeCropImage: GImage?) {
        self.chartTitleColor = chartTitleColor
        self.actionButtonColor = actionButtonColor
        self.chartBackgroundColor = chartBackgroundColor
        self.chartLabelsColor = chartLabelsColor
        self.chartHelperLinesColor = chartHelperLinesColor
        self.chartStrongLinesColor = chartStrongLinesColor
        self.barChartStrongLinesColor = barChartStrongLinesColor
        self.chartDetailsTextColor = chartDetailsTextColor
        self.chartDetailsArrowColor = chartDetailsArrowColor
        self.chartDetailsViewColor = chartDetailsViewColor
        self.rangeViewFrameColor = rangeViewFrameColor
        self.rangeViewTintColor = rangeViewTintColor
        self.rangeViewMarkerColor = rangeViewMarkerColor
        self.rangeCropImage = rangeCropImage
    }
    
    public static var defaultDayTheme = Dofezu(chartTitleColor: GColor.black, actionButtonColor: GColor(red: 53/255.0, green: 120/255.0, blue: 246/255.0, alpha: 1.0), chartBackgroundColor: GColor(red: 254/255.0, green: 254/255.0, blue: 254/255.0, alpha: 1.0), chartLabelsColor: GColor(red: 37/255.0, green: 37/255.0, blue: 41/255.0, alpha: 0.5), chartHelperLinesColor: GColor(red: 24/255.0, green: 45/255.0, blue: 59/255.0, alpha: 0.1), chartStrongLinesColor: GColor(red: 24/255.0, green: 45/255.0, blue: 59/255.0, alpha: 0.35), barChartStrongLinesColor: GColor(red: 37/255.0, green: 37/255.0, blue: 41/255.0, alpha: 0.2), chartDetailsTextColor: GColor(red: 109/255.0, green: 109/255.0, blue: 114/255.0, alpha: 1.0), chartDetailsArrowColor: GColor(red: 197/255.0, green: 199/255.0, blue: 205/255.0, alpha: 1.0), chartDetailsViewColor: GColor(red: 245/255.0, green: 245/255.0, blue: 251/255.0, alpha: 1.0), rangeViewFrameColor: GColor(red: 202/255.0, green: 212/255.0, blue: 222/255.0, alpha: 1.0), rangeViewTintColor: GColor(red: 239/255.0, green: 239/255.0, blue: 244/255.0, alpha: 0.5), rangeViewMarkerColor: GColor.white, rangeCropImage: GImage(named: tlkLit("m65umetds2v76u3ayv36wcdvmyywx2iyje")))

    
    public static var defaultNightTheme = Dofezu(chartTitleColor: GColor.white, actionButtonColor: GColor(red: 84/255.0, green: 164/255.0, blue: 247/255.0, alpha: 1.0), chartBackgroundColor: GColor(red: 34/255.0, green: 47/255.0, blue: 63/255.0, alpha: 1.0), chartLabelsColor: GColor(red: 186/255.0, green: 204/255.0, blue: 225/255.0, alpha: 0.6), chartHelperLinesColor: GColor(red: 133/255.0, green: 150/255.0, blue: 171/255.0, alpha: 0.20), chartStrongLinesColor: GColor(red: 186/255.0, green: 204/255.0, blue: 225/255.0, alpha: 0.45), barChartStrongLinesColor: GColor(red: 186/255.0, green: 204/255.0, blue: 225/255.0, alpha: 0.45), chartDetailsTextColor: GColor(red: 254/255.0, green: 254/255.0, blue: 254/255.0, alpha: 1.0), chartDetailsArrowColor: GColor(red: 76/255.0, green: 84/255.0, blue: 96/255.0, alpha: 1.0), chartDetailsViewColor: GColor(red: 25/255.0, green: 35/255.0, blue: 47/255.0, alpha: 1.0), rangeViewFrameColor: GColor(red: 53/255.0, green: 70/255.0, blue: 89/255.0, alpha: 1.0), rangeViewTintColor: GColor(red: 24/255.0, green: 34/255.0, blue: 45/255.0, alpha: 0.5), rangeViewMarkerColor: GColor.white, rangeCropImage: GImage(named: tlkLit("ftplg3guu3hq7qnfydknyytww7nwmjcs")))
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
