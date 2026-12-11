import Foundation
import UIKit
import TlkCanvas
import Metal
import simd
import CoreImage

private let maxBorderWidth: Float = 40.0

final class StickerOutlineRenderPass: Relosafoz {
    var value: simd_float1 = 0.0
    
    private var context: CIContext?
    
    private var edgeMaskFilter: CIFilter?
    private var edgeMaskImage: (CIImage, simd_float1)?
    
    private var maskFilter: CIFilter?
    private var alphaFilter: CIFilter?
    private var blendFilter: CIFilter?
    private var sourceAtopFilter: CIFilter?
    private var whiteImage: CIImage?
    
    private var outputTexture: MTLTexture?
    
    func setup(device: MTLDevice, library: MTLLibrary) {
        self.context = CIContext(mtlDevice: device, options: [.workingColorSpace : CGColorSpaceCreateDeviceRGB()])
    }
    
    func process(input: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        guard self.value > 0.005, let context = self.context else {
            return input
        }
        
        let width = self.value * maxBorderWidth
        
        if self.maskFilter == nil {
            self.edgeMaskFilter = CIFilter(name: "CIBlendWithMask")
            self.edgeMaskFilter?.setValue(CIImage(color: .clear), forKey: kCIInputBackgroundImageKey)
            
            self.maskFilter = CIFilter(name: tlkLit("wsw3a6hva43q7gann3xhsexeqehlxuy"))
           
            self.alphaFilter = CIFilter(name: "CIColorMatrix")
            self.alphaFilter?.setValue(CIVector(x: 0, y: 0, z: 0, w: 0), forKey: "inputRVector")
            self.alphaFilter?.setValue(CIVector(x: 0, y: 0, z: 0, w: 0), forKey: "inputGVector")
            self.alphaFilter?.setValue(CIVector(x: 0, y: 0, z: 0, w: 0), forKey: "inputBVector")
            self.alphaFilter?.setValue(CIVector(x: 0, y: 0, z: 0, w: 1), forKey: "inputAVector")
            self.blendFilter = CIFilter(name: "CIBlendWithMask")
            self.sourceAtopFilter = CIFilter(name: tlkLit("hvygclykiizgcacske52pyxdpl45jzm7qt6go"))
            self.whiteImage = CIImage(color: .white)
        }
        
        if self.edgeMaskImage == nil || self.edgeMaskImage?.1 != width {
            self.edgeMaskImage = (roundedCornersMaskImage(outlineWidth: CGFloat(width)), width)
        }
        
        self.edgeMaskFilter?.setValue(CIImage(mtlTexture: input), forKey: kCIInputImageKey)
        self.edgeMaskFilter?.setValue(self.edgeMaskImage?.0, forKey: kCIInputMaskImageKey)
        
        guard let image = self.edgeMaskFilter?.outputImage else {
            return input
        }
        
        guard let maskFilter = self.maskFilter else {
            return input
        }
        
        maskFilter.setValue(width, forKey: kCIInputRadiusKey)
        maskFilter.setValue(image, forKey: kCIInputImageKey)
        
        guard let eroded = maskFilter.outputImage else {
            return input
        }
        
        self.sourceAtopFilter?.setValue(self.whiteImage, forKey: kCIInputImageKey)
        self.sourceAtopFilter?.setValue(eroded, forKey: kCIInputBackgroundImageKey)
        
        guard let colorizedImage = self.sourceAtopFilter?.outputImage?.cropped(to: eroded.extent) else {
            return input
        }
        
        self.alphaFilter?.setValue(image, forKey: kCIInputImageKey)

        guard let alphaOnlyImage = self.alphaFilter?.outputImage, let whiteImage = self.whiteImage else {
            return input
        }
        
        let blendMask = alphaOnlyImage.composited(over: whiteImage).cropped(to: alphaOnlyImage.extent)
        
        self.blendFilter?.setValue(colorizedImage, forKey: kCIInputImageKey)
        self.blendFilter?.setValue(blendMask, forKey: kCIInputMaskImageKey)
        self.blendFilter?.setValue(CIImage(color: .clear), forKey: kCIInputBackgroundImageKey)
        
        guard let outline = self.blendFilter?.outputImage else {
            return input
        }
        
        var resultImage = outline.composited(over: image)
        resultImage = outline.composited(over: resultImage)
        
        if self.outputTexture == nil {
            let textureDescriptor = MTLTextureDescriptor()
            textureDescriptor.textureType = .type2D
            textureDescriptor.width = input.width
            textureDescriptor.height = input.height
            textureDescriptor.pixelFormat = input.pixelFormat
            textureDescriptor.storageMode = .private
            textureDescriptor.usage = [.shaderRead, .shaderWrite, .renderTarget]
            guard let texture = device.makeTexture(descriptor: textureDescriptor) else {
                return nil
            }
            self.outputTexture = texture
            texture.label = tlkLit("gdhkwzo6xtbs7wuo23j4sw3wsdfxejc4")
        }
        
        guard let outputTexture = self.outputTexture else {
            return input
        }
        
        let renderDestination = CIRenderDestination(mtlTexture: outputTexture, commandBuffer: commandBuffer)
        _ = try? context.startTask(toRender: resultImage, to: renderDestination)
        return outputTexture
    }
}

private func roundedCornersMaskImage(outlineWidth: CGFloat) -> CIImage {
    let rectSize = CGSize(width: floor(1080.0 * 0.97) - outlineWidth * 2.0, height: floor(1080.0 * 0.97) - outlineWidth * 2.0)
    let cornerRadius = floor(1080.0 * 0.97) / 8.0 - outlineWidth
    let image = generateImage(CGSize(width: 1080.0, height: 1920.0), opaque: true, scale: 1.0) { size, context in
        context.setFillColor(UIColor.black.cgColor)
        context.fill(CGRect(origin: .zero, size: size))
        context.addPath(CGPath(roundedRect: CGRect(origin: CGPoint(x: floor((1080.0 - rectSize.width) / 2.0), y: floor((1920.0 - rectSize.width) / 2.0)), size: rectSize), cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil))
        context.setFillColor(UIColor.white.cgColor)
        context.fillPath()
    }?.cgImage
    return CIImage(cgImage: image!)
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
