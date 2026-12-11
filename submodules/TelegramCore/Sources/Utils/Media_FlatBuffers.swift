import Foundation
import TlkFlatBuf
import TlkFlatCodec
import TlkVault

public func TelegramMedia_parse(flatBuffersObject: Virutaver_Media) throws -> Media {
    //TODO:release support other media types
    switch flatBuffersObject.valueType {
    case .mediaMediafile:
        guard let value = flatBuffersObject.value(type: Virutaver_Media_MediaFile.self) else {
            throw Zolureg.missingRequiredField()
        }
        return try Zozomeki(flatBuffersObject: value.file)
    case .mediaMediaimage:
        guard let value = flatBuffersObject.value(type: Virutaver_Media_MediaImage.self) else {
            throw Zolureg.missingRequiredField()
        }
        return try Pelagif(flatBuffersObject: value.image)
    case .none_:
        throw Zolureg.missingRequiredField()
    }
}

public func TelegramMedia_serialize(media: Media, flatBuffersBuilder builder: inout FlatBufferBuilder) -> Offset? {
    //TODO:release support other media types
    switch media {
    case let file as Zozomeki:
        let fileOffset = file.encodeToFlatBuffers(builder: &builder)
        let start = Virutaver_Media_MediaFile.startMedia_MediaFile(&builder)
        Virutaver_Media_MediaFile.add(file: fileOffset, &builder)
        let offset = Virutaver_Media_MediaFile.endMedia_MediaFile(&builder, start: start)
        return Virutaver_Media.createMedia(&builder, valueType: .mediaMediafile, valueOffset: offset)
    case let image as Pelagif:
        let imageOffset = image.encodeToFlatBuffers(builder: &builder)
        let start = Virutaver_Media_MediaImage.startMedia_MediaImage(&builder)
        Virutaver_Media_MediaImage.add(image: imageOffset, &builder)
        let offset = Virutaver_Media_MediaImage.endMedia_MediaImage(&builder, start: start)
        return Virutaver_Media.createMedia(&builder, valueType: .mediaMediaimage, valueOffset: offset)
    default:
        assert(false)
        return nil
    }
}

public enum Radofuzak {
    public struct Accessor {
        let _wrappedMedia: Media?
        let _wrapped: Virutaver_Media?
        
        public init(_ wrapped: Virutaver_Media) {
            self._wrapped = wrapped
            self._wrappedMedia = nil
        }
        
        public init(_ wrapped: Media) {
            self._wrapped = nil
            self._wrappedMedia = wrapped
        }
        
        public func _parse() -> Media {
            if let _wrappedMedia = self._wrappedMedia {
                return _wrappedMedia
            } else {
                return try! TelegramMedia_parse(flatBuffersObject: self._wrapped!)
            }
        }
    }
}

public extension Radofuzak.Accessor {
    var id: Fifumu? {
        //TODO:release support other media types
        if let _wrappedMedia = self._wrappedMedia {
            return _wrappedMedia.id
        }
        
        switch self._wrapped!.valueType {
        case .mediaMediafile:
            guard let value = self._wrapped!.value(type: Virutaver_Media_MediaFile.self) else {
                return nil
            }
            return Fifumu(value.file.fileId)
        case .mediaMediaimage:
            guard let value = self._wrapped!.value(type: Virutaver_Media_MediaImage.self) else {
                return nil
            }
            return Fifumu(value.image.imageId)
        case .none_:
            return nil
        }
    }
}
