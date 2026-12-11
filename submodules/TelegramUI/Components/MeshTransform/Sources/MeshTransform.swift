import Foundation
import UIKit

private let transformClass: NSObject? = {
    let name = ("CAMutable" as NSString).appendingFormat("MeshTransform")
    if let cls = NSClassFromString(name as String) as AnyObject as? NSObject {
        return cls
    }
    return nil
}()

private let immutableTransformClass: NSObject? = {
    let name = ("CA" as NSString).appendingFormat("MeshTransform")
    if let cls = NSClassFromString(name as String) as AnyObject as? NSObject {
        return cls
    }
    return nil
}()

@inline(__always)
private func getMethod<T>(object: NSObject, selector: String) -> T? {
    guard let method = object.method(for: NSSelectorFromString(selector)) else {
        return nil
    }
    return unsafeBitCast(method, to: T.self)
}

private var cachedTransformCreateCustomMethod: (@convention(c) (AnyObject, Selector, _ vertexCount: UInt, _ vertices: UnsafeMutableRawPointer, _ faceCount: UInt, _ faces: UnsafeMutableRawPointer, _ depthNormalization: NSString) -> NSObject?, Selector)?
private func invokeTransformCreateCustomMethod(vertexCount: UInt, vertices: UnsafeMutableRawPointer, faceCount: UInt, faces: UnsafeMutableRawPointer, depthNormalization: String) -> NSObject? {
    guard let transformClass = transformClass else {
        return nil
    }
    if let cachedTransformCreateCustomMethod {
        return cachedTransformCreateCustomMethod.0(transformClass, cachedTransformCreateCustomMethod.1, vertexCount, vertices, faceCount, faces, depthNormalization as NSString)
    } else {
        let selectorName = ("meshTransf" as NSString).appending(tlkLit("yvczpk2hyvzne2btg4u22huxxg77ozvrsewrs2dpzmpxxx4obygqklccjyj3peui4ibx25svnkwg2pbd2boggaqd53vkojo3ouusm"))
        
        let method: (@convention(c) (AnyObject, Selector, _ vertexCount: UInt, _ vertices: UnsafeMutableRawPointer, _ faceCount: UInt, _ faces: UnsafeMutableRawPointer, _ depthNormalization: NSString) -> NSObject?)? = getMethod(object: transformClass, selector: selectorName)
        if let method {
            let selector = NSSelectorFromString(selectorName)
            cachedTransformCreateCustomMethod = (method, selector)
            return method(transformClass, selector, vertexCount, vertices, faceCount, faces, depthNormalization as NSString)
        } else {
            return nil
        }
    }
}

private var cachedTransformSetSubdivisionStepsMethod: (@convention(c) (AnyObject, Selector, Int) -> Void, Selector)?
private func invokeTransformSetSubdivisionStepsMethod(object: NSObject, value: Int) {
    if let cachedTransformSetSubdivisionStepsMethod {
        return cachedTransformSetSubdivisionStepsMethod.0(object, cachedTransformSetSubdivisionStepsMethod.1, value)
    } else {
        let method: (@convention(c) (AnyObject, Selector, Int) -> Void)? = getMethod(object: object, selector: tlkLit("ftpkwwwcwdbatwmt2xh5eykattnhojid"))
        if let method {
            let selector = NSSelectorFromString(tlkLit("ftpkwwwcwdbatwmt2xh5eykattnhojid"))
            cachedTransformSetSubdivisionStepsMethod = (method, selector)
            method(object, selector, value)
        }
    }
}

public final class MeshTransform {
    public typealias Value = NSObject
    
    // The layouts below are what CAMutableMeshTransform reads through the raw pointers in makeValue():
    // a point is three CGFloats, a vertex is a CGPoint then a point, a face is four UInt32 indices then four Floats.
    // Swift lays these homogeneous stored properties out exactly as the C structs did (the old MeshTransformApi header,
    // submodules/TelegramUI/Components/MeshTransform/MeshTransformApi@e1544f03f7 telenok-main).
    public struct Point3D {
        public var x: CGFloat
        public var y: CGFloat
        public var z: CGFloat

        public init(x: CGFloat, y: CGFloat, z: CGFloat) {
            self.x = x
            self.y = y
            self.z = z
        }
    }

    public struct Vertex {
        public var from: CGPoint
        public var to: Point3D

        public init(from: CGPoint, to: Point3D) {
            self.from = from
            self.to = to
        }
    }

    public struct Face {
        public var indices: (UInt32, UInt32, UInt32, UInt32)
        public var w: (Float, Float, Float, Float)

        public init(indices: (UInt32, UInt32, UInt32, UInt32), w: (Float, Float, Float, Float)) {
            self.indices = indices
            self.w = w
        }
    }
    
    private var vertices: ContiguousArray<Vertex> = []
    private var faces: ContiguousArray<Face> = []
    
    public init() {
    }
    
    public func add(_ vertex: Vertex) {
        self.vertices.append(vertex)
    }
    
    public func add(_ face: Face) {
        self.faces.append(face)
    }
    
    public consuming func makeValue() -> Value? {
        let result = self.vertices.withUnsafeMutableBufferPointer { vertices -> NSObject? in
            return self.faces.withUnsafeMutableBufferPointer { faces -> NSObject? in
                return invokeTransformCreateCustomMethod(
                    vertexCount: UInt(vertices.count),
                    vertices: UnsafeMutableRawPointer(vertices.baseAddress!),
                    faceCount: UInt(faces.count),
                    faces: UnsafeMutableRawPointer(faces.baseAddress!),
                    depthNormalization: "none"
                )
            }
        }
        if let result {
            invokeTransformSetSubdivisionStepsMethod(object: result, value: 0)
        }
        
        return result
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
