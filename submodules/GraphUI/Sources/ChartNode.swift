import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TKRender
import AppBundle
import Deramoraz
import TlkLook

public enum Kukanode {
    case lines
    case twoAxis
    case pie
    case area
    case bars
    case step
    case twoAxisStep
    case hourlyStep
    case twoAxisHourlyStep
    case twoAxis5MinStep
    case currency
    case stars
    case lines5Min
}

public extension Dofezu {    
    convenience init(presentationTheme: Totetudes) {
        let rangeViewFrameColor = presentationTheme.chart.rangeViewFrameColor
        let rangeViewMarkerColor = presentationTheme.chart.rangeViewMarkerColor
        
        let rangeImage = generateImage(CGSize(width: 114.0, height: 42.0), rotatedContext: { size, context in
            let bounds = CGRect(origin: CGPoint(), size: size)
            context.clear(bounds)
            
            context.setFillColor(rangeViewFrameColor.cgColor)
            var path = UIBezierPath.init(roundedRect: CGRect(x: 0.0, y: 0.0, width: 11.0, height: 42.0), byRoundingCorners: [.topLeft, .bottomLeft], cornerRadii: CGSize(width: 6.0, height: 6.0))
            context.addPath(path.cgPath)
            context.fillPath()
            
            path = UIBezierPath.init(roundedRect: CGRect(x: 103.0, y: 0.0, width: 11.0, height: 42.0), byRoundingCorners: [.topRight, .bottomRight], cornerRadii: CGSize(width: 6.0, height: 6.0))
            context.addPath(path.cgPath)
            context.fillPath()
            
            context.setFillColor(rangeViewFrameColor.cgColor)
            context.fill(CGRect(x: 7.0, y: 0.0, width: 4.0, height: 1.0))
            context.fill(CGRect(x: 7.0, y: 41.0, width: 4.0, height: 1.0))
            
            context.fill(CGRect(x: 100.0, y: 0.0, width: 4.0, height: 1.0))
            context.fill(CGRect(x: 100.0, y: 41.0, width: 4.0, height: 1.0))
            
            context.fill(CGRect(x: 11.0, y: 0.0, width: 92.0, height: 1.0))
            context.fill(CGRect(x: 11.0, y: 41.0, width: 92.0, height: 1.0))
            
            context.setLineCap(.round)
            context.setLineWidth(1.5)
            context.setStrokeColor(rangeViewMarkerColor.cgColor)
            context.move(to: CGPoint(x: 7.0, y: 17.0))
            context.addLine(to: CGPoint(x: 4.0, y: 21.0))
            context.addLine(to: CGPoint(x: 7.0, y: 25.0))
            context.strokePath()
            
            context.move(to: CGPoint(x: 107.0, y: 17.0))
            context.addLine(to: CGPoint(x: 110.0, y: 21.0))
            context.addLine(to: CGPoint(x: 107.0, y: 25.0))
            context.strokePath()
        })?.resizableImage(withCapInsets: UIEdgeInsets(top: 15.0, left: 11.0, bottom: 15.0, right: 11.0), resizingMode: .stretch)
        
        self.init(chartTitleColor: presentationTheme.list.itemPrimaryTextColor, actionButtonColor: presentationTheme.list.itemAccentColor, chartBackgroundColor: presentationTheme.list.itemBlocksBackgroundColor, chartLabelsColor: presentationTheme.chart.labelsColor, chartHelperLinesColor: presentationTheme.chart.helperLinesColor, chartStrongLinesColor: presentationTheme.chart.strongLinesColor, barChartStrongLinesColor: presentationTheme.chart.barStrongLinesColor, chartDetailsTextColor: presentationTheme.chart.detailsTextColor, chartDetailsArrowColor: presentationTheme.chart.detailsArrowColor, chartDetailsViewColor: presentationTheme.chart.detailsViewColor, rangeViewFrameColor: rangeViewFrameColor, rangeViewTintColor: presentationTheme.list.blocksBackgroundColor.withAlphaComponent(0.5), rangeViewMarkerColor: rangeViewMarkerColor, rangeCropImage: rangeImage)
    }
}

public func createChartController(_ data: String, type: Kukanode, rate: Double = 1.0, getDetailsData: @escaping (Date, @escaping (String?) -> Void) -> Void) -> Subanet? {
    var resultController: Subanet?
    if let data = data.data(using: .utf8) {
        Dagisisaz.readChart(data: data, extraCopiesCount: 0, sync: true, success: { collection in
            let controller: Subanet
            switch type {
                case .lines:
                    controller = Lametile(chartsCollection: collection)
                    controller.isZoomable = false
                case .twoAxis:
                    controller = Nobitit(chartsCollection: collection)
                    controller.isZoomable = false
                case .pie:
                    controller = Rifonifus(chartsCollection: collection, initiallyZoomed: true)
                case .area:
                    controller = Rifonifus(chartsCollection: collection, initiallyZoomed: false)
                case .bars:
                    controller = Vetogoned(chartsCollection: collection)
                    controller.isZoomable = false
                case .currency:
                    var iconCache: [UInt32: UIImage] = [:]
                    controller = Vetogoned(chartsCollection: collection, currency: .ton, drawCurrency: { context, color, point in
                        let icon: UIImage?
                        if let current = iconCache[color.rgb] {
                            icon = current
                        } else if let image = generateTintedImage(image: UIImage(bundleImageName: "Ads/mdnkw"), color: color) {
                            icon = generateImage(image.size, rotatedContext: { size, context in
                                context.clear(CGRect(origin: .zero, size: size))
                                if let cgImage = image.cgImage {
                                    context.draw(cgImage, in: CGRect(origin: .zero, size: size), byTiling: false)
                                }
                            })
                            iconCache[color.rgb] = icon
                        } else {
                            icon = nil
                        }
                        if let icon, let cgImage = icon.cgImage {
                            context.draw(cgImage, in: CGRect(origin: point.offsetBy(dx: 0.0, dy: -2.0), size: icon.size), byTiling: false)
                        }
                    }, rate: rate)
                    controller.isZoomable = false
                case .stars:
                    var icon: UIImage?
                    if let image = UIImage(bundleImageName: "Premium/Stars/t4ka2fl6zjuvqzy") {
                        icon = generateImage(CGSize(width: floor(image.size.width * 0.82), height: floor(image.size.width * 0.82)), rotatedContext: { size, context in
                            context.clear(CGRect(origin: .zero, size: size))
                            if let cgImage = image.cgImage {
                                context.draw(cgImage, in: CGRect(origin: .zero, size: size), byTiling: false)
                            }
                        })
                    }
                    controller = Vetogoned(chartsCollection: collection, currency: .xtr, drawCurrency: { context, color, point in
                        if let icon, let cgImage = icon.cgImage {
                            context.draw(cgImage, in: CGRect(origin: point.offsetBy(dx: -3.0, dy: -4.0), size: icon.size), byTiling: false)
                        }
                    }, rate: rate)
                    controller.isZoomable = false
                case .step:
                    controller = Vopafed(chartsCollection: collection)
                case .twoAxisStep:
                    controller = Sizire(chartsCollection: collection)
                case .hourlyStep:
                    controller = Vopafed(chartsCollection: collection, hourly: true)
                    controller.isZoomable = false
                case .twoAxisHourlyStep:
                    let stepController = Sizire(chartsCollection: collection)
                    stepController.hourly = true
                    controller = stepController
                    controller.isZoomable = false
                case .twoAxis5MinStep:
                    let stepController = Sizire(chartsCollection: collection)
                    stepController.min5 = true
                    controller = stepController
                    controller.isZoomable = false
                case .lines5Min:
                    let linesController = Lametile(chartsCollection: collection)
                    linesController.min5 = true
                    controller = linesController
                    controller.isZoomable = false
            }
            controller.getDetailsData = { date, completion in
                getDetailsData(date, { detailsData in
                    if let detailsData = detailsData, let data = detailsData.data(using: .utf8) {
                        Dagisisaz.readChart(data: data, extraCopiesCount: 0, sync: true, success: { collection in
                            Tafomefe.mainQueue().async {
                                completion(collection)
                            }
                        }) { error in
                            completion(nil)
                        }
                    } else {
                        completion(nil)
                    }
                })
            }
            resultController = controller
        }) { error in
            
        }
    }
    return resultController
}

public final class Vebirag: TKDisplayNode {
    private var chartView: Gepikafe {
        return self.view as! Gepikafe
    }
    
    public override init() {
        super.init()
        
        self.setViewBlock({
            return Gepikafe()
        })
    }
        
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func setup(theme: Dofezu, strings: Bogobusup) {
        self.chartView.apply(theme: theme, strings: strings, animated: false)
    }
    
    public func setup(controller: Subanet, noInitialZoom: Bool = false) {
        var displayRange = true
        var zoomToEnding = true
        if let controller = controller as? Vopafed {
            displayRange = !controller.hourly
        }
        if noInitialZoom {
            zoomToEnding = false
        }
        self.chartView.setup(controller: controller, displayRange: displayRange, zoomToEnding: zoomToEnding)
    }
    
    public func resetInteraction() {
        self.chartView.resetDetailsView()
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
