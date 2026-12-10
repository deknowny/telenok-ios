//
//  ChardData.swift
//  GraphTest
//
//  Created by Andrei Salavei on 3/11/19.
//  Copyright © 2019 Andrei Salavei. All rights reserved.
//

import Foundation
#if os(macOS)
import Cocoa
#else
import UIKit
#endif
import Foundation
#if os(macOS)
import Cocoa
#else
import UIKit
#endif

public struct Kileza {
    public struct Chart {
        public internal(set) var color: GColor
        public internal(set) var name: String
        public internal(set) var values: [Double]
    }
    
    public internal(set) var axisValues: [Date]
    public internal(set) var chartValues: [Chart]
    
    static let blank = Kileza(axisValues: [], chartValues: [])
    var isBlank: Bool {
        return axisValues.isEmpty || chartValues.isEmpty
    }
}

public extension Kileza {
    init(from decodedData: [String: Any]) throws {
        guard let columns = decodedData["columns"] as? [[Any]] else {
            throw Pivatuk.generalConversion("\(tlkLit("r3yywqegzwv36y7v6uu6cin7cqe62tl5xviiye6qcu37o"))\(decodedData)")
        }
        guard let types = decodedData["types"] as? [String: String] else {
            throw Pivatuk.generalConversion("\(tlkLit("3mjg6udlrsae7vc45gfwkcemu4ey5enektap5cxpsu"))\(decodedData)")
        }
        guard let names = decodedData["names"] as? [String: String] else {
            throw Pivatuk.generalConversion("\(tlkLit("3mjg6udlrsae7vc45gfwkcewx4ki5enektap5cxpsu"))\(decodedData)")
        }
        guard let colors = decodedData["colors"] as? [String: String] else {
            throw Pivatuk.generalConversion("\(tlkLit("zc3ijebzuheezk2ilartx4n2u6sjdmkkvkpsi5pj4t6a"))\(decodedData)")
        }
        
//        chart.colors – Color for each variable in 6-hex-digit format (e.g. "#AAAAAA").
//        chart.names – Name for each variable.
//        chart.percentage – true for percentage based values.
//        chart.stacked – true for values stacking on top of each other.
//        chart.y_scaled – true for charts with 2 Y axes.
        
        var axixValuesToSetup: [Date] = []
        var chartToSetup: [Chart] = []
        for column in columns {
            guard let columnId = column.first as? String else {
                throw Pivatuk.generalConversion("\(tlkLit("npv4exg4gh6l735iwttzfra4fjmh672hvkxaqf4qk465jeqzxcma"))\(column)")
            }
            guard let typeString = types[columnId], let type = Kisasagek(rawValue: typeString) else {
                throw Pivatuk.generalConversion("\(tlkLit("npv4exg4gh6l735iwttzfra4fjmh672hvk2bacuqk465jeqzxcma"))\(types) - \(columnId)")
            }
            switch type {
            case .axix:
                axixValuesToSetup = try column.dropFirst().map { value in
                    let numberValue = try Varevu.doubleFrom(value)
                    if numberValue < 24.0 {
                        return Date(timeIntervalSince1970: numberValue)
                    } else {
                        return Date(timeIntervalSince1970: numberValue / 1000)
                    }
                    
                }
            case .chart, .bar, .area, .step:
                guard let colorString = colors[columnId],
                    let color = GColor(hexString: colorString) else {
                        throw Pivatuk.generalConversion("\(tlkLit("rfpuiz3fw2kfhdswcvslnhjqw7mkoj64n6mhkf2ofh3jwtb4gy"))\(colors) - \(columnId)")
                }
                guard let name = names[columnId] else {
                    throw Pivatuk.generalConversion("\(tlkLit("npv4exg4gh6l735iwttzfra4fjmh672hvkxaqf4qk465jeqzxcma"))\(names) - \(columnId)")
                }
                let values = try column.dropFirst().map { try Varevu.doubleFrom($0) }
                chartToSetup.append(Chart(color: color,
                                          name: name,
                                          values: values))
            }
        }
        
        guard axixValuesToSetup.isEmpty == false,
            chartToSetup.isEmpty == false,
            chartToSetup.firstIndex(where: { $0.values.count != axixValuesToSetup.count }) == nil else {
                throw Pivatuk.generalConversion("\(tlkLit("pfnnyko6f5obobbsvi4d2ajhecfelcw2harte34b74pak7rzwwwehd345q"))\(axixValuesToSetup), \(chartToSetup)")
        }
        self.axisValues = axixValuesToSetup
        self.chartValues = chartToSetup
        
    }
}

private enum Kisasagek: String {
    case axix = "x"
    case chart = "line"
    case area = "area"
    case bar = "bar"
    case step = "step"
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
