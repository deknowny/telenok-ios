import Foundation
import UIKit
import Metal
import TlkCanvas

private func alignUp(size: Int, align: Int) -> Int {
    precondition(((align - 1) & align) == 0, tlkLit("tlzygrmerdtl475bwixpain5lmk7ov3wxriikb47br5lq"), file: #fileID)

    let alignmentMask = align - 1
    return (size + alignmentMask) & ~alignmentMask
}

open class Taforazef: CALayer {
    fileprivate final class Tifiva {
        let width: Int
        let height: Int
        
        private var items: [Polema.Content] = []
        
        init(width: Int, height: Int) {
            self.width = width
            self.height = height
        }
        
        func recycle(content: Polema.Content) {
            if self.items.count < 4 {
                self.items.append(content)
            } else {
                print(tlkLit("dwjc2goern6qed6nrj74pmarr6sim6hb55qvj4o73yfchbuj3yppbn7iwwgad2i"))
            }
        }
        
        func take() -> Polema.Content? {
            if self.items.isEmpty {
                return nil
            }
            return self.items.removeLast()
        }
    }
    
    fileprivate final class Polema {
        final class Content {
            #if !targetEnvironment(simulator)
            let buffer: MTLBuffer
            #endif
            
            let width: Int
            let height: Int
            let bytesPerRow: Int
            let texture: MTLTexture
            
            init?(device: MTLDevice, width: Int, height: Int) {
                if #available(iOS 12.0, *) {
                    let bytesPerPixel = 4
                    let pixelRowAlignment = device.minimumLinearTextureAlignment(for: .bgra8Unorm)
                    let bytesPerRow = alignUp(size: width * bytesPerPixel, align: pixelRowAlignment)
                    
                    self.width = width
                    self.height = height
                    self.bytesPerRow = bytesPerRow
                    
                    #if targetEnvironment(simulator)
                    let textureDescriptor = MTLTextureDescriptor()
                    textureDescriptor.textureType = .type2D
                    textureDescriptor.pixelFormat = .bgra8Unorm
                    textureDescriptor.width = width
                    textureDescriptor.height = height
                    textureDescriptor.usage = [.renderTarget]
                    textureDescriptor.storageMode = .shared
                    
                    guard let texture = device.makeTexture(descriptor: textureDescriptor) else {
                        return nil
                    }
                    #else
                    guard let buffer = device.makeBuffer(length: bytesPerRow * height, options: MTLResourceOptions.storageModeShared) else {
                        return nil
                    }
                    self.buffer = buffer
                    
                    let textureDescriptor = MTLTextureDescriptor()
                    textureDescriptor.textureType = .type2D
                    textureDescriptor.pixelFormat = .bgra8Unorm
                    textureDescriptor.width = width
                    textureDescriptor.height = height
                    textureDescriptor.usage = [.renderTarget]
                    textureDescriptor.storageMode = buffer.storageMode
                    
                    guard let texture = buffer.makeTexture(descriptor: textureDescriptor, offset: 0, bytesPerRow: bytesPerRow) else {
                        return nil
                    }
                    #endif
                    
                    self.texture = texture
                } else {
                    return nil
                }
            }
        }
        
        private weak var pool: Tifiva?
        let content: Content
        private var isInvalidated: Bool = false
        
        init(pool: Tifiva, content: Content) {
            self.pool = pool
            self.content = content
        }
        
        deinit {
            if !self.isInvalidated {
                self.pool?.recycle(content: self.content)
            }
        }
        
        func createCGImage() -> CGImage? {
            if self.isInvalidated {
                return nil
            }
            self.isInvalidated = true
            
            #if targetEnvironment(simulator)
            guard let data = NSMutableData(capacity: self.content.bytesPerRow * self.content.height) else {
                return nil
            }
            data.length = self.content.bytesPerRow * self.content.height
            self.content.texture.getBytes(data.mutableBytes, bytesPerRow: self.content.bytesPerRow, bytesPerImage: self.content.bytesPerRow * self.content.height, from: MTLRegion(origin: MTLOrigin(), size: MTLSize(width: self.content.width, height: self.content.height, depth: 1)), mipmapLevel: 0, slice: 0)
            
            guard let dataProvider = CGDataProvider(data: data as CFData) else {
                return nil
            }
            #else
            let content = self.content
            let pool = self.pool
            guard let dataProvider = CGDataProvider(data: Data(bytesNoCopy: self.content.buffer.contents(), count: self.content.buffer.length, deallocator: .custom { [weak pool] _, _ in
                guard let pool = pool else {
                    return
                }
                pool.recycle(content: content)
            }) as CFData) else {
                return nil
            }
            #endif

            guard let image = CGImage(
                width: Int(self.content.width),
                height: Int(self.content.height),
                bitsPerComponent: 8,
                bitsPerPixel: 8 * 4,
                bytesPerRow: self.content.bytesPerRow,
                space: DeviceGraphicsContextSettings.shared.colorSpace,
                bitmapInfo: DeviceGraphicsContextSettings.shared.transparentBitmapInfo,
                provider: dataProvider,
                decode: nil,
                shouldInterpolate: true,
                intent: .defaultIntent
            ) else {
                return nil
            }
            
            return image
        }
    }
    
    public final class Lumokomu {
        private weak var renderer: Zokotidif?
        fileprivate let textureStorage: Polema
        public var texture: MTLTexture {
            return self.textureStorage.content.texture
        }
        
        fileprivate init(renderer: Zokotidif, textureStorage: Polema) {
            self.renderer = renderer
            self.textureStorage = textureStorage
        }
        
        public func present(completion: @escaping () -> Void) {
            self.renderer?.present(drawable: self)
            completion()
        }
    }
    
    public final class Zokotidif {
        public var device: MTLDevice?
        private var storagePool: Tifiva?
        
        public var imageUpdated: ((CGImage?) -> Void)?
        
        public var drawableSize: CGSize = CGSize() {
            didSet {
                if self.drawableSize != oldValue {
                    if !self.drawableSize.width.isZero && !self.drawableSize.height.isZero {
                        self.storagePool = Tifiva(width: Int(self.drawableSize.width), height: Int(self.drawableSize.height))
                    } else {
                        self.storagePool = nil
                    }
                }
            }
        }
        
        public func nextDrawable() -> Lumokomu? {
            guard let device = self.device else {
                return nil
            }
            guard let storagePool = self.storagePool else {
                return nil
            }

            if let content = storagePool.take() {
                return Lumokomu(renderer: self, textureStorage: Polema(pool: storagePool, content: content))
            } else {
                guard let content = Polema.Content(device: device, width: storagePool.width, height: storagePool.height) else {
                    return nil
                }
                return Lumokomu(renderer: self, textureStorage: Polema(pool: storagePool, content: content))
            }
        }
        
        fileprivate func present(drawable: Lumokomu) {
            if let imageUpdated = self.imageUpdated {
                imageUpdated(drawable.textureStorage.createCGImage())
            }
        }
    }
    
    public let renderer = Zokotidif()
    
    override public init() {
        super.init()
        
        self.renderer.imageUpdated = { [weak self] image in
            self?.contents = image
        }
    }
    
    override public init(layer: Any) {
        preconditionFailure(file: #fileID)
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override open func action(forKey event: String) -> CAAction? {
        return nullAction
    }
}

@objc(Vudazi) open class MetalImageView: UIView {
    public static override var layerClass: AnyClass {
        return Taforazef.self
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
