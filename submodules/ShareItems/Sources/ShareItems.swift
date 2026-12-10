import Foundation
import TlkReactive
import TlkVault
import TlkKernel
import TlkCanvas
import TlkAccountHub
import Pdf
import Zipatela
import AVFoundation
import UIKit
import Sotezideb
import Vomumo
import TlkVideoPreset
import TlkGifVideo

public enum Soveredef {
    case contact(Bosubavu)
}

public enum Kafegofi {
    case text(String)
    case media(Vabedep)
}

public enum Susuro {
    case preparing(Bool)
    case progress(Float)
    case userInteractionRequired(Soveredef)
    case done(Kafegofi)
}

public enum Kumiga {
    case preparing(Bool)
    case progress(Float)
    case userInteractionRequired([Soveredef])
    case done([Kafegofi])
}

private func scalePhotoImage(_ image: UIImage, dimensions: CGSize) -> UIImage? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    let renderer = UIGraphicsImageRenderer(size: dimensions, format: format)
    return renderer.image { _ in
        image.draw(in: CGRect(origin: .zero, size: dimensions))
    }
}

public enum Nubabute {
    case generic
    case fileTooBig(Int64)
}

private func preparedShareItem(postbox: Postbox, network: Network, to peerId: PeerId, value: [String: Any]) -> Ludadet<Susuro, Nubabute> {
    // Telenok: Data under "image" no longer falls through to `.never()` (owner hub 16232). Only key names and types are logged.
    let rawImage = value["image"]
    let rawImageData = rawImage as? Data
    let decodedImage: UIImage? = (rawImage as? UIImage) ?? rawImageData.flatMap { UIImage(data: $0) }
    let imageRoute = tlkShareImageRoute(isImage: rawImage is UIImage, isData: rawImageData != nil, dataDecodesAsImage: decodedImage != nil)
    Logger.shared.log("TlkShare", "prepare keys=\(value.keys.sorted()) image=\(rawImage.map { String(describing: type(of: $0)) } ?? "-") route=\(imageRoute)")
    if case .file = imageRoute, let rawImageData {
        return preparedShareItem(postbox: postbox, network: network, to: peerId, value: ["data": rawImageData, "fileName": "image", "treatAsFile": true])
    }

    if let imageData = value["scaledImageData"] as? Data, let dimensions = value[tlkLit("m66uwg3fq2f72xcyyza6gcdvk4xgxyi6jy")] as? NSValue {
        let diminsionsSize = dimensions.cgSizeValue
        return .single(.preparing(false))
        |> then(
            standaloneUploadedImage(postbox: postbox, network: network, peerId: peerId, text: "", source: .data(imageData), dimensions: Vomigeto(width: Int32(diminsionsSize.width), height: Int32(diminsionsSize.height)))
            |> mapError { _ -> Nubabute in
                return .generic
            }
            |> mapToSignal { event -> Ludadet<Susuro, Nubabute> in
                switch event {
                    case let .progress(value):
                        return .single(.progress(value))
                    case let .result(media):
                        return .single(.done(.media(media)))
                }
            }
        )
    } else if case .photo = imageRoute, let image = decodedImage {
        let nativeImageSize = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        let dimensions = nativeImageSize.fitted(CGSize(width: 1280.0, height: 1280.0))
        if let scaledImage = scalePhotoImage(image, dimensions: dimensions), let imageData = scaledImage.jpegData(compressionQuality: 0.52) {
            return .single(.preparing(false))
            |> then(
                standaloneUploadedImage(postbox: postbox, network: network, peerId: peerId, text: "", source: .data(imageData), dimensions: Vomigeto(width: Int32(dimensions.width), height: Int32(dimensions.height)))
                |> mapError { _ -> Nubabute in
                    return .generic
                }
                |> mapToSignal { event -> Ludadet<Susuro, Nubabute> in
                    switch event {
                        case let .progress(value):
                            return .single(.progress(value))
                        case let .result(media):
                            return .single(.done(.media(media)))
                    }
                }
            )
        } else {
            return .never()
        }
    } else if let asset = value["video"] as? AVURLAsset {
        var flags: Dibavok = [.supportsStreaming]
        let sendAsInstantRoundVideo = value["isRoundMessage"] as? Bool ?? false
        // A round video is cropped to a square on the video-message preset (Kekuve, plan O3.4).
        var editorValues: Kekuve? = nil
        var cropRectValue: CGRect? = nil
        if sendAsInstantRoundVideo {
            flags.insert(.instantRoundVideo)
            
            if let width = value["width"] as? CGFloat, let height = value["height"] as? CGFloat {
                let size = CGSize(width: width, height: height)
                
                var cropRect = CGRect(origin: CGPoint(), size: size)
                if abs(width - height) < CGFloat.ulpOfOne {
                    cropRect = cropRect.insetBy(dx: 13.0, dy: 13.0)
                    cropRect = cropRect.offsetBy(dx: 2.0, dy: 3.0)
                } else {
                    let shortestSide = min(size.width, size.height)
                    cropRect = CGRect(x: (size.width - shortestSide) / 2.0, y: (size.height - shortestSide) / 2.0, width: shortestSide, height: shortestSide)
                }

                cropRectValue = cropRect
                editorValues = plainVideoEditorValues(dimensions: Vomigeto(width: Int32(width), height: Int32(height)), preset: .videoMessage, cropRect: cropRect)
            }
        }
        let finalDuration: Double = CMTimeGetSeconds(asset.duration)
        
        func loadValues(_ avAsset: AVURLAsset) -> Ludadet<AVURLAsset, Nubabute> {
            return Ludadet { subscriber in
                avAsset.loadValuesAsynchronously(forKeys: ["tracks", "duration", "playable"]) {
                    subscriber.putNext(avAsset)
                }
                return EmptyDisposable
            }
        }
        
        func getThumbnail(_ avAsset: AVURLAsset) -> Ludadet<UIImage?, Vudakuf> {
            return Ludadet { subscriber in
                let imageGenerator = AVAssetImageGenerator(asset: asset)
                imageGenerator.appliesPreferredTrackTransform = true
                imageGenerator.maximumSize = CGSize(width: 640, height: 640)
                imageGenerator.generateCGImagesAsynchronously(forTimes: [NSValue(time: CMTime(seconds: 0, preferredTimescale: CMTimeScale(30.0)))]) { _, image, _, _, _ in
                    subscriber.putNext(image.flatMap { UIImage(cgImage: $0) })
                    subscriber.putCompletion()
                }
                return Zelemefa {
                    imageGenerator.cancelAllCGImageGeneration()
                }
            }
            
        }
        
        return .single(.preparing(true))
        |> then(
            loadValues(asset)
            |> mapToSignal { asset -> Ludadet<Susuro, Nubabute> in
                return getThumbnail(asset)
                |> castError(Nubabute.self)
                |> mapToSignal { thumbnail -> Ludadet<Susuro, Nubabute> in
                    let preset: TlkVideoPreset = editorValues != nil ? .videoMessage : .compressedMedium
                    let finalDimensions = preset.outputDimensions(for: orientedVideoTrackSize(asset), cropRect: cropRectValue)
                    let resourceAdjustments = editorValues.flatMap { videoMediaResourceAdjustments(values: $0) }
                    let estimatedSize = preset.estimatedSize(duration: finalDuration, hasAudio: true)
                    
                    let thumbnailData = thumbnail?.jpegData(compressionQuality: 0.6)
                    
                    let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: asset.url.path, adjustments: resourceAdjustments)
                    return standaloneUploadedFile(postbox: postbox, network: network, peerId: peerId, text: "", source: .resource(.standalone(resource: resource)), thumbnailData: thumbnailData, mimeType: "video/mp4", attributes: [.Video(duration: finalDuration, size: Vomigeto(width: Int32(finalDimensions.width), height: Int32(finalDimensions.height)), flags: flags, preloadSize: nil, coverTime: 0.0, videoCodec: nil)], hintFileIsLarge: estimatedSize > 10 * 1024 * 1024)
                    |> mapError { _ -> Nubabute in
                        return .generic
                    }
                    |> mapToSignal { event -> Ludadet<Susuro, Nubabute> in
                        switch event {
                            case let .progress(value):
                                return .single(.progress(value))
                            case let .result(media):
                                return .single(.done(.media(media)))
                        }
                    }
                }
            }
        )
    } else if let data = value["data"] as? Data {
        let fileName = value["fileName"] as? String
        let mimeType = (value["mimeType"] as? String) ?? tlkLit("ctfo5r7n7olmtqqrnpfunpvdxmqpqco6fuv7euy")
        
        var treatAsFile = false
        if let boolValue = value["treatAsFile"] as? Bool, boolValue {
            treatAsFile = true
        }
        
        if !treatAsFile, let image = UIImage(data: data) {
            var isGif = false
            if data.count > 4 {
                data.withUnsafeBytes { buffer -> Void in
                    guard let bytes = buffer.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
                        return
                    }
                    if bytes.advanced(by: 0).pointee == 71 // G
                    && bytes.advanced(by: 1).pointee == 73 // I
                    && bytes.advanced(by: 2).pointee == 70 // F
                    && bytes.advanced(by: 3).pointee == 56 // 8
                    {
                        isGif = true
                    }
                }
            }
            if isGif {
                let convertedData = Ludadet<(Data, CGSize, Double, Bool), Vudakuf> { subscriber in
                    // TlkGifVideo instead of TGGifConverter (plan O3.4).
                    let cancelled = Atomic<Bool>(value: false)
                    Tafomefe.concurrentDefaultQueue().async {
                        let outputUrl = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("\(UUID().uuidString).mp4")
                        if let result = try? TlkGifVideo.convert(data: data, outputURL: outputUrl, isCancelled: { cancelled.with { $0 } }), let convertedData = try? Data(contentsOf: outputUrl) {
                            try? FileManager.default.removeItem(at: outputUrl)
                            subscriber.putNext((convertedData, image.size, result.duration, true))
                        } else {
                            subscriber.putNext((data, image.size, 0, false))
                        }
                        subscriber.putCompletion()
                    }
                    return Zelemefa {
                        let _ = cancelled.swap(true)
                    }
                }
                
                return .single(.preparing(true))
                |> then(
                    convertedData
                    |> castError(Nubabute.self)
                    |> mapToSignal { data, dimensions, duration, converted in
                        var attributes: [Pesogul] = []
                        let mimeType: String
                        if converted {
                            mimeType = "video/mp4"
                            attributes = [.Video(duration: duration, size: Vomigeto(width: Int32(dimensions.width), height: Int32(dimensions.height)), flags: [.supportsStreaming], preloadSize: nil, coverTime: nil, videoCodec: nil), .Animated, .FileName(fileName: "animation.mp4")]
                        } else {
                            mimeType = "animation/gif"
                            attributes = [.ImageSize(size: Vomigeto(width: Int32(dimensions.width), height: Int32(dimensions.height))), .Animated, .FileName(fileName: fileName ?? "animation.gif")]
                        }
                        return standaloneUploadedFile(postbox: postbox, network: network, peerId: peerId, text: "", source: .data(data), mimeType: mimeType, attributes: attributes, hintFileIsLarge: data.count > 10 * 1024 * 1024)
                        |> mapError { _ -> Nubabute in
                            return .generic
                        }
                        |> mapToSignal { event -> Ludadet<Susuro, Nubabute> in
                            switch event {
                                case let .progress(value):
                                    return .single(.progress(value))
                                case let .result(media):
                                    return .single(.done(.media(media)))
                            }
                        }
                    }
                )
            } else {
                let scaledImage = scalePhotoImage(image, dimensions: CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale).fitted(CGSize(width: 1280.0, height: 1280.0)))!
                let imageData = scaledImage.jpegData(compressionQuality: 0.54)!
                return .single(.preparing(false))
                |> then(
                    standaloneUploadedImage(postbox: postbox, network: network, peerId: peerId, text: "", source: .data(imageData), dimensions: Vomigeto(width: Int32(scaledImage.size.width), height: Int32(scaledImage.size.height)))
                    |> mapError { _ -> Nubabute in
                        return .generic
                    }
                    |> mapToSignal { event -> Ludadet<Susuro, Nubabute> in
                        switch event {
                            case let .progress(value):
                                return .single(.progress(value))
                            case let .result(media):
                                return .single(.done(.media(media)))
                        }
                    }
                )
            }
        } else {
            var thumbnailData: Data?
            if mimeType == "application/pdf", let image = generatePdfPreviewImage(data: data, size: CGSize(width: 256.0, height: 256.0)), let jpegData = image.jpegData(compressionQuality: 0.5) {
                thumbnailData = jpegData
            }
            
            let long = data.count > Int32(1.5 * 1024 * 1024)
            return .single(.preparing(long))
            |> then(
                standaloneUploadedFile(postbox: postbox, network: network, peerId: peerId, text: "", source: .data(data), thumbnailData: thumbnailData, mimeType: mimeType, attributes: [.FileName(fileName: fileName ?? "file")], hintFileIsLarge: data.count > 10 * 1024 * 1024)
                |> mapError { _ -> Nubabute in
                    return .generic
                }
                |> mapToSignal { event -> Ludadet<Susuro, Nubabute> in
                    switch event {
                        case let .progress(value):
                            return .single(.progress(value))
                        case let .result(media):
                            return .single(.done(.media(media)))
                    }
                }
            )
        }
    } else if let url = value["audio"] as? URL {
        if let audioData = try? Data(contentsOf: url, options: [.mappedIfSafe]) {
            let fileName = url.lastPathComponent
            let duration = (value["duration"] as? NSNumber)?.doubleValue ?? 0.0
            let isVoice = ((value["isVoice"] as? NSNumber)?.boolValue ?? false)
            let title = value["title"] as? String
            let artist = value["artist"] as? String
            let mimeType = value["mimeType"] as? String ?? "audio/ogg"
            
            var waveform: MemoryBuffer?
            if let waveformData = shareAudioWaveform(url) {
                waveform = MemoryBuffer(data: waveformData)
            }
            
            let long = audioData.count > Int32(1.5 * 1024 * 1024)
            return .single(.preparing(long))
            |> then(
                standaloneUploadedFile(postbox: postbox, network: network, peerId: peerId, text: "", source: .data(audioData), mimeType: mimeType, attributes: [.Audio(isVoice: isVoice, duration: Int(duration), title: title, performer: artist, waveform: waveform?.makeData()), .FileName(fileName: fileName)], hintFileIsLarge: audioData.count > 10 * 1024 * 1024)
                |> mapError { _ -> Nubabute in
                    return .generic
                }
                |> mapToSignal { event -> Ludadet<Susuro, Nubabute> in
                    switch event {
                        case let .progress(value):
                            return .single(.progress(value))
                        case let .result(media):
                            return .single(.done(.media(media)))
                    }
                }
            )
        } else {
            return .never()
        }
    } else if let text = value["text"] as? String {
        return .single(.preparing(false))
        |> then(
            .single(.done(.text(text)))
        )
    } else if let url = value["url"] as? URL {
        if let value = shareLocation(url) {
            let venue: Kituvabiz?
            if let title = value.title {
                venue = Kituvabiz(title: title, address: value.address, provider: value.provider, id: value.venueId, type: value.venueType)
            } else {
                venue = nil
            }
            return .single(.preparing(false))
            |> then(
                .single(.done(.media(.media(.standalone(media: Lidafutev(latitude: value.latitude, longitude: value.longitude, heading: nil, accuracyRadius: nil, venue: venue, liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil))))))
            )
        } else {
            return .single(.preparing(false))
            |> then(
                .single(.done(.text(url.absoluteString)))
            )
        }
    } else if let vcard = value["contact"] as? Data, let contactData = Bosubavu(vcard: vcard) {
        return .single(.userInteractionRequired(.contact(contactData)))
    } else {
        Logger.shared.log("TlkShare", "prepare: no branch for this item")
        return .never()
    }
}

public func preparedShareItems(postbox: Postbox, network: Network, to peerId: PeerId, dataItems: [Ludadet<[String: Any], Vudakuf>]) -> Ludadet<Kumiga, Nubabute> {
    var dataSignals: Ludadet<[String: Any], Nubabute> = .complete()
    for dataItem in dataItems {
        dataSignals = dataSignals
        |> then(
            dataItem
            |> castError(Nubabute.self)
            |> take(1)
        )
    }
    
    let shareItems = dataSignals
    |> map { [$0] }
    |> reduceLeft(value: [[String: Any]](), f: { list, rest in
        return list + rest
    })
    |> mapToSignal { items -> Ludadet<[Susuro], Nubabute> in
        return combineLatest(items.map {
            preparedShareItem(postbox: postbox, network: network, to: peerId, value: $0)
        })
    }
        
    return shareItems
    |> map { items -> Kumiga in
        var result: [Kafegofi] = []
        var progresses: [Float] = []
        for item in items {
            switch item {
            case let .preparing(long):
                return .preparing(long)
            case let .progress(value):
                progresses.append(value)
            case let .userInteractionRequired(value):
                return .userInteractionRequired([value])
            case let .done(content):
                result.append(content)
                progresses.append(1.0)
            }
        }
        if result.count == items.count {
            return .done(result)
        } else {
            let value = progresses.reduce(0.0, +) / Float(progresses.count)
            return .progress(value)
        }
    }
    |> distinctUntilChanged(isEqual: { lhs, rhs in
        if case .preparing = lhs, case .preparing = rhs {
            return true
        } else {
            return false
        }
    })
}

public func sentShareItems(accountPeerId: PeerId, postbox: Postbox, network: Network, stateManager: Titizin, auxiliaryMethods: Mipuvov, to peerIds: [PeerId], threadIds: [PeerId: Int64], requireStars: [PeerId: StarsAmount], items: [Kafegofi], silently: Bool, additionalText: String) -> Ludadet<Float, Void> {
    var messages: [Zitotobe] = []
    var groupingKey: Int64?
    var mediaTypes: (photo: Int, video: Int, music: Int, other: Int) = (0, 0, 0, 0)
    if items.count > 1 {
        for item in items {
            if case let .media(result) = item, case let .media(media) = result {
                if media.media is Pelagif {
                    mediaTypes.photo += 1
                } else if let media = media.media as? Zozomeki {
                    if media.isVideo {
                        mediaTypes.video += 1
                    } else if media.isVoice || media.isAnimated || media.isSticker {
                        mediaTypes = (0, 0, 0, 0)
                        break
                    } else if media.isMusic {
                        mediaTypes.music += 1
                    } else if let fileName = media.fileName?.lowercased(), fileName.hasPrefix(".mp3") || fileName.hasPrefix("m4a") {
                        mediaTypes.music += 1
                    } else {
                        mediaTypes.other += 1
                    }
                } else {
                    mediaTypes = (0, 0, 0, 0)
                    break
                }
            }
        }
    }
    
    if ((mediaTypes.photo + mediaTypes.video) > 1) && (mediaTypes.music == 0 && mediaTypes.other == 0) {
        groupingKey = Int64.random(in: Int64.min ... Int64.max)
    } else if ((mediaTypes.photo + mediaTypes.video) == 0) && ((mediaTypes.music > 1 && mediaTypes.other == 0) || (mediaTypes.music == 0 && mediaTypes.other > 1)) {
        groupingKey = Int64.random(in: Int64.min ... Int64.max)
    }
    
    var mediaMessageCount = 0
    var consumedText = false
    var captionAssigned = false
    for item in items {
        switch item {
        case let .text(text):
            var message = Zitotobe(
                content: .text(text: Zitotobe.Text(
                    string: text,
                    entities: []
                )),
                replyToMessageId: nil
            )
            message.isSilent = silently
            messages.append(message)
        case let .media(media):
            switch media {
            case let .media(reference):
                let captionText: String
                if !captionAssigned {
                    if let file = reference.media as? Zozomeki, file.isInstantVideo {
                        captionText = ""
                    } else {
                        captionText = additionalText
                        captionAssigned = true
                    }
                } else {
                    captionText = ""
                }
                var message = Zitotobe(
                    content: .arbitraryMedia(
                        media: reference,
                        text: Zitotobe.Text(
                            string: captionText,
                            entities: []
                        )
                    ),
                    replyToMessageId: nil
                )
                consumedText = true
                message.isSilent = silently
                message.groupingKey = groupingKey
                messages.append(message)
                mediaMessageCount += 1
            }
            if let _ = groupingKey, mediaMessageCount % 10 == 0 {
                groupingKey = Int64.random(in: Int64.min ... Int64.max)
            }
        }
    }
    
    if !consumedText && !additionalText.isEmpty {
        var message = Zitotobe(
            content: .text(text: Zitotobe.Text(
                string: additionalText,
                entities: []
            )),
            replyToMessageId: nil
        )
        message.isSilent = silently
        messages.append(message)
    }
    
    var peerSignals: Ludadet<Float, Ropulumev> = .single(0.0)
    for peerId in peerIds {
        var peerMessages = messages
        if let amount = requireStars[peerId] {
            var updatedMessages: [Zitotobe] = []
            for message in peerMessages {
                var message = message
                message.sendPaidMessageStars = amount
                updatedMessages.append(message)
            }
            peerMessages = updatedMessages
        }
        peerSignals = peerSignals |> then(standaloneSendEnqueueMessages(
            accountPeerId: accountPeerId,
            postbox: postbox,
            network: network,
            stateManager: stateManager,
            auxiliaryMethods: auxiliaryMethods,
            peerId: peerId,
            threadId: threadIds[peerId],
            messages: peerMessages
        )
        |> mapToSignal { status -> Ludadet<Float, Ropulumev> in
            switch status {
            case let .progress(progress):
                //return .single(progress)
                let _ = progress
                return .complete()
            case .done:
                return .complete()
            }
        })
    }
    return peerSignals
    |> mapError { _ -> Void in
        return Void()
    }
}

/// Display size of a video: the first video track's natural size turned by its transform.
private func orientedVideoTrackSize(_ asset: AVAsset) -> CGSize {
    guard let track = asset.tracks(withMediaType: .video).first else {
        return .zero
    }
    let size = track.naturalSize.applying(track.preferredTransform)
    return CGSize(width: abs(size.width), height: abs(size.height))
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
