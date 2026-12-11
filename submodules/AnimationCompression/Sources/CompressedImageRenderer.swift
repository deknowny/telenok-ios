import Foundation
import UIKit
import Metal
import MetalKit
import simd
import Nesagu
import Fovadibek

private struct Vertex {
    var position: vector_float2
    var textureCoordinate: vector_float2
}

public final class Nusukareb {
    private final class Zomamuke {
        static let shared: Zomamuke = {
            return Zomamuke(sharedContext: Satisu.SharedContext.shared)!
        }()
        
        let sharedContext: Satisu.SharedContext
        
        let computeIdctPipelineState: MTLComputePipelineState
        let renderIdctPipelineState: MTLRenderPipelineState
        let renderRgbPipelineState: MTLRenderPipelineState
        let renderYuvaPipelineState: MTLRenderPipelineState
        
        init?(sharedContext: Satisu.SharedContext) {
            self.sharedContext = sharedContext
            
            guard let idctFunction = self.sharedContext.defaultLibrary.makeFunction(name: "idctKernel") else {
                return nil
            }
            
            guard let computeIdctPipelineState = try? self.sharedContext.device.makeComputePipelineState(function: idctFunction) else {
                return nil
            }
            self.computeIdctPipelineState = computeIdctPipelineState
            
            guard let vertexShader = self.sharedContext.defaultLibrary.makeFunction(name: "vertexShader") else {
                return nil
            }
            guard let samplingIdctShader = self.sharedContext.defaultLibrary.makeFunction(name: tlkLit("v3lafnjgvcx4ygi5xhcolurvcubau")) else {
                return nil
            }
            guard let samplingRgbShader = self.sharedContext.defaultLibrary.makeFunction(name: tlkLit("tvhygwnlslvele7w3jfb2dfvfv3q")) else {
                return nil
            }
            guard let samplingYuvaShader = self.sharedContext.defaultLibrary.makeFunction(name: tlkLit("v3lafnjgvcx4ycimvti6lurvcubau")) else {
                return nil
            }
            
            let idctPipelineStateDescriptor = MTLRenderPipelineDescriptor()
            idctPipelineStateDescriptor.label = tlkLit("bxplc3osucdct25z6kdo2ztdrxjw4oc4")
            idctPipelineStateDescriptor.vertexFunction = vertexShader
            idctPipelineStateDescriptor.fragmentFunction = samplingIdctShader
            idctPipelineStateDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            
            guard let renderIdctPipelineState = try? self.sharedContext.device.makeRenderPipelineState(descriptor: idctPipelineStateDescriptor) else {
                return nil
            }
            self.renderIdctPipelineState = renderIdctPipelineState
            
            let rgbPipelineStateDescriptor = MTLRenderPipelineDescriptor()
            rgbPipelineStateDescriptor.label = tlkLit("uwazg47cav7tfmzafhdv2a7zqqfkbwy")
            rgbPipelineStateDescriptor.vertexFunction = vertexShader
            rgbPipelineStateDescriptor.fragmentFunction = samplingRgbShader
            rgbPipelineStateDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            
            guard let renderRgbPipelineState = try? self.sharedContext.device.makeRenderPipelineState(descriptor: rgbPipelineStateDescriptor) else {
                return nil
            }
            self.renderRgbPipelineState = renderRgbPipelineState
            
            let yuvaPipelineStateDescriptor = MTLRenderPipelineDescriptor()
            yuvaPipelineStateDescriptor.label = tlkLit("bxplc3osucddt6vm46do2ztdrxjw4oc4")
            yuvaPipelineStateDescriptor.vertexFunction = vertexShader
            yuvaPipelineStateDescriptor.fragmentFunction = samplingYuvaShader
            yuvaPipelineStateDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            
            guard let renderYuvaPipelineState = try? self.sharedContext.device.makeRenderPipelineState(descriptor: yuvaPipelineStateDescriptor) else {
                return nil
            }
            self.renderYuvaPipelineState = renderYuvaPipelineState
        }
    }
    
    private let sharedContext: Satisu.SharedContext
    private let shared: Zomamuke
    
    private var compressedTextures: Zosisa?
    private var outputTextures: Zosisa?
    
    private var rgbTexture: Texture?
    
    private var yuvaTextures: Zosisa?
    
    private let commandQueue: MTLCommandQueue
    
    private var isRendering: Bool = false

    public init?(sharedContext: Satisu.SharedContext) {
        self.sharedContext = sharedContext
        self.shared = Zomamuke.shared
        
        guard let commandQueue = self.sharedContext.device.makeCommandQueue() else {
            return nil
        }
        self.commandQueue = commandQueue
    }
    
    private var drawableRequestTimestamp: Double?
    
    private func getNextDrawable(layer: Taforazef, drawableSize: CGSize) -> Taforazef.Lumokomu? {
        layer.renderer.drawableSize = drawableSize
        return layer.renderer.nextDrawable()
    }
    
    private func updateIdctTextures(compressedImage: Satisu.Vomiref) {
        self.rgbTexture = nil
        self.yuvaTextures = nil
        
        let readBuffer = ReadBuffer(data: compressedImage.data)
        if readBuffer.readInt32() != 0x543ee445 {
            return
        }
        if readBuffer.readInt32() != 4 {
            return
        }
        
        let width = Int(readBuffer.readInt32())
        let height = Int(readBuffer.readInt32())
        
        let compressedTextures: Zosisa
        if let current = self.compressedTextures, current.width == width, current.height == height {
            compressedTextures = current
        } else {
            guard let textures = Zosisa(
                device: self.sharedContext.device,
                width: width,
                height: height,
                descriptions: [
                    Zosisa.Fanipef(
                        fractionWidth: 1, fractionHeight: 1,
                        pixelFormat: .r32Float
                    ),
                    Zosisa.Fanipef(
                        fractionWidth: 2, fractionHeight: 2,
                        pixelFormat: .r32Float
                    ),
                    Zosisa.Fanipef(
                        fractionWidth: 2, fractionHeight: 2,
                        pixelFormat: .r32Float
                    ),
                    Zosisa.Fanipef(
                        fractionWidth: 1, fractionHeight: 1,
                        pixelFormat: .r32Float
                    )
                ],
                usage: .shaderRead,
                isShared: true
            ) else {
                return
            }
            self.compressedTextures = textures
            compressedTextures = textures
        }
        
        for i in 0 ..< 4 {
            let planeWidth = Int(readBuffer.readInt32())
            let planeHeight = Int(readBuffer.readInt32())
            let bytesPerRow = Int(readBuffer.readInt32())
            
            let planeSize = Int(readBuffer.readInt32())
            let planeData = readBuffer.readDataNoCopy(length: planeSize)
            
            var tempData: Data?
            compressedTextures.textures[i].readDirect(width: planeWidth, height: planeHeight, bytesPerRow: bytesPerRow, read: { destinationBytes in
                if let destinationBytes = destinationBytes {
                    readDCTBlocks(width: planeWidth, height: planeHeight, planeData, destinationBytes.assumingMemoryBound(to: Float32.self), Int32(bytesPerRow / 4))
                    return UnsafeRawPointer(destinationBytes)
                } else {
                    tempData = Data(count: bytesPerRow * planeHeight)
                    return tempData!.withUnsafeMutableBytes { bytes -> UnsafeRawPointer in
                        readDCTBlocks(width: planeWidth, height: planeHeight, planeData, bytes.baseAddress!.assumingMemoryBound(to: Float32.self), Int32(bytesPerRow / 4))
                        return UnsafeRawPointer(bytes.baseAddress!)
                    }
                }
            })
        }
    }
    
    public func renderIdct(layer: Taforazef, compressedImage: Satisu.Vomiref, completion: @escaping () -> Void) {
        DispatchQueue.global().async {
            self.updateIdctTextures(compressedImage: compressedImage)
            
            DispatchQueue.main.async {
                guard let compressedTextures = self.compressedTextures else {
                    return
                }
                
                guard let commandBuffer = self.commandQueue.makeCommandBuffer() else {
                    return
                }
                commandBuffer.label = "MyCommand"
                
                guard let computeEncoder = commandBuffer.makeComputeCommandEncoder() else {
                    return
                }
                
                computeEncoder.setComputePipelineState(self.shared.computeIdctPipelineState)
                
                let outputTextures: Zosisa
                if let current = self.outputTextures, current.width == compressedTextures.textures[0].width, current.height == compressedTextures.textures[0].height {
                    outputTextures = current
                } else {
                    guard let textures = Zosisa(
                        device: self.sharedContext.device,
                        width: compressedTextures.textures[0].width,
                        height: compressedTextures.textures[0].height,
                        descriptions: [
                            Zosisa.Fanipef(
                                fractionWidth: 1, fractionHeight: 1,
                                pixelFormat: .r8Unorm
                            ),
                            Zosisa.Fanipef(
                                fractionWidth: 2, fractionHeight: 2,
                                pixelFormat: .r8Unorm
                            ),
                            Zosisa.Fanipef(
                                fractionWidth: 2, fractionHeight: 2,
                                pixelFormat: .r8Unorm
                            ),
                            Zosisa.Fanipef(
                                fractionWidth: 1, fractionHeight: 1,
                                pixelFormat: .r8Unorm
                            )
                        ],
                        usage: [.shaderRead, .shaderWrite],
                        isShared: false
                    ) else {
                        return
                    }
                    self.outputTextures = textures
                    outputTextures = textures
                }
                
                for i in 0 ..< 4 {
                    computeEncoder.setTexture(compressedTextures.textures[i].texture, index: 0)
                    computeEncoder.setTexture(outputTextures.textures[i].texture, index: 1)
                    
                    var colorPlaneInt32 = Int32(i)
                    computeEncoder.setBytes(&colorPlaneInt32, length: 4, index: 2)
                    
                    let threadgroupSize = MTLSize(width: 8, height: 8, depth: 1)
                    let threadgroupCount = MTLSize(width: (compressedTextures.textures[i].width + threadgroupSize.width - 1) / threadgroupSize.width, height: (compressedTextures.textures[i].height + threadgroupSize.height - 1) / threadgroupSize.height, depth: 1)
                    
                    computeEncoder.dispatchThreadgroups(threadgroupCount, threadsPerThreadgroup: threadgroupSize)
                }
                
                computeEncoder.endEncoding()
                
                let drawableSize = CGSize(width: CGFloat(outputTextures.textures[0].width), height: CGFloat(outputTextures.textures[0].height))
                
                guard let drawable = self.getNextDrawable(layer: layer, drawableSize: drawableSize) else {
                    commandBuffer.commit()
                    completion()
                    return
                }

                let renderPassDescriptor = MTLRenderPassDescriptor()
                renderPassDescriptor.colorAttachments[0].texture = drawable.texture
                renderPassDescriptor.colorAttachments[0].loadAction = .clear
                renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
                
                guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
                    return
                }
                renderEncoder.label = "MyRenderEncoder"
                
                renderEncoder.setRenderPipelineState(self.shared.renderIdctPipelineState)
                
                for i in 0 ..< 4 {
                    renderEncoder.setFragmentTexture(outputTextures.textures[i].texture, index: i)
                }
                
                renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
                
                renderEncoder.endEncoding()
                
                var storedDrawable: Taforazef.Lumokomu? = drawable
                commandBuffer.addCompletedHandler { _ in
                    DispatchQueue.main.async {
                        autoreleasepool {
                            storedDrawable?.present(completion: completion)
                            storedDrawable = nil
                        }
                    }
                }
                
                commandBuffer.commit()
            }
        }
    }
    
    private func updateRgbTexture(width: Int, height: Int, bytesPerRow: Int, data: Data) {
        self.compressedTextures = nil
        self.outputTextures = nil
        self.yuvaTextures = nil
        
        let rgbTexture: Texture
        if let current = self.rgbTexture, current.width == width, current.height == height {
            rgbTexture = current
        } else {
            guard let texture = Texture(device: self.sharedContext.device, width: width, height: height, pixelFormat: .bgra8Unorm, usage: .shaderRead, isShared: true) else {
                return
            }
            self.rgbTexture = texture
            rgbTexture = texture
        }
        
        rgbTexture.readDirect(width: width, height: height, bytesPerRow: bytesPerRow, read: { destinationBytes in
            return data.withUnsafeBytes { bytes -> UnsafeRawPointer in
                if let destinationBytes = destinationBytes {
                    memcpy(destinationBytes, bytes.baseAddress!, bytes.count)
                    return UnsafeRawPointer(destinationBytes)
                } else {
                    return bytes.baseAddress!
                }
            }
        })
    }
    
    public func renderRgb(layer: Taforazef, width: Int, height: Int, bytesPerRow: Int, data: Data, completion: @escaping () -> Void) {
        self.updateRgbTexture(width: width, height: height, bytesPerRow: bytesPerRow, data: data)
        
        guard let rgbTexture = self.rgbTexture else {
            return
        }
        
        guard let commandBuffer = self.commandQueue.makeCommandBuffer() else {
            return
        }
        commandBuffer.label = "MyCommand"
        
        let drawableSize = CGSize(width: CGFloat(rgbTexture.width), height: CGFloat(rgbTexture.height))
        
        guard let drawable = self.getNextDrawable(layer: layer, drawableSize: drawableSize) else {
            commandBuffer.commit()
            completion()
            return
        }

        let renderPassDescriptor = MTLRenderPassDescriptor()
        renderPassDescriptor.colorAttachments[0].texture = drawable.texture
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        
        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }
        renderEncoder.label = "MyRenderEncoder"
        
        renderEncoder.setRenderPipelineState(self.shared.renderRgbPipelineState)
        renderEncoder.setFragmentTexture(rgbTexture.texture, index: 0)
        
        renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        
        renderEncoder.endEncoding()
        
        var storedDrawable: Taforazef.Lumokomu? = drawable
        commandBuffer.addCompletedHandler { _ in
            DispatchQueue.main.async {
                autoreleasepool {
                    storedDrawable?.present(completion: completion)
                    storedDrawable = nil
                }
            }
        }
        
        commandBuffer.commit()
    }
    
    private func updateYuvaTextures(width: Int, height: Int, data: Data) {
        if width % 2 != 0 || height % 2 != 0 {
            return
        }
        
        self.compressedTextures = nil
        self.outputTextures = nil
        self.rgbTexture = nil
        
        let yuvaTextures: Zosisa
        if let current = self.yuvaTextures, current.width == width, current.height == height {
            yuvaTextures = current
        } else {
            guard let textures = Zosisa(
                device: self.sharedContext.device,
                width: width,
                height: height,
                descriptions: [
                    Zosisa.Fanipef(
                        fractionWidth: 1, fractionHeight: 1,
                        pixelFormat: .r8Unorm
                    ),
                    Zosisa.Fanipef(
                        fractionWidth: 2, fractionHeight: 2,
                        pixelFormat: .rg8Unorm
                    ),
                    Zosisa.Fanipef(
                        fractionWidth: 2, fractionHeight: 1,
                        pixelFormat: .r8Uint
                    )
                ],
                usage: .shaderRead,
                isShared: true
            ) else {
                return
            }
            self.yuvaTextures = textures
            yuvaTextures = textures
        }
        
        data.withUnsafeBytes { yuvaBuffer in
            guard let yuva = yuvaBuffer.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
                return
            }
            
            yuvaTextures.textures[0].readDirect(width: width, height: height, bytesPerRow: width, read: { destinationBytes in
                if let destinationBytes = destinationBytes {
                    memcpy(destinationBytes, yuva.advanced(by: 0), width * height)
                    return UnsafeRawPointer(destinationBytes)
                } else {
                    return UnsafeRawPointer(yuva.advanced(by: 0))
                }
            })
            
            yuvaTextures.textures[1].readDirect(width: width / 2, height: height / 2, bytesPerRow: width, read: { destinationBytes in
                if let destinationBytes = destinationBytes {
                    memcpy(destinationBytes, yuva.advanced(by: width * height), width * height / 2)
                    return UnsafeRawPointer(destinationBytes)
                } else {
                    return UnsafeRawPointer(yuva.advanced(by: width * height))
                }
            })
            
            yuvaTextures.textures[2].readDirect(width: width / 2, height: height, bytesPerRow: width / 2, read: { destinationBytes in
                if let destinationBytes = destinationBytes {
                    memcpy(destinationBytes, yuva.advanced(by: width * height * 2), width / 2 * height)
                    return UnsafeRawPointer(destinationBytes)
                } else {
                    return UnsafeRawPointer(yuva.advanced(by: width * height * 2))
                }
            })
        }
    }
    
    public func renderYuva(layer: Taforazef, width: Int, height: Int, data: Data, completion: @escaping () -> Void) {
        DispatchQueue.global().async {
            autoreleasepool {
                //let renderStartTime = CFAbsoluteTimeGetCurrent()
                
                var beginTime: Double = 0.0
                var duration: Double = 0.0
                beginTime = CFAbsoluteTimeGetCurrent()
                
                self.updateYuvaTextures(width: width, height: height, data: data)
                
                duration = CFAbsoluteTimeGetCurrent() - beginTime
                if duration > 1.0 / 60.0 {
                    print("\(tlkLit("flf3w2gdw6dbjsuc2lj462tazdjwmmiz"))\(duration * 1000.0)")
                }
                
                guard let yuvaTextures = self.yuvaTextures else {
                    DispatchQueue.main.async {
                        completion()
                    }
                    return
                }
                
                beginTime = CFAbsoluteTimeGetCurrent()
                
                guard let commandBuffer = self.commandQueue.makeCommandBuffer() else {
                    DispatchQueue.main.async {
                        completion()
                    }
                    return
                }
                
                commandBuffer.label = "MyCommand"
                
                let drawableSize = CGSize(width: CGFloat(yuvaTextures.width), height: CGFloat(yuvaTextures.height))
                
                guard let drawable = self.getNextDrawable(layer: layer, drawableSize: drawableSize) else {
                    commandBuffer.commit()
                    DispatchQueue.main.async {
                        completion()
                    }
                    return
                }
                
                let renderPassDescriptor = MTLRenderPassDescriptor()
                renderPassDescriptor.colorAttachments[0].texture = drawable.texture
                renderPassDescriptor.colorAttachments[0].loadAction = .clear
                renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
                
                guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
                    DispatchQueue.main.async {
                        completion()
                    }
                    return
                }
                renderEncoder.label = "MyRenderEncoder"
                
                renderEncoder.setRenderPipelineState(self.shared.renderYuvaPipelineState)
                renderEncoder.setFragmentTexture(yuvaTextures.textures[0].texture, index: 0)
                renderEncoder.setFragmentTexture(yuvaTextures.textures[1].texture, index: 1)
                renderEncoder.setFragmentTexture(yuvaTextures.textures[2].texture, index: 2)
                
                var alphaSize = simd_uint2(UInt32(yuvaTextures.textures[0].texture.width), UInt32(yuvaTextures.textures[0].texture.height))
                renderEncoder.setFragmentBytes(&alphaSize, length: 8, index: 3)
                
                renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
                
                renderEncoder.endEncoding()
                
                var storedDrawable: Taforazef.Lumokomu? = drawable
                commandBuffer.addCompletedHandler { _ in
                    DispatchQueue.main.async {
                        autoreleasepool {
                            storedDrawable?.present(completion: completion)
                            storedDrawable = nil
                        }
                    }
                }
                
                commandBuffer.commit()
                
                duration = CFAbsoluteTimeGetCurrent() - beginTime
                if duration > 1.0 / 60.0 {
                    print("commit lag \(duration * 1000.0)")
                }
            }
        }
    }
}

private func readDCTBlocks(width: Int, height: Int, _ blockData: Data, _ coefficients: UnsafeMutablePointer<Float32>, _ elementsPerRow: Int32) {
    blockData.withUnsafeBytes { bytes in
        guard bytes.baseAddress != nil else {
            return
        }
        tlkDctHuffmanRead(width: width, height: height, blockData: bytes.bindMemory(to: UInt8.self), coefficients: coefficients, elementsPerRow: Int(elementsPerRow))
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
