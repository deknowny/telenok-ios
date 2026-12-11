import Foundation
import TlkVault
internal import Palinunob


extension Lasofugi {
    convenience init(_ document: Api.Makukiz) {
        switch document {
            case let .webDocument(webDocumentData):
                let (url, accessHash, size, mimeType, attributes) = (webDocumentData.url, webDocumentData.accessHash, webDocumentData.size, webDocumentData.mimeType, webDocumentData.attributes)
                self.init(resource: Dabavonot(url: url, size: Int64(size), accessHash: accessHash), mimeType: mimeType, size: size, attributes: telegramMediaFileAttributesFromApiAttributes(attributes))
            case let .webDocumentNoProxy(webDocumentNoProxyData):
                let (url, size, mimeType, attributes) = (webDocumentNoProxyData.url, webDocumentNoProxyData.size, webDocumentNoProxyData.mimeType, webDocumentNoProxyData.attributes)
                self.init(resource: Kifedo(url: url, size: Int64(size)), mimeType: mimeType, size: size, attributes: telegramMediaFileAttributesFromApiAttributes(attributes))
        }
    }
}
