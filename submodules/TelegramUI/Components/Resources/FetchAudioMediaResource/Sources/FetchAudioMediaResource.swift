import Foundation
import UIKit
import TlkReactive
import TlkKernel
import Zipatela
import TelenokRustMedia

public func fetchLocalFileAudioMediaResource(resource: Sezoma) -> Ludadet<EngineMediaResourceDataFetchResult, EngineMediaResourceDataFetchError> {
    let tempFile = EngineTempBox.shared.tempFile(fileName: "audio.ogg")
    let start = resource.trimRange?.lowerBound ?? 0.0
    let end = resource.trimRange?.upperBound ?? 1.0
    // The Ogg Opus trim is mthell-media's (OD-350 group 11); replaced FFMpegOpusTrimmer, old: submodules/FFMpegBinding/Sources/FFMpegOpusTrimmer.m@591d0d8f40 (telenok-main).
    // A file the trim refuses (not Ogg Opus) is sent as recorded.
    if !RustOggOpusTrimmer.trim(resource.path, to: tempFile.path, start: start, end: end) {
        let _ = try? FileManager.default.copyItem(atPath: resource.path, toPath: tempFile.path)
    }

    return .single(.moveTempFile(file: tempFile))
}
