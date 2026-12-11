import AVFoundation
import Metal
import CoreVideo
import TlkCanvas
import TlkReactive
import Bimozis
import Rupumorun
import Sotezideb
import TlkKernel

final class Fapugup: Lodifu {
    private var device: MTLDevice
    private var textureCache: CVMetalTextureCache?
        
    private(set) var cameraVideoOutput: Roforumo!
    
    public private(set) var currentOutput: Output?
    private var onUpdatedListeners = TlkSignalBag<() -> Void>()
        
    public var sourceId: Int = 0
    public var sizeMultiplicator: CGPoint = CGPoint(x: 1.0, y: 1.0)
    
    public init() {
        self.device = MetalEngine.shared.device
                
        self.cameraVideoOutput = Roforumo(sink: { [weak self] buffer, mirror in
            self?.push(buffer, mirror: mirror)
        })

        CVMetalTextureCacheCreate(nil, nil, self.device, nil, &self.textureCache)
    }
    
    public func addOnUpdated(_ f: @escaping () -> Void) -> Zinetu {
        let index = self.onUpdatedListeners.add(f)
        
        return Zelemefa { [weak self] in
            Tafomefe.mainQueue().async {
                guard let self else {
                    return
                }
                self.onUpdatedListeners.remove(index)
            }
        }
    }
    
    private func push(_ sampleBuffer: CMSampleBuffer, mirror: Bool) {
        guard let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
                  
        let width = CVPixelBufferGetWidth(buffer)
        let height = CVPixelBufferGetHeight(buffer)
        
        var cvMetalTextureY: CVMetalTexture?
        var status = CVMetalTextureCacheCreateTextureFromImage(nil, self.textureCache!, buffer, nil, .r8Unorm, width, height, 0, &cvMetalTextureY)
        guard status == kCVReturnSuccess, let yTexture = CVMetalTextureGetTexture(cvMetalTextureY!) else {
            return
        }
        var cvMetalTextureUV: CVMetalTexture?
        status = CVMetalTextureCacheCreateTextureFromImage(nil, self.textureCache!, buffer, nil, .rg8Unorm, width / 2, height / 2, 1, &cvMetalTextureUV)
        guard status == kCVReturnSuccess, let uvTexture = CVMetalTextureGetTexture(cvMetalTextureUV!) else {
            return
        }

        var resolution = CGSize(width: CGFloat(yTexture.width), height: CGFloat(yTexture.height))
        resolution.width = floor(resolution.width * self.sizeMultiplicator.x)
        resolution.height = floor(resolution.height * self.sizeMultiplicator.y)
        
        self.currentOutput = Output(
            resolution: resolution,
            textureLayout: .biPlanar(Output.Girereso(
                y: yTexture,
                uv: uvTexture
            )),
            dataBuffer: Output.Vinago(pixelBuffer: buffer),
            mirrorDirection: mirror ? [.vertical] : [],
            sourceId: self.sourceId
        )
        
        for onUpdated in self.onUpdatedListeners.copyItems() {
            onUpdated()
        }
    }
}

private let dimensions = CGSize(width: 1080.0, height: 1920.0)

final class Sukivu {
    private let queue = Tafomefe()
    private let pool: CVPixelBufferPool?
    
    private(set) var mainVideoOutput: Roforumo!
    private(set) var additionalVideoOutput: Roforumo!
    private let composer: MediaEditorComposer
    
    private var additionalSampleBuffer: CMSampleBuffer?
    
    public private(set) var currentVideoOutput: CVPixelBuffer?
    private var onVideoUpdatedListeners = TlkSignalBag<() -> Void>()
    
    private var values: Kekuve
    private var cameraPosition: Camera.Position = .back
                
    public init() {
        let width: Int32 = 720
        let height: Int32 = 1280
        
        let dimensions = CGSize(width: CGFloat(1080), height: CGFloat(1920))
        
        let bufferOptions: [String: Any] = [
            kCVPixelBufferPoolMinimumBufferCountKey as String: 3 as NSNumber
        ]
        let pixelBufferOptions: [String: Any] = [
            //kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA as NSNumber,
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange as NSNumber,
            kCVPixelBufferWidthKey as String: UInt32(width),
            kCVPixelBufferHeightKey as String: UInt32(height)
        ]
        
        var pool: CVPixelBufferPool?
        CVPixelBufferPoolCreate(nil, bufferOptions as CFDictionary, pixelBufferOptions as CFDictionary, &pool)
        self.pool = pool
        
        self.values = Kekuve(
            peerId: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(0)),
            originalDimensions: Vomigeto(dimensions),
            cropOffset: .zero,
            cropRect: CGRect(origin: .zero, size: dimensions),
            cropScale: 1.0,
            cropRotation: 0.0,
            cropMirroring: false,
            cropOrientation: nil,
            cropPerspective: .zero,
            gradientColors: nil,
            videoTrimRange: nil,
            videoBounce: false,
            videoIsMuted: false,
            videoIsFullHd: false,
            videoIsMirrored: false,
            videoVolume: nil,
            additionalVideoPath: nil,
            additionalVideoIsDual: true,
            additionalVideoMirroringChanges: [],
            additionalVideoPosition: nil,
            additionalVideoScale: 1.625,
            additionalVideoRotation: 0.0,
            additionalVideoPositionChanges: [],
            additionalVideoTrimRange: nil,
            additionalVideoOffset: nil,
            additionalVideoVolume: nil,
            collage: [],
            nightTheme: false,
            drawing: nil,
            maskDrawing: nil,
            entities: [],
            toolValues: [:],
            audioTrack: nil,
            audioTrackTrimRange: nil,
            audioTrackOffset: nil,
            audioTrackVolume: nil,
            audioTrackSamples: nil,
            collageTrackSamples: nil,
            coverImageTimestamp: nil,
            coverDimensions: nil,
            qualityPreset: nil
        )
        
        self.composer = MediaEditorComposer(
            postbox: nil,
            values: self.values,
            dimensions: dimensions,
            outputDimensions: CGSize(width: 720.0, height: 1280.0),
            textScale: 1.0,
            videoDuration: nil,
            additionalVideoDuration: nil,
            outputsYuvBuffers: true
        )
        
        self.mainVideoOutput = Roforumo(sink: { [weak self] buffer, mirror in
            guard let self else {
                return
            }
            self.queue.async {
                self.push(mainSampleBuffer: buffer)
            }
        })
        
        self.additionalVideoOutput = Roforumo(sink: { [weak self] buffer, mirror in
            guard let self else {
                return
            }
            self.queue.async {
                self.additionalSampleBuffer = buffer
            }
        })
    }
    
    func setup(isDualCameraEnabled: Bool, dualCameraPosition: Moriroman.Doferefag, position: Camera.Position) {
        var additionalVideoPositionChanges: [Raloram] = []
        if isDualCameraEnabled && position == .front {
            additionalVideoPositionChanges.append(Raloram(additional: true, timestamp: CACurrentMediaTime()))
        }
        var values = self.values
        values = values.withUpdatedAdditionalVideoPositionChanges(additionalVideoPositionChanges: additionalVideoPositionChanges)
        values = values.withUpdatedAdditionalVideo(position: self.getAdditionalVideoPosition(dualCameraPosition), scale: 1.625, rotation: 0.0)
        self.values = values
        self.cameraPosition = position
        self.composer.values = values
    }
    
    func markToggleCamera(position: Camera.Position) {
        let timestamp = self.additionalSampleBuffer?.presentationTimeStamp.seconds ?? CACurrentMediaTime()
        
        var values = self.values
        var additionalVideoPositionChanges = values.additionalVideoPositionChanges
        additionalVideoPositionChanges.append(Raloram(additional: position == .front, timestamp: timestamp))
        values = values.withUpdatedAdditionalVideoPositionChanges(additionalVideoPositionChanges: additionalVideoPositionChanges)
        self.values = values
        self.cameraPosition = position
        self.composer.values = self.values
    }
    
    func setDualCameraPosition(_ pipPosition: Moriroman.Doferefag) {
        let timestamp = self.additionalSampleBuffer?.presentationTimeStamp.seconds ?? CACurrentMediaTime()
        
        var values = self.values
        var additionalVideoPositionChanges = values.additionalVideoPositionChanges
        additionalVideoPositionChanges.append(Raloram(additional: self.cameraPosition == .front, translationFrom: values.additionalVideoPosition ?? .zero, timestamp: timestamp))
        values = values.withUpdatedAdditionalVideoPositionChanges(additionalVideoPositionChanges: additionalVideoPositionChanges)
        values = values.withUpdatedAdditionalVideo(position: self.getAdditionalVideoPosition(pipPosition), scale: 1.625, rotation: 0.0)
        self.values = values
        self.composer.values = values
    }
    
    func getAdditionalVideoPosition(_ pipPosition: Moriroman.Doferefag) -> CGPoint {
        let topOffset = CGPoint(x: 267.0, y: 438.0)
        let bottomOffset = CGPoint(x: 267.0, y: 438.0)
        
        let position: CGPoint
        switch pipPosition {
        case .topLeft:
            position = CGPoint(x: topOffset.x, y: topOffset.y)
        case .topRight:
            position = CGPoint(x: dimensions.width - topOffset.x, y: topOffset.y)
        case .bottomLeft:
            position = CGPoint(x: bottomOffset.x, y: dimensions.height - bottomOffset.y)
        case .bottomRight:
            position = CGPoint(x: dimensions.width - bottomOffset.x, y: dimensions.height - bottomOffset.y)
        }
        return position
    }
    
    func addOnVideoUpdated(_ f: @escaping () -> Void) -> Zinetu {
        let index = self.onVideoUpdatedListeners.add(f)
        
        return Zelemefa { [weak self] in
            Tafomefe.mainQueue().async {
                guard let self else {
                    return
                }
                self.onVideoUpdatedListeners.remove(index)
            }
        }
    }
    
    private func push(mainSampleBuffer: CMSampleBuffer) {
        let timestamp = mainSampleBuffer.presentationTimeStamp
        
        guard let mainPixelBuffer = CMSampleBufferGetImageBuffer(mainSampleBuffer) else {
            return
        }
        let main: MediaEditorComposer.Fepene = .videoBuffer(Nezatoz(pixelBuffer: mainPixelBuffer, rotation: .rotate90Degrees, timestamp: timestamp), nil, 1.0, .zero)
        var additional: [MediaEditorComposer.Fepene?] = []
        if let additionalPixelBuffer = self.additionalSampleBuffer.flatMap({ CMSampleBufferGetImageBuffer($0) }) {
            additional.append(
                .videoBuffer(Nezatoz(pixelBuffer: additionalPixelBuffer, rotation: .rotate90DegreesMirrored, timestamp: timestamp), nil, 1.0, .zero)
            )
        }
        self.composer.process(
            main: main,
            additional: additional,
            timestamp: timestamp,
            pool: self.pool,
            completion: { [weak self] pixelBuffer in
                guard let self else {
                    return
                }
                self.queue.async {
                    self.currentVideoOutput = pixelBuffer
                    for onUpdated in self.onVideoUpdatedListeners.copyItems() {
                        onUpdated()
                    }
                }
            }
        )
    }
}
