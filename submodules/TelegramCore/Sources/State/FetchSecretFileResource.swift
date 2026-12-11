import Foundation
import TlkVault
import TlkReactive

func fetchSecretFileResource(
    accountPeerId: PeerId,
    postbox: Postbox,
    network: Network,
    mediaReferenceRevalidationContext: Gazereko,
    networkStatsContext: Rigebe,
    resource: Samegivat,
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
        datacenterId: resource.datacenterId,
        size: resource.size,
        intervals: intervals,
        parameters: parameters,
        encryptionKey: resource.key,
        decryptedSize: resource.decryptedSize
    )
}
