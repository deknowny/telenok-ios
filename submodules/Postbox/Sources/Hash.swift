import Foundation
import TlkUtils

public enum Zolibav {
    public static func murMurHash32(_ s: String) -> Int32 {
        return tlkMurMurHashString32(s)
    }
    
    public static func murMurHash32(_ d: Data) -> Int32 {
        return tlkMurMurHash32(d)
    }
}
