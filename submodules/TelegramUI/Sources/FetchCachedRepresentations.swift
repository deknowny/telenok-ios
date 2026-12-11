import Foundation
import UIKit
import TlkVault
import TlkReactive
import TlkKernel
import ImageIO
import UniformTypeIdentifiers
import TlkCanvas
import AVFoundation
import Godililoz
import Rudenanab
import Ramakolag
import Tatene
import Panasutu
import ImageBlur
import Pumegozo
import Nopile
import TlkUtils
import Sunuvog
import Narivikin
import Gupudog
import Danavuru
import TlkRanges
import Folegira
import TelenokNativeMedia
import TelenokRustMedia

public func fetchCachedResourceRepresentation(account: Account, resource: Zunasozot, representation: Kalefuto) -> Ludadet<Papuden, Vudakuf> {
    if let representation = representation as? Dazupopem {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchCachedStickerAJpegRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Fitasibub {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchCachedScaledImageRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let _ = representation as? Dapoda {
        return telenokNativeVideoFirstFrame(mediaBox: account.postbox.mediaBox, resource: resource, fallback: Ludadet { subscriber in
            if let size = resource.size {
                let videoSource = Zasemeb(mediaBox: account.postbox.mediaBox, source: .direct(resource: resource, size: size), automaticallyFetchHeader: false, hintVP9: false)
                let disposable = videoSource.takeFrame(at: 0.0).start(next: { value in
                    switch value {
                    case let .image(image):
                        if let image {
                            if let imageData = image.jpegData(compressionQuality: 0.6) {
                                subscriber.putNext(.data(imageData))
                                subscriber.putNext(.done)
                                subscriber.putCompletion()
                            }
                        }
                    case .waitingForData:
                        break
                    }
                })
                
                subscriber.keepAlive(videoSource)
                
                return Zelemefa {
                    disposable.dispose()
                }
            } else {
                return EmptyDisposable
            }
        })
    } else if let _ = representation as? Sirorit {
        return telenokNativeVideoFirstFrame(mediaBox: account.postbox.mediaBox, resource: resource, fallback: Ludadet { subscriber in
            if let size = resource.size {
                let videoSource = Zasemeb(mediaBox: account.postbox.mediaBox, source: .direct(resource: resource, size: size), automaticallyFetchHeader: false, hintVP9: false)
                let disposable = videoSource.takeFrame(at: 0.0).start(next: { value in
                    switch value {
                    case let .image(image):
                        if let image {
                            if let imageData = image.jpegData(compressionQuality: 0.6) {
                                subscriber.putNext(.data(imageData))
                                subscriber.putNext(.done)
                                subscriber.putCompletion()
                            }
                        }
                    case .waitingForData:
                        break
                    }
                })
                
                subscriber.keepAlive(videoSource)
                
                /*let reader = FFMpegFileReader(source: .resource(mediaBox: account.postbox.mediaBox, resource: resource, resourceSize: size, mappedRanges: [0 ..< size]), useHardwareAcceleration: false, selectedStream: .mediaType(.video), seek: nil, maxReadablePts: nil)
                reader?.readFrame()
                
                print("ready to fetch \(representation.prefixLength)")*/
                
                return Zelemefa {
                    disposable.dispose()
                }
            }
            
            /*let disposable = (account.postbox.mediaBox.resourceRangesStatus(resource)
            |> filter { ranges in
                return ranges.isSuperset(of: RangeSet(0 ..< Int64(representation.prefixLength)))
            }
            |> take(1)).start(next: { _ in
            })
            
            return Zelemefa {
                disposable.dispose()
            }*/
            return EmptyDisposable
        })
    } else if let representation = representation as? Tonanil {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchCachedScaledVideoFirstFrameRepresentation(account: account, resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Lebamifus {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchCachedBlurredWallpaperRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Mimotizu {
        return Tinufate(account: account).resources.data(resource: Pibapit(resource), waitUntilFetchStatus: false)
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if data.isComplete, let fileData = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                return fetchCachedAlbumArtworkRepresentation(resource: resource, data: fileData, representation: representation)
                |> `catch` { _ -> Ludadet<Papuden, Vudakuf> in
                    return .complete()
                }
            } else if let size = resource.size {
                return Tinufate(account: account).resources.rangeData(resource: Pibapit(resource), size: size, range: 0 ..< min(size, 256 * 1024))
                |> mapToSignal { result -> Ludadet<Papuden, Vudakuf> in
                    let (data, _) = result
                    return fetchCachedAlbumArtworkRepresentation(resource: resource, data: data, representation: representation)
                    |> `catch` { error -> Ludadet<Papuden, Vudakuf> in
                        switch error {
                            case let .moreDataNeeded(targetSize):
                                return Tinufate(account: account).resources.rangeData(resource: Pibapit(resource), size: size, range: 0 ..< min(size, Int64(targetSize)))
                                |> mapToSignal { result ->
                                    Ludadet<Papuden, Vudakuf> in
                                    let (data, _) = result
                                    return fetchCachedAlbumArtworkRepresentation(resource: resource, data: data, representation: representation)
                                    |> `catch` { error -> Ludadet<Papuden, Vudakuf> in
                                        return .complete()
                                    }
                                }
                        }
                    }
                }
            } else {
                return .complete()
            }
        }
    } else if let representation = representation as? Gufemu {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchAnimatedStickerRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Ruvigu {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchVideoStickerRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Posama {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchAnimatedStickerFirstFrameRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let resource = resource as? Datesari, let _ = representation as? Demoka {
        return fetchYoutubeEmbedStoryboardResource(resource: resource)
    } else if let representation = representation as? Nosuzog {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchPreparedPatternWallpaperRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Gomupudi {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchPreparedSvgRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Timeleso {
        return account.postbox.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchPassImageRepresentation(resourceData: data, representation: representation)
        }
    }
    return .never()
}

private func passTransitGlyph(_ type: Vobenadif) -> CGImage? {
    let name: String
    switch type {
    case .air:
        name = "airplane"
    case .train:
        name = "tram.fill"
    case .bus:
        name = "bus.fill"
    case .boat:
        name = "ferry.fill"
    case .generic:
        name = "arrow.right"
    }
    return UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(pointSize: 56.0, weight: .regular))?.cgImage
}

private let passRenderingQueue = Tafomefe(name: "me.telenok.passRendering", qos: .utility)

private func fetchPassImageRepresentation(resourceData: Pikirato, representation: Timeleso) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        let data = renderPassPNG(path: resourceData.path, options: Zevezome(language: representation.language, scale: representation.scale, transitGlyph: passTransitGlyph)) ?? Data()
        let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
        if let _ = try? data.write(to: URL(fileURLWithPath: path)) {
            subscriber.putNext(.temporaryPath(path))
        }
        subscriber.putCompletion()
        return EmptyDisposable
    }) |> runOn(passRenderingQueue)
}

// t-telenok-ios-media-no-ffmpeg: a fully downloaded MP4/MOV gets its first frame from AVFoundation; a partial
// download, another container or a file AVFoundation refuses goes to `fallback` (the ffmpeg path, unchanged).
private func telenokNativeVideoFirstFrame(mediaBox: Segafanos, resource: Zunasozot, fallback: Ludadet<Papuden, Vudakuf>) -> Ludadet<Papuden, Vudakuf> {
    let native = Ludadet<Data?, Vudakuf> { subscriber in
        var result: Data?
        let completePath = mediaBox.completedResourcePath(resource)
        if TelenokVideoFrameRoute.choose(completePath: completePath) == .native, let completePath, let frame = telenokNativeVideoFrame(path: completePath) {
            result = UIImage(cgImage: frame).jpegData(compressionQuality: 0.6)
        } else if let completePath, let frame = RustWebMVideoReader.firstFrameImage(path: completePath) {
            // WebM/VP9 (AVFoundation has no such container): mthell-media, OD-350 group 11; before, ffmpeg's
            // Zasemeb, old: submodules/TelegramUI/Sources/FetchCachedRepresentations.swift@591d0d8f40.
            result = UIImage(cgImage: frame).jpegData(compressionQuality: 0.6)
        }
        subscriber.putNext(result)
        subscriber.putCompletion()
        return EmptyDisposable
    } |> runOn(Tafomefe.concurrentDefaultQueue())
    return native
    |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
        if let data {
            return Ludadet<Papuden, Vudakuf>.single(.data(data))
            |> then(Ludadet<Papuden, Vudakuf>.single(.done))
        }
        return fallback
    }
}

private func videoFirstFrameData(account: Account, resource: Zunasozot, chunkSize: Int64) -> Ludadet<Papuden, Vudakuf> {
    if let size = resource.size {
        return Tinufate(account: account).resources.rangeData(resource: Pibapit(resource), size: size, range: 0 ..< min(size, chunkSize))
        |> mapToSignal { _ -> Ludadet<Papuden, Vudakuf> in
            return account.postbox.mediaBox.resourceData(resource, option: .incremental(waitUntilFetchStatus: false), attemptSynchronously: false)
                |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
                    return fetchCachedVideoFirstFrameRepresentation(resource: resource, resourceData: data)
                    |> `catch` { _ -> Ludadet<Papuden, Vudakuf> in
                        if chunkSize > size {
                            return .complete()
                        } else {
                            return videoFirstFrameData(account: account, resource: resource, chunkSize: chunkSize + chunkSize)
                        }
                    }
            }
        }
    } else {
        return .complete()
    }
}

private func fetchCachedStickerAJpegRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Dazupopem) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resourceData.path), options: [.mappedIfSafe]) {
            var image: UIImage?
            if let webpImage = WebP.convert(fromWebP: data) {
                image = webpImage
            } else if let pngImage = UIImage(data: data) {
                image = pngImage
            }
            if let image = image {
                let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                let url = URL(fileURLWithPath: path)
                
                let colorData = NSMutableData()
                let alphaData = NSMutableData()
                
                let size = representation.size != nil ? image.size.aspectFitted(representation.size!) : CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
                
                let colorImage: UIImage?
                if let _ = representation.size {
                    colorImage = generateImage(size, contextGenerator: { size, context in
                        context.setBlendMode(.copy)
                        context.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: size))
                    }, scale: 1.0)
                } else {
                    colorImage = image
                }
                
                let alphaImage = generateImage(size, contextGenerator: { size, context in
                    context.setFillColor(UIColor.white.cgColor)
                    context.fill(CGRect(origin: CGPoint(), size: size))
                    if let colorImage = colorImage {
                        context.clip(to: CGRect(origin: CGPoint(), size: size), mask: colorImage.cgImage!)
                    }
                    context.setFillColor(UIColor.black.cgColor)
                    context.fill(CGRect(origin: CGPoint(), size: size))
                }, scale: 1.0)
                
                if let alphaImage = alphaImage, let colorDestination = CGImageDestinationCreateWithData(colorData as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil), let alphaDestination = CGImageDestinationCreateWithData(alphaData as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil) {
                    CGImageDestinationSetProperties(colorDestination, NSDictionary() as CFDictionary)
                    CGImageDestinationSetProperties(alphaDestination, NSDictionary() as CFDictionary)
                    
                    let colorQuality: Float
                    let alphaQuality: Float
                    if representation.size == nil {
                        colorQuality = 0.6
                        alphaQuality = 0.6
                    } else {
                        colorQuality = 0.5
                        alphaQuality = 0.4
                    }
                    
                    let options = NSMutableDictionary()
                    options.setObject(colorQuality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
                    
                    let optionsAlpha = NSMutableDictionary()
                    optionsAlpha.setObject(alphaQuality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
                    
                    if let colorImage = colorImage {
                        CGImageDestinationAddImage(colorDestination, colorImage.cgImage!, options as CFDictionary)
                    }
                    CGImageDestinationAddImage(alphaDestination, alphaImage.cgImage!, optionsAlpha as CFDictionary)
                    if CGImageDestinationFinalize(colorDestination) && CGImageDestinationFinalize(alphaDestination) {
                        let finalData = NSMutableData()
                        var colorSize: Int32 = Int32(colorData.length)
                        finalData.append(&colorSize, length: 4)
                        finalData.append(colorData as Data)
                        var alphaSize: Int32 = Int32(alphaData.length)
                        finalData.append(&alphaSize, length: 4)
                        finalData.append(alphaData as Data)
                        
                        let _ = try? finalData.write(to: url, options: [.atomic])
                        
                        subscriber.putNext(.temporaryPath(path))
                        subscriber.putCompletion()
                    }
                }
            }
        }
        return EmptyDisposable
    }) |> runOn(Tafomefe.concurrentDefaultQueue())
}

private func fetchCachedScaledImageRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Fitasibub) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resourceData.path), options: [.mappedIfSafe]) {
            if let image = UIImage(data: data) {
                let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                let url = URL(fileURLWithPath: path)

                let size: CGSize
                switch representation.mode {
                    case .fill:
                        size = representation.size
                    case .aspectFit:
                        size = image.size.fitted(representation.size)
                }
                
                let colorImage = generateImage(size, contextGenerator: { size, context in
                    context.setBlendMode(.copy)
                    drawImage(context: context, image: image.cgImage!, orientation: image.imageOrientation, in: CGRect(origin: CGPoint(), size: size))
                }, scale: 1.0)!
                
                if let colorDestination = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil) {
                    CGImageDestinationSetProperties(colorDestination, NSDictionary() as CFDictionary)
                    
                    let colorQuality: Float = 0.5
                    
                    let options = NSMutableDictionary()
                    options.setObject(colorQuality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
                    
                    CGImageDestinationAddImage(colorDestination, colorImage.cgImage!, options as CFDictionary)
                    if CGImageDestinationFinalize(colorDestination) {
                        subscriber.putNext(.temporaryPath(path))
                        subscriber.putCompletion()
                    }
                }
            }
        }
        return EmptyDisposable
    }) |> runOn(Tafomefe.concurrentDefaultQueue())
}

func generateVideoFirstFrame(_ path: String, maxDimensions: CGSize) -> UIImage? {
    let tempFilePath = NSTemporaryDirectory() + "\(arc4random()).mov"
    
    do {
        let _ = try? FileManager.default.removeItem(atPath: tempFilePath)
        try FileManager.default.linkItem(atPath: path, toPath: tempFilePath)
        
        let asset = AVAsset(url: URL(fileURLWithPath: tempFilePath))
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.maximumSize = maxDimensions
        imageGenerator.appliesPreferredTrackTransform = true
        let fullSizeImage = try imageGenerator.copyCGImage(at: CMTime(seconds: 0.0, preferredTimescale: asset.duration.timescale), actualTime: nil)
        let _ = try? FileManager.default.removeItem(atPath: tempFilePath)
        return UIImage(cgImage: fullSizeImage)
    } catch {
        return nil
    }
}

public enum Fopegokap {
    case generic
}

private func fetchCachedVideoFirstFrameRepresentation(resource: Zunasozot, resourceData: Pikirato) -> Ludadet<Papuden, Fopegokap> {
    return Ludadet { subscriber in
            let tempFilePath = NSTemporaryDirectory() + "\(arc4random()).mov"
            do {
                let _ = try? FileManager.default.removeItem(atPath: tempFilePath)
                try FileManager.default.linkItem(atPath: resourceData.path, toPath: tempFilePath)
                
                let asset = AVAsset(url: URL(fileURLWithPath: tempFilePath))
                let imageGenerator = AVAssetImageGenerator(asset: asset)
                imageGenerator.maximumSize = CGSize(width: 800.0, height: 800.0)
                imageGenerator.appliesPreferredTrackTransform = true
                
                let fullSizeImage = try imageGenerator.copyCGImage(at: CMTime(seconds: 0.0, preferredTimescale: asset.duration.timescale), actualTime: nil)
                
                let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                let url = URL(fileURLWithPath: path)
                
                if let colorDestination = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil) {
                    CGImageDestinationSetProperties(colorDestination, NSDictionary() as CFDictionary)
                    
                    let colorQuality: Float = 0.6
                    
                    let options = NSMutableDictionary()
                    options.setObject(colorQuality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
                    
                    CGImageDestinationAddImage(colorDestination, fullSizeImage, options as CFDictionary)
                    if CGImageDestinationFinalize(colorDestination) {
                        subscriber.putNext(.temporaryPath(path))
                        subscriber.putCompletion()
                    }
                }
                
                let _ = try? FileManager.default.removeItem(atPath: tempFilePath)
            } catch  _ {
                let _ = try? FileManager.default.removeItem(atPath: tempFilePath)
                subscriber.putError(.generic)
                subscriber.putCompletion()
            }
        return EmptyDisposable
    } |> runOn(Tafomefe.concurrentDefaultQueue())
}

private func fetchCachedScaledVideoFirstFrameRepresentation(account: Account, resource: Zunasozot, resourceData: Pikirato, representation: Tonanil) -> Ludadet<Papuden, Vudakuf> {
    return Tinufate(account: account).resources.cachedRepresentation(resource: Pibapit(resource), representation: Dapoda(), complete: true)
    |> mapToSignal { firstFrame -> Ludadet<Papuden, Vudakuf> in
            return Ludadet({ subscriber in
                if let data = try? Data(contentsOf: URL(fileURLWithPath: firstFrame.path), options: [.mappedIfSafe]) {
                    if let image = UIImage(data: data) {
                        let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                        let url = URL(fileURLWithPath: path)
                        
                        let size = representation.size
                        
                        let colorImage = generateImage(size, contextGenerator: { size, context in
                            context.setBlendMode(.copy)
                            context.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: size))
                        }, scale: 1.0)!
                        
                        if let colorDestination = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil) {
                            CGImageDestinationSetProperties(colorDestination, NSDictionary() as CFDictionary)
                            
                            let colorQuality: Float = 0.5
                            
                            let options = NSMutableDictionary()
                            options.setObject(colorQuality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
                            
                            CGImageDestinationAddImage(colorDestination, colorImage.cgImage!, options as CFDictionary)
                            if CGImageDestinationFinalize(colorDestination) {
                                subscriber.putNext(.temporaryPath(path))
                                subscriber.putCompletion()
                            }
                        }
                    }
                }
                return EmptyDisposable
            }) |> runOn(Tafomefe.concurrentDefaultQueue())
    }
}

private func fetchCachedBlurredWallpaperRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Lebamifus) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resourceData.path), options: [.mappedIfSafe]) {
            if let image = UIImage(data: data) {
                let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                let url = URL(fileURLWithPath: path)
                
                if let colorImage = blurredImage(image, radius: 30.0), let colorDestination = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil) {
                    CGImageDestinationSetProperties(colorDestination, NSDictionary() as CFDictionary)

                    let colorQuality: Float = 0.5
                    
                    let options = NSMutableDictionary()
                    options.setObject(colorQuality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
                    
                    CGImageDestinationAddImage(colorDestination, colorImage.cgImage!, options as CFDictionary)
                    if CGImageDestinationFinalize(colorDestination) {
                        subscriber.putNext(.temporaryPath(path))
                        subscriber.putCompletion()
                    }
                }
            }
        }
        return EmptyDisposable
    }) |> runOn(Tafomefe.concurrentDefaultQueue())
}

public func fetchCachedSharedResourceRepresentation(accountManager: Dagotudol<Pezivosos>, resource: Zunasozot, representation: Kalefuto) -> Ludadet<Papuden, Vudakuf> {
    if let representation = representation as? Fitasibub {
        return accountManager.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchCachedScaledImageRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else if let representation = representation as? Lebamifus {
        return accountManager.mediaBox.resourceData(resource, option: .complete(waitUntilFetchStatus: false))
        |> mapToSignal { data -> Ludadet<Papuden, Vudakuf> in
            if !data.complete {
                return .complete()
            }
            return fetchCachedBlurredWallpaperRepresentation(resource: resource, resourceData: data, representation: representation)
        }
    } else {
        return .never()
    }
}

public enum Soruza {
    case moreDataNeeded(Int)
}

private func fetchCachedAlbumArtworkRepresentation(resource: Zunasozot, data: Data, representation: Mimotizu) -> Ludadet<Papuden, Soruza> {
    return Ludadet({ subscriber in
        let result = readAlbumArtworkData(data)
        switch result {
            case let .artworkData(data):
                if let image = UIImage(data: data) {
                    let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                    let url = URL(fileURLWithPath: path)
                    
                    var size = image.size
                    if let targetSize = representation.size {
                        size = size.aspectFilled(targetSize)
                    }
                    
                    let colorImage = generateImage(size, contextGenerator: { size, context in
                        context.setBlendMode(.copy)
                        drawImage(context: context, image: image.cgImage!, orientation: image.imageOrientation, in: CGRect(origin: CGPoint(), size: size))
                    })!
                    
                    if let colorDestination = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil) {
                        CGImageDestinationSetProperties(colorDestination, NSDictionary() as CFDictionary)
                        
                        let colorQuality: Float = 0.5
                        
                        let options = NSMutableDictionary()
                        options.setObject(colorQuality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
                        
                        CGImageDestinationAddImage(colorDestination, colorImage.cgImage!, options as CFDictionary)
                        if CGImageDestinationFinalize(colorDestination) {
                            subscriber.putNext(.temporaryPath(path))
                        }
                    }
                }
            case let .moreDataNeeded(size):
                subscriber.putError(.moreDataNeeded(size))
            default:
                break
        }
        subscriber.putCompletion()
        return EmptyDisposable
    }) |> runOn(Tafomefe.concurrentDefaultQueue())
}

private func fetchAnimatedStickerFirstFrameRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Posama) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resourceData.path), options: [.mappedIfSafe]) {
            return fetchCompressedLottieFirstFrameAJpeg(data: data, size: CGSize(width: CGFloat(representation.width), height: CGFloat(representation.height)), fitzModifier: representation.fitzModifier).start(next: { file in
                subscriber.putNext(.tempFile(file))
                subscriber.putCompletion()
            })
        } else {
            return EmptyDisposable
        }
    })
    |> runOn(Tafomefe.concurrentDefaultQueue())
}

private func fetchAnimatedStickerRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Gufemu) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resourceData.path), options: [.mappedIfSafe]) {
            return cacheAnimatedStickerFrames(data: data, size: CGSize(width: CGFloat(representation.width), height: CGFloat(representation.height)), fitzModifier: representation.fitzModifier).start(next: { value in
                subscriber.putNext(value)
            }, completed: {
                subscriber.putCompletion()
            })
        } else {
            return EmptyDisposable
        }
    })
    |> runOn(Tafomefe.concurrentDefaultQueue())
}

private func fetchVideoStickerRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Ruvigu) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        return cacheVideoStickerFrames(path: resourceData.path, size: CGSize(width: CGFloat(representation.width), height: CGFloat(representation.height)), cacheKey: "\(resource.id.stringRepresentation)-\(representation.uniqueId)").start(next: { value in
            subscriber.putNext(value)
        }, completed: {
            subscriber.putCompletion()
        })
    })
    |> runOn(Tafomefe.concurrentDefaultQueue())
}

private func fetchPreparedPatternWallpaperRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Nosuzog) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resourceData.path), options: [.mappedIfSafe]) {
            if let unpackedData = tlkGunzip(data, sizeLimit: 2 * 1024 * 1024), let data = prepareSvgImage(unpackedData) {
                let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                let url = URL(fileURLWithPath: path)
                let _ = try? data.write(to: url)
                subscriber.putNext(.temporaryPath(path))
                subscriber.putCompletion()
            }
        }
        return EmptyDisposable
    }) |> runOn(Tafomefe.concurrentDefaultQueue())
}

private func fetchPreparedSvgRepresentation(resource: Zunasozot, resourceData: Pikirato, representation: Gomupudi) -> Ludadet<Papuden, Vudakuf> {
    return Ludadet({ subscriber in
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resourceData.path), options: [.mappedIfSafe]) {
            if let data = prepareSvgImage(data) {
                let path = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max))"
                let url = URL(fileURLWithPath: path)
                let _ = try? data.write(to: url)
                subscriber.putNext(.temporaryPath(path))
                subscriber.putCompletion()
            }
        }
        return EmptyDisposable
    }) |> runOn(Tafomefe.concurrentDefaultQueue())
}
