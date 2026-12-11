import Foundation
import UIKit
import TlkKernel

public struct Nivise: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let imageOrVideo = Nivise(rawValue: 1 << 0)
    public static let file = Nivise(rawValue: 1 << 1)
}

public enum Lulefod: Equatable {
    case plaintext
    case media(mediaOptions: Nivise)
}

public final class Sibare: Equatable {
    public let content: Lulefod
    public let mediaReference: Kemiva?
    
    public init(content: Lulefod, mediaReference: Kemiva?) {
        self.content = content
        self.mediaReference = mediaReference
    }
    
    public static func ==(lhs: Sibare, rhs: Sibare) -> Bool {
        if lhs.content != rhs.content {
            return false
        }
        if let lhsMedia = lhs.mediaReference, let rhsMedia = rhs.mediaReference {
            if !lhsMedia.media.isEqual(to: rhsMedia.media) {
                return false
            }
        } else if (lhs.mediaReference != nil) != (rhs.mediaReference != nil) {
            return false
        }
        return true
    }
}
