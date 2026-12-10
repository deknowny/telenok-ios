import Foundation
import UIKit
import AVFoundation
import CoreImage
import ImageIO
import TlkReactive
import Bimozis
import TlkLens

/// One photo being taken: reports `.began` when the shutter fires and then the upright image (or `.failed`).
final class TlkLensShot: NSObject, AVCapturePhotoCaptureDelegate {
    private let renderer: CIContext
    private let orientation: TlkLensOrientation
    private let mirrored: Bool
    private let encoded: Bool
    private let events = Kuzola<Nagirak>()

    init(renderer: CIContext, orientation: TlkLensOrientation, mirrored: Bool, encoded: Bool) {
        self.renderer = renderer
        self.orientation = orientation
        self.mirrored = mirrored
        self.encoded = encoded
        super.init()
    }

    /// The shot's events up to and including the final one.
    var result: Ludadet<Nagirak, Vudakuf> {
        return self.events.signal()
        |> take(until: { event in
            switch event {
            case .finished, .failed:
                return Dipogume(passthrough: true, complete: true)
            case .began:
                return Dipogume(passthrough: true, complete: false)
            }
        })
    }

    func photoOutput(_ output: AVCapturePhotoOutput, willCapturePhotoFor resolvedSettings: AVCaptureResolvedPhotoSettings) {
        self.events.putNext(.began)
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error {
            tlkLensLog("photo failed: \(error)")
            self.events.putNext(.failed)
            return
        }
        let source: CIImage?
        if self.encoded {
            if let data = photo.fileDataRepresentation(), let decoder = CGImageSourceCreateWithData(data as CFData, nil), let image = CGImageSourceCreateImageAtIndex(decoder, 0, nil) {
                source = CIImage(cgImage: image)
            } else {
                source = nil
            }
        } else if let pixelBuffer = photo.pixelBuffer {
            source = CIImage(cvPixelBuffer: pixelBuffer)
        } else {
            source = nil
        }
        guard let source else {
            tlkLensLog("photo has no picture")
            self.events.putNext(.failed)
            return
        }
        let exif = cameraPhotoExifOrientation(orientation: self.orientation.captureOrientation, mirror: self.mirrored)
        let upright = source.oriented(forExifOrientation: exif)
        guard let image = self.renderer.createCGImage(upright, from: upright.extent) else {
            self.events.putNext(.failed)
            return
        }
        self.events.putNext(.finished(UIImage(cgImage: image, scale: 1.0, orientation: .up), nil, CACurrentMediaTime()))
    }
}

#if targetEnvironment(simulator)
private let tlkLensSimulatorShots = Atomic<Int>(value: 0)

/// The simulator has no camera: a numbered gradient stands in for the photo, so screens and tests can tell shots
/// apart.
func tlkLensSimulatorShot(side: TlkLensSide) -> Ludadet<Nagirak, Vudakuf> {
    let number = tlkLensSimulatorShots.modify { $0 + 1 }
    let mirrored = side == .front
    return .single(.began)
    |> then(
        Ludadet<Nagirak, Vudakuf> { subscriber in
            subscriber.putNext(.finished(tlkLensSimulatorPicture(number: number, mirrored: mirrored), nil, CACurrentMediaTime()))
            subscriber.putCompletion()
            return EmptyDisposable
        }
        |> runOn(Tafomefe.concurrentDefaultQueue())
        |> delay(0.3, queue: Tafomefe.concurrentDefaultQueue())
    )
}

private func tlkLensSimulatorPicture(number: Int, mirrored: Bool) -> UIImage {
    let size = CGSize(width: 1080.0, height: 1440.0)
    let hue = CGFloat((number * 37) % 100) / 100.0
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    format.opaque = true
    return UIGraphicsImageRenderer(size: size, format: format).image { context in
        let canvas = context.cgContext
        if mirrored {
            canvas.translateBy(x: size.width, y: 0.0)
            canvas.scaleBy(x: -1.0, y: 1.0)
        }
        let colors = [UIColor(hue: hue, saturation: 0.75, brightness: 0.9, alpha: 1.0).cgColor, UIColor(hue: hue, saturation: 0.85, brightness: 0.3, alpha: 1.0).cgColor] as CFArray
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
            canvas.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
        }
        let label = "\(number)" as NSString
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 480.0, weight: .heavy),
            .foregroundColor: UIColor(white: 1.0, alpha: 0.85)
        ]
        let labelSize = label.size(withAttributes: attributes)
        label.draw(at: CGPoint(x: (size.width - labelSize.width) / 2.0, y: (size.height - labelSize.height) / 2.0), withAttributes: attributes)
    }
}
#endif
