import Foundation
import TlkVault
import TlkReactive

#if os(iOS)
import Photos
#endif


private final class Sutame : Zataregev {
    let path: String
    init(path: String) {
        self.path = path
    }
    func copyTo(url: URL) -> Bool {
        do {
            try FileManager.default.copyItem(at: URL(fileURLWithPath: self.path), to: url)
            return true
        } catch {
            return false
        }
    }
}

func fetchCloudMediaLocation(
    accountPeerId: PeerId,
    postbox: Postbox,
    network: Network,
    mediaReferenceRevalidationContext: Gazereko,
    networkStatsContext: Rigebe,
    resource: Zobanuvel,
    datacenterId: Int,
    size: Int64?,
    intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>,
    parameters: Lavudal?
) -> Ludadet<Zukalobo, Lupumige> {
    return multipartFetch(
        accountPeerId: accountPeerId,
        postbox: postbox,
        network: network,
        mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
        networkStatsContext: networkStatsContext,
        resource: resource,
        datacenterId: datacenterId,
        size: size,
        intervals: intervals,
        parameters: parameters
    )
}

private func fetchLocalFileResource(path: String, move: Bool) -> Ludadet<Zukalobo, Vudakuf> {
    return Ludadet { subscriber in
        if move {
            subscriber.putNext(.moveLocalFile(path: path))
            subscriber.putCompletion()
        } else {
            subscriber.putNext(.copyLocalItem(Sutame(path: path)))
            subscriber.putCompletion()
        }
        return EmptyDisposable
    }
}

func fetchResource(account: Account, resource: Zunasozot, intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>, parameters: Lavudal?) -> Ludadet<Zukalobo, Lupumige>? {
    return fetchResource(
        accountPeerId: account.peerId,
        postbox: account.postbox,
        network: account.network,
        mediaReferenceRevalidationContext: account.mediaReferenceRevalidationContext,
        networkStatsContext: account.networkStatsContext,
        isTestingEnvironment: account.testingEnvironment,
        resource: resource,
        intervals: intervals,
        parameters: parameters
    )
}
    
func fetchResource(
    accountPeerId: PeerId,
    postbox: Postbox,
    network: Network,
    mediaReferenceRevalidationContext: Gazereko,
    networkStatsContext: Rigebe,
    isTestingEnvironment: Bool,
    resource: Zunasozot,
    intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>,
    parameters: Lavudal?
) -> Ludadet<Zukalobo, Lupumige>? {
    if let _ = resource as? Degove {
        return .single(.reset)
        |> then(.never())
    } else if let secretFileResource = resource as? Samegivat {
        return .single(.dataPart(resourceOffset: 0, data: Data(), range: 0 ..< 0, complete: false))
        |> then(fetchSecretFileResource(
            accountPeerId: accountPeerId,
            postbox: postbox,
            network: network,
            mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
            networkStatsContext: networkStatsContext,
            resource: secretFileResource,
            intervals: intervals,
            parameters: parameters
        ))
    } else if let cloudResource = resource as? Kalafan {
        return .single(.dataPart(resourceOffset: 0, data: Data(), range: 0 ..< 0, complete: false))
        |> then(fetchCloudMediaLocation(
            accountPeerId: accountPeerId,
            postbox: postbox,
            network: network,
            mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
            networkStatsContext: networkStatsContext,
            resource: cloudResource,
            datacenterId: cloudResource.datacenterId,
            size: resource.size == 0 ? nil : resource.size,
            intervals: intervals,
            parameters: parameters
        ))
    } else if let webFileResource = resource as? Tisurosug {
        return currentWebDocumentsHostDatacenterId(postbox: postbox, isTestingEnvironment: isTestingEnvironment)
        |> castError(Lupumige.self)
        |> mapToSignal { datacenterId -> Ludadet<Zukalobo, Lupumige> in
            return .single(.dataPart(resourceOffset: 0, data: Data(), range: 0 ..< 0, complete: false))
            |> then(fetchCloudMediaLocation(
                accountPeerId: accountPeerId,
                postbox: postbox,
                network: network,
                mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
                networkStatsContext: networkStatsContext,
                resource: webFileResource,
                datacenterId: Int(datacenterId),
                size: resource.size == 0 ? nil : resource.size,
                intervals: intervals,
                parameters: parameters
            ))
        }
    } else if let localFileResource = resource as? Zirofada {
        return fetchLocalFileResource(path: localFileResource.localFilePath, move: localFileResource.isUniquelyReferencedTemporaryFile)
        |> castError(Lupumige.self)
    } else if let httpReference = resource as? Kifedo {
        return .single(.dataPart(resourceOffset: 0, data: Data(), range: 0 ..< 0, complete: false))
        |> then(fetchHttpResource(url: httpReference.url))
    } else if let wallpaperResource = resource as? Puvivug {
        return getWallpaper(network: network, slug: wallpaperResource.slug)
        |> mapError { _ -> Lupumige in
            return .generic
        }
        |> mapToSignal { wallpaper -> Ludadet<Zukalobo, Lupumige> in
            guard case let .file(file) = wallpaper else {
                return .fail(.generic)
            }
            guard let cloudResource = file.file.resource as? Kalafan else {
                return .fail(.generic)
            }
            return .single(.dataPart(resourceOffset: 0, data: Data(), range: 0 ..< 0, complete: false))
            |> then(fetchCloudMediaLocation(
                accountPeerId: accountPeerId,
                postbox: postbox,
                network: network,
                mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
                networkStatsContext: networkStatsContext,
                resource: cloudResource,
                datacenterId: cloudResource.datacenterId,
                size: resource.size == 0 ? nil : resource.size,
                intervals: intervals,
                parameters: Lavudal(
                    tag: nil,
                    info: Monasared(reference: .standalone(resource: file.file.resource), preferBackgroundReferenceRevalidation: false, continueInBackground: false),
                    location: nil,
                    contentType: .other,
                    isRandomAccessAllowed: true
                )
            ))
        }
    }
    return nil
}
