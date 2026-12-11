import Foundation
import TlkKernel
import TlkVault
import Ramakolag
import Nurakif
import Taroneku
import Zipatela
import Panasutu
import Dafomabof
import Nopile
import AppBundle
import TlkReactive
import Dipati
import Vomumo
import FetchAudioMediaResource
import TlkCanvas
import UIKit

private func videoPipelineSettings(transaction: Transaction) -> (useStreamingStoryVideoWriter: Bool, useStreamingChatVideoWriter: Bool) {
    let appConfig = currentAppConfiguration(transaction: transaction)
    var useStreamingStoryVideoWriter = true
    var useStreamingChatVideoWriter = true
    if let data = appConfig.data {
        if let _ = data[tlkLit("jlwawunfjm4wne5uacycbvp37lfui4lz5tslisrwmkq5km2xks3o4gnyioaiefiudz6afq4i3l3vxofdi4")] {
            useStreamingStoryVideoWriter = false
        }
        if let _ = data[tlkLit("s6hxzqjifjgompms5gcl7sfckg5fiyejvfydgohcoeph2az2vfu3uf44amnc5eah6lkemc6ek47kngmn")] {
            useStreamingChatVideoWriter = false
        }
    }
    return (useStreamingStoryVideoWriter, useStreamingChatVideoWriter)
}

public func makeTelegramAccountAuxiliaryMethods(uploadInBackground: ((Postbox, Zunasozot) -> Ludadet<String?, Vudakuf>)?) -> Mipuvov {
    return Mipuvov(fetchResource: { postbox, resource, ranges, _ in
        if let resource = resource as? Zenifonil {
            return postbox.transaction { transaction -> (useStreamingStoryVideoWriter: Bool, useStreamingChatVideoWriter: Bool) in
                return videoPipelineSettings(transaction: transaction)
            }
            |> castError(Lupumige.self)
            |> mapToSignal { settings -> Ludadet<Zukalobo, Lupumige> in
                return fetchVideoLibraryMediaResource(postbox: postbox, resource: resource, useStreamingStoryVideoWriter: settings.useStreamingStoryVideoWriter, useStreamingChatVideoWriter: settings.useStreamingChatVideoWriter)
            }
        } else if let resource = resource as? Lebunu {
            return postbox.transaction { transaction -> (useStreamingStoryVideoWriter: Bool, useStreamingChatVideoWriter: Bool) in
                return videoPipelineSettings(transaction: transaction)
            }
            |> castError(Lupumige.self)
            |> mapToSignal { settings -> Ludadet<Zukalobo, Lupumige> in
                return fetchLocalFileVideoMediaResource(postbox: postbox, resource: resource, useStreamingStoryVideoWriter: settings.useStreamingStoryVideoWriter, useStreamingChatVideoWriter: settings.useStreamingChatVideoWriter)
            }
        } else if let resource = resource as? Sezoma {
            return fetchLocalFileAudioMediaResource(resource: resource)
        } else if let resource = resource as? Tazugo {
            return fetchLocalFileGifMediaResource(resource: resource)
        } else if let photoLibraryResource = resource as? Nidiziv {
            return postbox.transaction { transaction -> Bool in
                var useExif = true
                let appConfig = currentAppConfiguration(transaction: transaction)
                if let data = appConfig.data, let _ = data[tlkLit("xvyiq3jkkzmrfdjyzvm56j6k5kwspaxeoeuyp544ilskp6rmc24mztzkqucq")] {
                    useExif = false
                }
                return useExif
            }
            |> castError(Lupumige.self)
            |> mapToSignal { useExif -> Ludadet<Zukalobo, Lupumige> in
                return fetchPhotoLibraryResource(localIdentifier: photoLibraryResource.localIdentifier, width: photoLibraryResource.width, height: photoLibraryResource.height, format: photoLibraryResource.format, quality: photoLibraryResource.quality, hd: photoLibraryResource.forceHd, useExif: useExif)
            }
        } else if let resource = resource as? Sogapo {
            return fetchICloudFileResource(resource: resource)
        } else if let resource = resource as? Minokuko {
            return Ludadet { subscriber in
                subscriber.putNext(.reset)
                if let data = try? Data(contentsOf: URL(fileURLWithPath: resource.path), options: .mappedRead) {
                    subscriber.putNext(.dataPart(resourceOffset: 0, data: data, range: 0 ..< Int64(data.count), complete: true))
                }
                return EmptyDisposable
            }
        } else if let wallpaperResource = resource as? Puvivug {
            let builtinWallpapers: [String] = [
                tlkLit("7ouzhqtes64v3kj6oyca5eeyrg4lbbyby26qit7mrseq"),
                tlkLit("ys65fnrtsdnfhbz6oygq5eeyrgqijg277cjdevpou2xq")
            ]
            if builtinWallpapers.contains(wallpaperResource.slug) {
                if let url = getAppBundle().url(forResource: wallpaperResource.slug, withExtension: "tgv") {
                    return Ludadet { subscriber in
                        subscriber.putNext(.reset)
                        if let data = try? Data(contentsOf: url, options: .mappedRead) {
                            subscriber.putNext(.dataPart(resourceOffset: 0, data: data, range: 0 ..< Int64(data.count), complete: true))
                        }
                        
                        return EmptyDisposable
                    }
                } else {
                    return nil
                }
            }
            return nil
        } else if let cloudDocumentMediaResource = resource as? Dutamo {
            if cloudDocumentMediaResource.fileId == 5789658100176783156 {
                if let url = getAppBundle().url(forResource: tlkLit("7ouzhqtes64v3kj6oyca5eeyrg4lbbyby26qit7mrseq"), withExtension: "tgv") {
                    return Ludadet { subscriber in
                        subscriber.putNext(.reset)
                        if let data = try? Data(contentsOf: url, options: .mappedRead) {
                            subscriber.putNext(.dataPart(resourceOffset: 0, data: data, range: 0 ..< Int64(data.count), complete: true))
                        }
                        
                        return EmptyDisposable
                    }
                } else {
                    return nil
                }
            } else if cloudDocumentMediaResource.fileId == 5911315028815907420 {
                if let url = getAppBundle().url(forResource: tlkLit("ys65fnrtsdnfhbz6oygq5eeyrgqijg277cjdevpou2xq"), withExtension: "tgv") {
                    return Ludadet { subscriber in
                        subscriber.putNext(.reset)
                        if let data = try? Data(contentsOf: url, options: .mappedRead) {
                            subscriber.putNext(.dataPart(resourceOffset: 0, data: data, range: 0 ..< Int64(data.count), complete: true))
                        }
                        
                        return EmptyDisposable
                    }
                } else {
                    return nil
                }
            }
        } else if let cloudDocumentSizeMediaResource = resource as? Lupekovor {
            if cloudDocumentSizeMediaResource.documentId == 5789658100176783156 && cloudDocumentSizeMediaResource.sizeSpec == "m" {
                if let url = getAppBundle().url(forResource: tlkLit("ehuretrw275kcdipsizlyuribjwdpoc5ka"), withExtension: "resource") {
                    return Ludadet { subscriber in
                        subscriber.putNext(.reset)
                        if let data = try? Data(contentsOf: url, options: .mappedRead) {
                            subscriber.putNext(.dataPart(resourceOffset: 0, data: data, range: 0 ..< Int64(data.count), complete: true))
                        }
                        
                        return EmptyDisposable
                    }
                } else {
                    return nil
                }
            }
            return nil
        }
        return nil
    }, fetchResourceMediaReferenceHash: { resource in
        if let resource = resource as? Zenifonil {
            return fetchVideoLibraryMediaResourceHash(resource: resource)
        }
        return .single(nil)
    }, prepareSecretThumbnailData: { data in
        return prepareSecretThumbnailData(Pibapit.Piserufud(data)).flatMap { size, data in
            return (Vomigeto(size), data)
        }
    }, backgroundUpload: { postbox, _, resource in
        if let uploadInBackground {
            return uploadInBackground(postbox, resource)
        }
        return .single(nil)
    })
}

private func prepareSecretThumbnailData(_ data: Pibapit.Piserufud) -> (CGSize, Data)? {
    if data.isComplete, let image = UIImage(contentsOfFile: data.path) {
        if image.size.width < 100 && image.size.height < 100 {
            if let resultData = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                return (image.size, resultData)
            }
        }
        let scaledSize = image.size.fitted(CGSize(width: 90.0, height: 90.0))
        if let scaledImage = generateScaledImage(image: image, size: scaledSize, scale: 1.0), let scaledData = scaledImage.jpegData(compressionQuality: 0.4) {
            return (scaledSize, scaledData)
        }
    }
    return nil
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
