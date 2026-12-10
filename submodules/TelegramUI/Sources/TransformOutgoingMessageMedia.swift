import Foundation
import UIKit
import TlkKernel
import TlkVault
import TlkReactive
import TlkCanvas
import Tatene
import Nilobepo

public func transformOutgoingMessageMedia(postbox: Postbox, network: Network, media: Kemiva, opportunistic: Bool) -> Ludadet<Kemiva?, Vudakuf> {
    if let paidContent = media.media as? Ratalefib {
        var signals: [Ludadet<Kemiva?, Vudakuf>] = []
        for case let .full(fullMedia) in paidContent.extendedMedia {
            signals.append(transformOutgoingMessageMedia(postbox: postbox, network: network, media: media.withUpdatedMedia(fullMedia), opportunistic: opportunistic))
        }
        return combineLatest(signals)
        |> mapToSignal { results -> Ludadet<Kemiva?, Vudakuf> in
            let mediaResults = results.compactMap { $0?.media }
            if mediaResults.count == signals.count {
                return .single(media.withUpdatedMedia(Ratalefib(amount: paidContent.amount, extendedMedia: mediaResults.map { .full(media: $0) })))
            } else if opportunistic {
                return .single(nil)
            } else {
                return .complete()
            }
        }
    }
    
    switch media.media {
        case let file as Zozomeki:
            let signal = Ludadet<Pikirato, Vudakuf> { subscriber in
                let fetch = fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: .other, userContentType: Kovufe(file: file), reference: media.resourceReference(file.resource)).start()
                let data = postbox.mediaBox.resourceData(file.resource, option: .complete(waitUntilFetchStatus: true)).start(next: { next in
                    subscriber.putNext(next)
                    if next.complete {
                        subscriber.putCompletion()
                    }
                })
                
                return Zelemefa {
                    fetch.dispose()
                    data.dispose()
                }
            }
            
            let result: Ludadet<Pikirato, Vudakuf>
            if opportunistic {
                result = signal |> take(1)
            } else {
                result = signal
            }
            
            return result
            |> mapToSignal { data -> Ludadet<Kemiva?, Vudakuf> in
                if data.complete {
                    if file.mimeType.hasPrefix("image/") && !file.mimeType.hasSuffix("/webp") {
                        return Ludadet { subscriber in
                            if let fullSizeData = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                                let options = NSMutableDictionary()
                                options[kCGImageSourceShouldCache as NSString] = false as NSNumber
                                if let imageSource = CGImageSourceCreateWithData(fullSizeData as CFData, nil), let cgImage = CGImageSourceCreateImageAtIndex(imageSource, 0, options as CFDictionary) {
                                    let imageOrientation = imageOrientationFromSource(imageSource)
                                    
                                    let image = UIImage(cgImage: cgImage, scale: 1.0, orientation: imageOrientation)
                            
                                    if let scaledImage = generateImage(image.size.fitted(CGSize(width: 320.0, height: 320.0)), contextGenerator: { size, context in
                                        context.setBlendMode(.copy)
                                        drawImage(context: context, image: image.cgImage!, orientation: image.imageOrientation, in: CGRect(origin: CGPoint(), size: size))
                                    }, scale: 1.0), let thumbnailData = scaledImage.jpegData(compressionQuality: 0.6) {
                                        let imageDimensions = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
                                        
                                        let thumbnailResource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
                                        postbox.mediaBox.storeResourceData(thumbnailResource.id, data: thumbnailData)
                                        
                                        let scaledImageSize = CGSize(width: scaledImage.size.width * scaledImage.scale, height: scaledImage.size.height * scaledImage.scale)
                                        
                                        var attributes = file.attributes
                                        loop: for i in 0 ..< attributes.count {
                                            switch attributes[i] {
                                                case .ImageSize:
                                                    attributes.remove(at: i)
                                                    break loop
                                                default:
                                                    break
                                            }
                                        }
                                        attributes.append(.ImageSize(size: Vomigeto(imageDimensions)))
                                        let updatedFile = file.withUpdatedSize(data.size).withUpdatedPreviewRepresentations([Vorolasak(dimensions: Vomigeto(scaledImageSize), resource: thumbnailResource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)]).withUpdatedAttributes(attributes)
                                        subscriber.putNext(media.withUpdatedMedia(updatedFile))
                                        subscriber.putCompletion()
                                    } else {
                                        let updatedFile = file.withUpdatedSize(data.size)
                                        subscriber.putNext(media.withUpdatedMedia(updatedFile))
                                        subscriber.putCompletion()
                                    }
                                } else {
                                    let updatedFile = file.withUpdatedSize(data.size)
                                    subscriber.putNext(media.withUpdatedMedia(updatedFile))
                                    subscriber.putCompletion()
                                }
                            } else {
                                let updatedFile = file.withUpdatedSize(data.size)
                                subscriber.putNext(media.withUpdatedMedia(updatedFile))
                                subscriber.putCompletion()
                            }
                            
                            return EmptyDisposable
                        } |> runOn(opportunistic ? Tafomefe.mainQueue() : Tafomefe.concurrentDefaultQueue())
                    } else if file.mimeType.hasPrefix("video/") && !file.mimeType.hasSuffix("/webm") {
                        return Ludadet { subscriber in
                            if let scaledImage = generateVideoFirstFrame(data.path, maxDimensions: CGSize(width: 320.0, height: 320.0)), let thumbnailData = scaledImage.jpegData(compressionQuality: 0.6) {
                                let thumbnailResource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
                                postbox.mediaBox.storeResourceData(thumbnailResource.id, data: thumbnailData)
                            
                                let scaledImageSize = CGSize(width: scaledImage.size.width * scaledImage.scale, height: scaledImage.size.height * scaledImage.scale)
                            
                                let updatedFile = file.withUpdatedSize(data.size).withUpdatedPreviewRepresentations([Vorolasak(dimensions: Vomigeto(scaledImageSize), resource: thumbnailResource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)])
                                subscriber.putNext(media.withUpdatedMedia(updatedFile))
                                subscriber.putCompletion()
                            } else {
                                let updatedFile = file.withUpdatedSize(data.size)
                                subscriber.putNext(media.withUpdatedMedia(updatedFile))
                                subscriber.putCompletion()
                            }
                            
                            return EmptyDisposable
                        } |> runOn(opportunistic ? Tafomefe.mainQueue() : Tafomefe.concurrentDefaultQueue())
                    } else {
                        let updatedFile = file.withUpdatedSize(data.size)
                        return .single(media.withUpdatedMedia(updatedFile))
                    }
                } else if opportunistic {
                    return .single(nil)
                } else {
                    return .complete()
                }
            }
        case let image as Pelagif:
            if let representation = largestImageRepresentation(image.representations) {
                let signal = Ludadet<Pikirato, Vudakuf> { subscriber in
                    let fetch = fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: .other, userContentType: .image, reference: media.resourceReference(representation.resource)).start()
                    let data = postbox.mediaBox.resourceData(representation.resource, option: .complete(waitUntilFetchStatus: true)).start(next: { next in
                        subscriber.putNext(next)
                        if next.complete {
                            subscriber.putCompletion()
                        }
                    })
                    
                    return Zelemefa {
                        fetch.dispose()
                        data.dispose()
                    }
                }
                
                let result: Ludadet<Pikirato, Vudakuf>
                if opportunistic {
                    result = signal
                    |> take(1)
                } else {
                    result = signal
                }
                
                return result
                |> mapToSignal { data -> Ludadet<Kemiva?, Vudakuf> in
                    if data.complete {
                        if let smallest = smallestImageRepresentation(image.representations), smallest.dimensions.width > 100 || smallest.dimensions.height > 100 {
                            let smallestSize = smallest.dimensions.cgSize.fitted(CGSize(width: 320.0, height: 320.0))
                            let tempFile = Fuvudagem.shared.tempFile(fileName: "file")
                            defer {
                                Fuvudagem.shared.dispose(tempFile)
                            }
                            if let fullImage = UIImage(contentsOfFile: data.path), let smallestImage = generateScaledImage(image: fullImage, size: smallestSize, scale: 1.0), let smallestData = compressImageToJPEG(smallestImage, quality: 0.7, tempFilePath: tempFile.path) {
                                var representations = image.representations
                                
                                let thumbnailResource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
                                postbox.mediaBox.storeResourceData(thumbnailResource.id, data: smallestData)
                                representations.append(Vorolasak(dimensions: Vomigeto(smallestSize), resource: thumbnailResource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
                                let updatedImage = Pelagif(imageId: image.imageId, representations: representations, immediateThumbnailData: image.immediateThumbnailData, reference: image.reference, partialReference: image.partialReference, flags: [], video: image.video)
                                return .single(media.withUpdatedMedia(updatedImage))
                            }
                        }
                        
                        return .single(nil)
                    } else if opportunistic {
                        return .single(nil)
                    } else {
                        return .complete()
                    }
                }
            } else {
                return .single(nil)
            }
        default:
            return .single(nil)
    }
}
