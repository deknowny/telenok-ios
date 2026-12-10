import Foundation
import TlkReactive

public final class Vafomu {
    public let audioBuffer: Mozonabe?
    public let videoBuffer: Mozonabe?
    
    public init(audioBuffer: Mozonabe?, videoBuffer: Mozonabe?) {
        self.audioBuffer = audioBuffer
        self.videoBuffer = videoBuffer
    }
}
