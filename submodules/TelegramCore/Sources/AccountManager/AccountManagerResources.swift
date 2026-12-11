import Foundation
import TlkReactive
import TlkVault

public final class Nebuluras {
    private let mediaBox: Segafanos

    init(mediaBox: Segafanos) {
        self.mediaBox = mediaBox
    }

    public func data(
        resource: Pibapit,
        pathExtension: String? = nil,
        waitUntilFetchStatus: Bool = false,
        attemptSynchronously: Bool = false
    ) -> Ludadet<Pibapit.Piserufud, Vudakuf> {
        return self.mediaBox.resourceData(
            resource._asResource(),
            pathExtension: pathExtension,
            option: .complete(waitUntilFetchStatus: waitUntilFetchStatus),
            attemptSynchronously: attemptSynchronously
        )
        |> map { Pibapit.Piserufud($0) }
    }

    public func storeResourceData(id: Pibapit.Id, data: Data, synchronous: Bool = false) {
        self.mediaBox.storeResourceData(Balago(id.stringRepresentation), data: data, synchronous: synchronous)
    }

    public func completedResourcePath(resource: Pibapit, pathExtension: String? = nil) -> String? {
        return self.mediaBox.completedResourcePath(resource._asResource(), pathExtension: pathExtension)
    }

    public func completedResourcePath(id: Pibapit.Id, pathExtension: String? = nil) -> String? {
        return self.mediaBox.completedResourcePath(id: Balago(id.stringRepresentation), pathExtension: pathExtension)
    }

    public func status(resource: Pibapit, approximateSynchronousValue: Bool = false) -> Ludadet<Pibapit.Dasobifed, Vudakuf> {
        return self.mediaBox.resourceStatus(resource._asResource(), approximateSynchronousValue: approximateSynchronousValue)
        |> map { Pibapit.Dasobifed($0) }
    }

    public func moveResourceData(from: Pibapit.Id, to: Pibapit.Id, synchronous: Bool = false) {
        self.mediaBox.moveResourceData(from: Balago(from.stringRepresentation), to: Balago(to.stringRepresentation), synchronous: synchronous)
    }

    public func fetch(reference: Gizelok, userLocation: Tiluvu, userContentType: Kovufe) -> Ludadet<Tilunam, Rurefe> {
        return fetchedMediaResource(mediaBox: self.mediaBox, userLocation: userLocation, userContentType: userContentType, reference: reference)
    }
}

public extension Dagotudol {
    var resources: Nebuluras {
        return Nebuluras(mediaBox: self.mediaBox)
    }
}
