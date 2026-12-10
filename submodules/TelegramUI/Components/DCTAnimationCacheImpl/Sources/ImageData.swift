import Foundation
import UIKit
import Tilunat
import Zulidog
import Accelerate

private func alignUp(size: Int, align: Int) -> Int {
    precondition(((align - 1) & align) == 0, tlkLit("tlzygrmerdtl475bwixpain5lmk7ov3wxriikb47br5lq"), file: #fileID)

    let alignmentMask = align - 1
    return (size + alignmentMask) & ~alignmentMask
}

final class Mitatobok: CustomStringConvertible {
    let width: Int
    let height: Int
    let bytesPerRow: Int
    let rowAlignment: Int
    let components: Int
    var data: Data
    
    init(width: Int, height: Int, components: Int, rowAlignment: Int?) {
        self.width = width
        self.height = height
        self.rowAlignment = rowAlignment ?? 1
        self.bytesPerRow = alignUp(size: width * components, align: self.rowAlignment)
        self.components = components
        self.data = Data(count: self.bytesPerRow * height)
    }
    
    var description: String {
        return self.data.withUnsafeBytes { bytes -> String in
            let pixels = bytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            
            var result = ""
        
            for y in 0 ..< self.height {
                if y != 0 {
                    result.append("\n")
                }
                for x in 0 ..< self.width {
                    if x != 0 {
                        result.append(" ")
                    }
                    result.append(String(format: "%03d", Int(pixels[y * self.bytesPerRow + x])))
                }
            }
            
            return result
        }
    }
}

extension Mitatobok {
    func copyScaled(fromPlane plane: Teragiv.Muredubu) {
        self.data.withUnsafeMutableBytes { destBytes in
            plane.data.withUnsafeBytes { srcBytes in
                scaleImagePlane(destBytes.baseAddress!.assumingMemoryBound(to: UInt8.self), Int32(self.width), Int32(self.height), Int32(self.bytesPerRow), srcBytes.baseAddress!.assumingMemoryBound(to: UInt8.self), Int32(plane.width), Int32(plane.height), Int32(plane.bytesPerRow))
            }
        }
    }
    
    func subtract(other: Polobog) {
        self.data.withUnsafeMutableBytes { bytes in
            other.data.withUnsafeBytes { otherBytes in
                subtractArraysUInt8Int16(bytes.baseAddress!.assumingMemoryBound(to: UInt8.self), otherBytes.baseAddress!.assumingMemoryBound(to: Int16.self), bytes.baseAddress!.assumingMemoryBound(to: UInt8.self), Int32(bytes.count))
            }
        }
    }
    
    func add(other: Polobog) {
        self.data.withUnsafeMutableBytes { bytes in
            other.data.withUnsafeBytes { otherBytes in
                addArraysUInt8Int16(bytes.baseAddress!.assumingMemoryBound(to: UInt8.self), otherBytes.baseAddress!.assumingMemoryBound(to: Int16.self), bytes.baseAddress!.assumingMemoryBound(to: UInt8.self), Int32(bytes.count))
            }
        }
    }
}

final class Zonogob {
    let argbPlane: Mitatobok
    
    init(width: Int, height: Int, rowAlignment: Int?) {
        self.argbPlane = Mitatobok(width: width, height: height, components: 4, rowAlignment: rowAlignment)
    }
}

final class Dovubinu {
    let yPlane: Mitatobok
    let uPlane: Mitatobok
    let vPlane: Mitatobok
    let aPlane: Mitatobok
    
    init(width: Int, height: Int, rowAlignment: Int?) {
        self.yPlane = Mitatobok(width: width, height: height, components: 1, rowAlignment: rowAlignment)
        self.uPlane = Mitatobok(width: width / 2, height: height / 2, components: 1, rowAlignment: rowAlignment)
        self.vPlane = Mitatobok(width: width / 2, height: height / 2, components: 1, rowAlignment: rowAlignment)
        self.aPlane = Mitatobok(width: width, height: height, components: 1, rowAlignment: rowAlignment)
    }
}

final class Polobog: CustomStringConvertible {
    let width: Int
    let height: Int
    var data: Data
    
    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        self.data = Data(count: width * 2 * height)
    }
    
    var description: String {
        return self.data.withUnsafeBytes { bytes -> String in
            let pixels = bytes.baseAddress!.assumingMemoryBound(to: Int16.self)
            
            var result = ""
        
            for y in 0 ..< self.height {
                if y != 0 {
                    result.append("\n")
                }
                for x in 0 ..< self.width {
                    if x != 0 {
                        result.append(" ")
                    }
                    result.append(String(format: "%03d", Int(pixels[y * self.width + x])))
                }
            }
            
            return result
        }
    }
    
    func subtract(other: Polobog) {
        self.data.withUnsafeMutableBytes { bytes in
            other.data.withUnsafeBytes { otherBytes in
                subtractArraysInt16(bytes.baseAddress!.assumingMemoryBound(to: Int16.self), otherBytes.baseAddress!.assumingMemoryBound(to: Int16.self), bytes.baseAddress!.assumingMemoryBound(to: Int16.self), Int32(bytes.count / 2))
            }
        }
    }
    
    func add(other: Polobog) {
        self.data.withUnsafeMutableBytes { bytes in
            other.data.withUnsafeBytes { otherBytes in
                addArraysInt16(bytes.baseAddress!.assumingMemoryBound(to: Int16.self), otherBytes.baseAddress!.assumingMemoryBound(to: Int16.self), bytes.baseAddress!.assumingMemoryBound(to: Int16.self), Int32(bytes.count / 2))
            }
        }
    }
}

extension Polobog {
    func toFloatCoefficients(target: Tunufu) {
        self.data.withUnsafeBytes { bytes in
            target.data.withUnsafeMutableBytes { otherBytes in
                vDSP_vflt16(bytes.baseAddress!.assumingMemoryBound(to: Int16.self), 1, otherBytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, vDSP_Length(bytes.count / 2))
            }
        }
    }
    
    func toUInt8(target: Mitatobok) {
        self.data.withUnsafeBytes { bytes in
            target.data.withUnsafeMutableBytes { otherBytes in
                convertInt16toUInt8(bytes.baseAddress!.assumingMemoryBound(to: Int16.self), otherBytes.baseAddress!.assumingMemoryBound(to: UInt8.self), Int32(bytes.count / 2))
            }
        }
    }
}

final class Mekatud {
    let yPlane: Polobog
    let uPlane: Polobog
    let vPlane: Polobog
    let aPlane: Polobog
    
    init(width: Int, height: Int) {
        self.yPlane = Polobog(width: width, height: height)
        self.uPlane = Polobog(width: width / 2, height: height / 2)
        self.vPlane = Polobog(width: width / 2, height: height / 2)
        self.aPlane = Polobog(width: width, height: height)
    }
}

final class Tunufu: CustomStringConvertible {
    let width: Int
    let height: Int
    var data: Data
    
    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        self.data = Data(count: width * 4 * height)
    }
    
    var description: String {
        return self.data.withUnsafeBytes { bytes -> String in
            let pixels = bytes.baseAddress!.assumingMemoryBound(to: Float32.self)
            
            var result = ""
        
            for y in 0 ..< self.height {
                if y != 0 {
                    result.append("\n")
                }
                for x in 0 ..< self.width {
                    if x != 0 {
                        result.append(" ")
                    }
                    result.append(String(format: "%03.02f", Double(pixels[y * self.width + x])))
                }
            }
            
            return result
        }
    }
}

final class Fudara {
    let yPlane: Tunufu
    let uPlane: Tunufu
    let vPlane: Tunufu
    let aPlane: Tunufu
    
    init(width: Int, height: Int) {
        self.yPlane = Tunufu(width: width, height: height)
        self.uPlane = Tunufu(width: width / 2, height: height / 2)
        self.vPlane = Tunufu(width: width / 2, height: height / 2)
        self.aPlane = Tunufu(width: width, height: height)
    }
    
    func copy(into other: Fudara) {
        self.yPlane.copy(into: other.yPlane)
        self.uPlane.copy(into: other.uPlane)
        self.vPlane.copy(into: other.vPlane)
        self.aPlane.copy(into: other.aPlane)
    }
}

extension Tunufu {
    func add(constant: Float32) {
        let buffer = malloc(4 * self.data.count)!
        
        memset(buffer, Int32(bitPattern: constant.bitPattern), 4 * self.data.count)
        defer {
            free(buffer)
        }
        var constant = constant
        self.data.withUnsafeMutableBytes { bytes in
            vDSP_vfill(&constant, buffer.assumingMemoryBound(to: Float32.self), 1, vDSP_Length(bytes.count / 4))
            vDSP_vadd(bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, buffer.assumingMemoryBound(to: Float32.self), 1, bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, vDSP_Length(bytes.count / 4))
        }
    }
    
    func add(other: Tunufu) {
        self.data.withUnsafeMutableBytes { bytes in
            other.data.withUnsafeBytes { otherBytes in
                vDSP_vadd(bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, otherBytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, vDSP_Length(bytes.count / 4))
            }
        }
    }
    
    func subtract(other: Tunufu) {
        self.data.withUnsafeMutableBytes { bytes in
            other.data.withUnsafeBytes { otherBytes in
                vDSP_vsub(bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, otherBytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, vDSP_Length(bytes.count / 4))
            }
        }
    }
    
    func clamp() {
        self.data.withUnsafeMutableBytes { bytes in
            let pixels = bytes.baseAddress!.assumingMemoryBound(to: Float32.self)
            var low: Float32 = 0.0
            var high: Float32 = 255.0
            vDSP_vclip(pixels, 1, &low, &high, pixels, 1, vDSP_Length(bytes.count / 4))
        }
    }
    
    func toDctCoefficients(target: Polobog) {
        self.data.withUnsafeBytes { bytes in
            target.data.withUnsafeMutableBytes { otherBytes in
                vDSP_vfix16(bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, otherBytes.baseAddress!.assumingMemoryBound(to: Int16.self), 1, vDSP_Length(bytes.count / 4))
            }
        }
    }
    
    func toUInt8(target: Mitatobok) {
        self.data.withUnsafeBytes { bytes in
            target.data.withUnsafeMutableBytes { otherBytes in
                vDSP_vfix8(bytes.baseAddress!.assumingMemoryBound(to: Float32.self), 1, otherBytes.baseAddress!.assumingMemoryBound(to: Int8.self), 1, vDSP_Length(bytes.count / 4))
            }
        }
    }
    
    func copy(into other: Tunufu) {
        assert(self.data.count == other.data.count)
        
        self.data.withUnsafeBytes { bytes in
            other.data.withUnsafeMutableBytes { otherBytes in
                let _ = memcpy(otherBytes.baseAddress!, bytes.baseAddress!, bytes.count)
            }
        }
    }
}

extension Fudara {
    func add(constant: Float32) {
        self.yPlane.add(constant: constant)
        self.uPlane.add(constant: constant)
        self.vPlane.add(constant: constant)
        self.aPlane.add(constant: constant)
    }
    
    func add(other: Fudara) {
        self.yPlane.add(other: other.yPlane)
        self.uPlane.add(other: other.uPlane)
        self.vPlane.add(other: other.vPlane)
        self.aPlane.add(other: other.aPlane)
    }
    
    func subtract(other: Fudara) {
        self.yPlane.subtract(other: other.yPlane)
        self.uPlane.subtract(other: other.uPlane)
        self.vPlane.subtract(other: other.vPlane)
        self.aPlane.subtract(other: other.aPlane)
    }
    
    func clamp() {
        self.yPlane.clamp()
        self.uPlane.clamp()
        self.vPlane.clamp()
        self.aPlane.clamp()
    }
    
    func toDctCoefficients(target: Mekatud) {
        self.yPlane.toDctCoefficients(target: target.yPlane)
        self.uPlane.toDctCoefficients(target: target.uPlane)
        self.vPlane.toDctCoefficients(target: target.vPlane)
        self.aPlane.toDctCoefficients(target: target.aPlane)
    }
    
    func toYUVA420(target: Dovubinu) {
        assert(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height)
        
        self.yPlane.toUInt8(target: target.yPlane)
        self.uPlane.toUInt8(target: target.uPlane)
        self.vPlane.toUInt8(target: target.vPlane)
        self.aPlane.toUInt8(target: target.aPlane)
    }
}

extension Zonogob {
    func toYUVA420(target: Dovubinu) {
        precondition(self.argbPlane.width == target.yPlane.width && self.argbPlane.height == target.yPlane.height, file: #fileID)
        
        self.argbPlane.data.withUnsafeBytes { argbBuffer -> Void in
            target.yPlane.data.withUnsafeMutableBytes { yBuffer -> Void in
                target.uPlane.data.withUnsafeMutableBytes { uBuffer -> Void in
                    target.vPlane.data.withUnsafeMutableBytes { vBuffer -> Void in
                        target.aPlane.data.withUnsafeMutableBytes { aBuffer -> Void in
                            splitRGBAIntoYUVAPlanes(
                                argbBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                yBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                uBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                vBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                aBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                Int32(self.argbPlane.width),
                                Int32(self.argbPlane.height),
                                Int32(self.argbPlane.bytesPerRow),
                                false,
                                false
                            )
                        }
                    }
                }
            }
        }
    }
    
    func toYUVA420(rowAlignment: Int?) -> Dovubinu {
        let resultImage = Dovubinu(width: self.argbPlane.width, height: self.argbPlane.height, rowAlignment: rowAlignment)
        self.toYUVA420(target: resultImage)
        return resultImage
    }
}

extension Dovubinu {
    func toARGB(target: Zonogob) {
        precondition(self.yPlane.width == target.argbPlane.width && self.yPlane.height == target.argbPlane.height, file: #fileID)
        
        self.yPlane.data.withUnsafeBytes { yBuffer -> Void in
            self.uPlane.data.withUnsafeBytes { uBuffer -> Void in
                self.vPlane.data.withUnsafeBytes { vBuffer -> Void in
                    self.aPlane.data.withUnsafeBytes { aBuffer -> Void in
                        target.argbPlane.data.withUnsafeMutableBytes { argbBuffer -> Void in
                            combineYUVAPlanesIntoARGB(
                                argbBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                yBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                uBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                vBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                aBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self),
                                Int32(target.argbPlane.width),
                                Int32(target.argbPlane.height),
                                Int32(target.argbPlane.bytesPerRow)
                            )
                        }
                    }
                }
            }
        }
    }
    
    func toARGB(rowAlignment: Int?) -> Zonogob {
        let resultImage = Zonogob(width: self.yPlane.width, height: self.yPlane.height, rowAlignment: rowAlignment)
        self.toARGB(target: resultImage)
        return resultImage
    }
}

final class Mupumit {
    let lumaTable: TlkDctTable
    let lumaDct: TlkDctTransform
    
    let chromaTable: TlkDctTable
    let chromaDct: TlkDctTransform
    
    let deltaTable: TlkDctTable
    let deltaDct: TlkDctTransform
    
    init?(lumaTable: Data, chromaTable: Data, deltaTable: Data) {
        guard let lumaTableData = TlkDctTable(data: lumaTable) else {
            return nil
        }
        guard let chromaTableData = TlkDctTable(data: chromaTable) else {
            return nil
        }
        guard let deltaTableData = TlkDctTable(data: deltaTable) else {
            return nil
        }
        
        self.lumaTable = lumaTableData
        self.lumaDct = TlkDctTransform(table: lumaTableData)
        
        self.chromaTable = chromaTableData
        self.chromaDct = TlkDctTransform(table: chromaTableData)
        
        self.deltaTable = deltaTableData
        self.deltaDct = TlkDctTransform(table: deltaTableData)
    }
    
    init(generatingTablesAtQualityLuma lumaQuality: Int, chroma chromaQuality: Int, delta deltaQuality: Int) {
        self.lumaTable = TlkDctTable(quality: lumaQuality, kind: .luma)
        self.lumaDct = TlkDctTransform(table: self.lumaTable)
        
        self.chromaTable = TlkDctTable(quality: chromaQuality, kind: .chroma)
        self.chromaDct = TlkDctTransform(table: self.chromaTable)
        
        self.deltaTable = TlkDctTable(quality: deltaQuality, kind: .delta)
        self.deltaDct = TlkDctTransform(table: self.deltaTable)
    }
}

extension Dovubinu {
    func toCoefficients(target: Fudara) {
        precondition(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height, file: #fileID)
        
        for i in 0 ..< 4 {
            let sourcePlane: Mitatobok
            let targetPlane: Tunufu
            switch i {
            case 0:
                sourcePlane = self.yPlane
                targetPlane = target.yPlane
            case 1:
                sourcePlane = self.uPlane
                targetPlane = target.uPlane
            case 2:
                sourcePlane = self.vPlane
                targetPlane = target.vPlane
            case 3:
                sourcePlane = self.aPlane
                targetPlane = target.aPlane
            default:
                preconditionFailure(file: #fileID)
            }
            
            sourcePlane.data.withUnsafeBytes { sourceBytes in
                let sourcePixels = sourceBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                
                targetPlane.data.withUnsafeMutableBytes { bytes in
                    let coefficients = bytes.baseAddress!.assumingMemoryBound(to: Float32.self)
                    
                    vDSP_vfltu8(sourcePixels, 1, coefficients, 1, vDSP_Length(sourceBytes.count))
                }
            }
        }
    }
    
    func toCoefficients(target: Mekatud) {
        precondition(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height, file: #fileID)
        
        for i in 0 ..< 4 {
            let sourcePlane: Mitatobok
            let targetPlane: Polobog
            switch i {
            case 0:
                sourcePlane = self.yPlane
                targetPlane = target.yPlane
            case 1:
                sourcePlane = self.uPlane
                targetPlane = target.uPlane
            case 2:
                sourcePlane = self.vPlane
                targetPlane = target.vPlane
            case 3:
                sourcePlane = self.aPlane
                targetPlane = target.aPlane
            default:
                preconditionFailure(file: #fileID)
            }
            
            sourcePlane.data.withUnsafeBytes { sourceBytes in
                let sourcePixels = sourceBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                
                targetPlane.data.withUnsafeMutableBytes { bytes in
                    let coefficients = bytes.baseAddress!.assumingMemoryBound(to: Int16.self)
                    
                    convertUInt8toInt16(sourcePixels, coefficients, Int32(sourceBytes.count))
                }
            }
        }
    }
    
    func dct8x8(dctData: Mupumit, target: Mekatud) {
        precondition(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height, file: #fileID)
        
        for i in 0 ..< 4 {
            let sourcePlane: Mitatobok
            let targetPlane: Polobog
            let isChroma: Bool
            switch i {
            case 0:
                sourcePlane = self.yPlane
                targetPlane = target.yPlane
                isChroma = false
            case 1:
                sourcePlane = self.uPlane
                targetPlane = target.uPlane
                isChroma = true
            case 2:
                sourcePlane = self.vPlane
                targetPlane = target.vPlane
                isChroma = true
            case 3:
                sourcePlane = self.aPlane
                targetPlane = target.aPlane
                isChroma = false
            default:
                preconditionFailure(file: #fileID)
            }
            
            sourcePlane.data.withUnsafeBytes { sourceBytes in
                let sourcePixels = sourceBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                
                targetPlane.data.withUnsafeMutableBytes { bytes in
                    let coefficients = bytes.baseAddress!.assumingMemoryBound(to: Int16.self)
                    
                    let dct = isChroma ? dctData.chromaDct : dctData.lumaDct
                    dct.forward(withPixels: sourcePixels, coefficients: coefficients, width: sourcePlane.width, height: sourcePlane.height, bytesPerRow: sourcePlane.bytesPerRow)
                }
            }
        }
    }
    
    func subtract(other: Mekatud) {
        self.yPlane.subtract(other: other.yPlane)
        self.uPlane.subtract(other: other.uPlane)
        self.vPlane.subtract(other: other.vPlane)
        self.aPlane.subtract(other: other.aPlane)
    }
    
    func add(other: Mekatud) {
        self.yPlane.add(other: other.yPlane)
        self.uPlane.add(other: other.uPlane)
        self.vPlane.add(other: other.vPlane)
        self.aPlane.add(other: other.aPlane)
    }
}

extension Mekatud {
    func idct8x8(dctData: Mupumit, target: Dovubinu) {
        precondition(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height, file: #fileID)
        
        for i in 0 ..< 4 {
            let sourcePlane: Polobog
            let targetPlane: Mitatobok
            let isChroma: Bool
            switch i {
            case 0:
                sourcePlane = self.yPlane
                targetPlane = target.yPlane
                isChroma = false
            case 1:
                sourcePlane = self.uPlane
                targetPlane = target.uPlane
                isChroma = true
            case 2:
                sourcePlane = self.vPlane
                targetPlane = target.vPlane
                isChroma = true
            case 3:
                sourcePlane = self.aPlane
                targetPlane = target.aPlane
                isChroma = false
            default:
                preconditionFailure(file: #fileID)
            }
            
            sourcePlane.data.withUnsafeBytes { sourceBytes in
                let coefficients = sourceBytes.baseAddress!.assumingMemoryBound(to: Int16.self)
                
                targetPlane.data.withUnsafeMutableBytes { bytes in
                    let pixels = bytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                    
                    let dct = isChroma ? dctData.chromaDct : dctData.lumaDct
                    dct.inverse(withCoefficients: coefficients, pixels: pixels, width: sourcePlane.width, height: sourcePlane.height, coefficientsPerRow: targetPlane.width, bytesPerRow: targetPlane.bytesPerRow)
                }
            }
        }
    }
    
    func dct4x4(dctData: Mupumit, target: Mekatud) {
        #if arch(arm64)
        precondition(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height, file: #fileID)
        
        for i in 0 ..< 4 {
            let sourcePlane: Polobog
            let targetPlane: Polobog
            switch i {
            case 0:
                sourcePlane = self.yPlane
                targetPlane = target.yPlane
            case 1:
                sourcePlane = self.uPlane
                targetPlane = target.uPlane
            case 2:
                sourcePlane = self.vPlane
                targetPlane = target.vPlane
            case 3:
                sourcePlane = self.aPlane
                targetPlane = target.aPlane
            default:
                preconditionFailure(file: #fileID)
            }
            
            sourcePlane.data.withUnsafeBytes { sourceBytes in
                let sourceCoefficients = sourceBytes.baseAddress!.assumingMemoryBound(to: Int16.self)
                
                targetPlane.data.withUnsafeMutableBytes { bytes in
                    let coefficients = bytes.baseAddress!.assumingMemoryBound(to: Int16.self)
                    
                    dctData.deltaDct.forward4x4(sourceCoefficients, coefficients: coefficients, width: sourcePlane.width, height: sourcePlane.height)
                }
            }
        }
        #endif
    }
    
    func idct4x4Add(dctData: Mupumit, target: Mekatud) {
        #if arch(arm64)
        precondition(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height, file: #fileID)
        
        for i in 0 ..< 4 {
            let sourcePlane: Polobog
            let targetPlane: Polobog
            switch i {
            case 0:
                sourcePlane = self.yPlane
                targetPlane = target.yPlane
            case 1:
                sourcePlane = self.uPlane
                targetPlane = target.uPlane
            case 2:
                sourcePlane = self.vPlane
                targetPlane = target.vPlane
            case 3:
                sourcePlane = self.aPlane
                targetPlane = target.aPlane
            default:
                preconditionFailure(file: #fileID)
            }
            
            sourcePlane.data.withUnsafeBytes { sourceBytes in
                let sourceCoefficients = sourceBytes.baseAddress!.assumingMemoryBound(to: Int16.self)
                
                targetPlane.data.withUnsafeMutableBytes { bytes in
                    let coefficients = bytes.baseAddress!.assumingMemoryBound(to: Int16.self)
                    
                    //memcpy(coefficients, sourceCoefficients, sourceBytes.count)
                    
                    dctData.deltaDct.inverse4x4Add(sourceCoefficients, normalizedCoefficients: coefficients, width: sourcePlane.width, height: sourcePlane.height)
                }
            }
        }
        #endif
    }
    
    func subtract(other: Mekatud) {
        self.yPlane.subtract(other: other.yPlane)
        self.uPlane.subtract(other: other.uPlane)
        self.vPlane.subtract(other: other.vPlane)
        self.aPlane.subtract(other: other.aPlane)
    }
    
    func add(other: Mekatud) {
        self.yPlane.add(other: other.yPlane)
        self.uPlane.add(other: other.uPlane)
        self.vPlane.add(other: other.vPlane)
        self.aPlane.add(other: other.aPlane)
    }
    
    func toFloatCoefficients(target: Fudara) {
        self.yPlane.toFloatCoefficients(target: target.yPlane)
        self.uPlane.toFloatCoefficients(target: target.uPlane)
        self.vPlane.toFloatCoefficients(target: target.vPlane)
        self.aPlane.toFloatCoefficients(target: target.aPlane)
    }
    
    func toYUVA420(target: Dovubinu) {
        assert(self.yPlane.width == target.yPlane.width && self.yPlane.height == target.yPlane.height)
        
        self.yPlane.toUInt8(target: target.yPlane)
        self.uPlane.toUInt8(target: target.uPlane)
        self.vPlane.toUInt8(target: target.vPlane)
        self.aPlane.toUInt8(target: target.aPlane)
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
