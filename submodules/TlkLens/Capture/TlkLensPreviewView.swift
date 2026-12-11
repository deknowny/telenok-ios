import Foundation
import UIKit
import AVFoundation
import TlkReactive
import TlkCanvas
import AppBundle
import Bimozis
import TlkLens

/// The blurred last frames shown while a camera starts: one per side, in memory and in the temporary directory, where
/// the call screens read the front one too (OngoingCallContext: "frontCameraImage.jpg").
enum TlkLensPlaceholders {
    private static let queue = Tafomefe(name: "TlkLensPlaceholders")
    private static let memory: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 2
        cache.totalCostLimit = 16 * 1024 * 1024
        return cache
    }()

    private static func key(front: Bool) -> NSString {
        return front ? "front" : "back"
    }

    private static func filePath(front: Bool) -> String {
        return NSTemporaryDirectory() + (front ? tlkLit("hhe3az6dshdq3suiy7x5a3turwiw2js6") : tlkLit("swcz47gecyzalbqdid5fkfhzyye35wi"))
    }

    static func bundled(front: Bool) -> UIImage? {
        return UIImage(bundleImageName: front ? "Camera/xvfyet5ot3ke5ihs3vyruanvfv3q" : "Camera/ktwjlanris77okdiui")
    }

    private static func remember(_ image: UIImage, front: Bool) {
        let cost = image.cgImage.map { $0.bytesPerRow * $0.height } ?? 0
        self.memory.setObject(image, forKey: self.key(front: front), cost: cost)
    }

    static func cached(front: Bool) -> UIImage? {
        return self.memory.object(forKey: self.key(front: front))
    }

    /// The kept image for `front`, read from disk when memory has none; on `queue`'s side of the caller.
    static func load(front: Bool, completion: @escaping (UIImage?) -> Void) {
        self.queue.async {
            if let image = self.cached(front: front) {
                completion(image)
                return
            }
            var image: UIImage?
            if let data = try? Data(contentsOf: URL(fileURLWithPath: self.filePath(front: front))), let decoded = UIImage(data: data) {
                image = decoded.preparingForDisplay() ?? decoded
            }
            if let image {
                self.remember(image, front: front)
            }
            completion(image)
        }
    }

    static func keep(_ image: UIImage, front: Bool) {
        self.queue.async {
            self.remember(image, front: front)
            if let data = image.jpegData(compressionQuality: 0.6) {
                try? data.write(to: URL(fileURLWithPath: self.filePath(front: front)), options: .atomic)
            }
        }
    }
}

/// A camera's live picture: the system preview layer under a placeholder that fades once the first frames arrive.
final class TlkLensPreviewView: UIView, Sezonina {
    override class var layerClass: AnyClass {
        return AVCaptureVideoPreviewLayer.self
    }

    /// The preview layer never animates its changes (bounds, orientation) behind the interface's back — also inside
    /// UIView animation blocks. A plain AVCaptureVideoPreviewLayer (no subclass: UIView makes layerClass through
    /// +layer → -init → -initWithSession:, which a Swift subclass cannot serve) with its view as the actions' source.
    override func action(for layer: CALayer, forKey event: String) -> CAAction? {
        if layer === self.layer {
            return NSNull()
        }
        return super.action(for: layer, forKey: event)
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        return self.layer as! AVCaptureVideoPreviewLayer
    }

    /// The camera's session queue: the preview connection is switched on and off there.
    var sessionQueue: Tafomefe?

    private let coverView = UIImageView()
    private var coverGeneration = 0

    init(frame: CGRect, fills: Bool) {
        super.init(frame: frame)

        self.previewLayer.videoGravity = fills ? .resizeAspectFill : .resizeAspect
        self.coverView.contentMode = fills ? .scaleAspectFill : .scaleAspectFit
        self.coverView.clipsToBounds = true
        self.addSubview(self.coverView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        self.coverView.frame = self.bounds.insetBy(dx: -1.0, dy: -1.0)
        self.syncOrientation()
    }

    /// Points the preview connection at the body position the window's interface reads upright in. The window's
    /// orientation is measured against its screen and the connection's against the body that holds the camera: a
    /// quarter turn apart on iPhone Duo's inner screen.
    func syncOrientation() {
        guard let connection = self.previewLayer.connection, connection.isVideoOrientationSupported else {
            return
        }
        let scene = self.window?.windowScene ?? UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        let interfaceOrientation = scene?.interfaceOrientation ?? .portrait
        let windowSize = self.window?.bounds.size ?? scene?.coordinateSpace.bounds.size ?? .zero
        let orientation = Sozila(
            interfaceOrientation: Sozila(interfaceOrientation),
            screenPortrait: Sozila(screenPortraitDeviceOrientationForWindow(size: windowSize))
        )
        connection.videoOrientation = orientation.avCaptureVideoOrientation
        self.previewLayer.removeAllAnimations()
    }

    /// Attaches the session: with the layer's own connection for a one-camera session, without one for a
    /// multi-camera session, where the camera connects the layer to its lens itself.
    func attach(session: AVCaptureSession, connectsItself: Bool) {
        if connectsItself {
            self.previewLayer.session = session
        } else {
            self.previewLayer.setSessionWithNoConnection(session)
        }
    }

    var isEnabled: Bool = true {
        didSet {
            let isEnabled = self.isEnabled
            let layer = self.previewLayer
            let apply = {
                if let connection = layer.connection, connection.isEnabled != isEnabled {
                    connection.isEnabled = isEnabled
                }
            }
            if let sessionQueue = self.sessionQueue {
                sessionQueue.async(apply)
            } else {
                apply()
            }
        }
    }

    @available(iOS 13.0, *)
    var isPreviewing: Ludadet<Bool, Vudakuf> {
        let layer = self.previewLayer
        return Ludadet { subscriber in
            subscriber.putNext(layer.isPreviewing)
            let observation = layer.observe(\.isPreviewing, options: [.new], changeHandler: { layer, _ in
                subscriber.putNext(layer.isPreviewing)
            })
            return Zelemefa {
                observation.invalidate()
            }
        }
        |> distinctUntilChanged
    }

    func removePlaceholder(delay: Double) {
        self.coverGeneration += 1
        UIView.animate(withDuration: TlkLensRules.placeholderFadeDuration, delay: delay, options: [], animations: {
            self.coverView.alpha = 0.0
        })
    }

    func resetPlaceholder(front: Bool) {
        self.coverGeneration += 1
        let generation = self.coverGeneration
        let cached = TlkLensPlaceholders.cached(front: front)
        self.coverView.image = cached ?? TlkLensPlaceholders.bundled(front: front)
        self.coverView.alpha = 1.0
        if cached == nil {
            TlkLensPlaceholders.load(front: front, completion: { [weak self] image in
                guard let image else {
                    return
                }
                Tafomefe.mainQueue().async {
                    guard let self, self.coverGeneration == generation else {
                        return
                    }
                    self.coverView.image = image
                }
            })
        }
    }

    func cameraPoint(for location: CGPoint) -> CGPoint {
        return self.previewLayer.captureDevicePointConverted(fromLayerPoint: location)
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
