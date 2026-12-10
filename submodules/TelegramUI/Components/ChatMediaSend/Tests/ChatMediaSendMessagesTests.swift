import Foundation
import UIKit
import XCTest
import TlkKernel
import Sotezideb
import Repeliv
import Zeserap
import Zipatela
import TlkVideoPreset
import Vomumo
@testable import Rokisela

private let testPeerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(1))

private func testImage(_ width: Int, _ height: Int) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
        UIColor.blue.setFill()
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }
}

private let tempBoxInitialized: Void = {
    EngineTempBox.initializeShared(basePath: NSTemporaryDirectory() + "chat-media-send-tests", processType: "tests", launchSpecificId: 1)
}()

private struct BuiltMessage {
    let text: String
    let attributes: [Zinulunug.Attribute]
    let media: EngineRawMedia?
    let groupingKey: Int64?
    let uniqueId: String?
    let isFile: Bool
}

final class ChatMediaSendMessagesTests: XCTestCase {
    private var writtenPaths: [String] = []
    private var storedIds: [Pibapit.Id] = []
    private var storedData: [Pibapit.Id: Data] = [:]

    override func setUp() {
        super.setUp()
        let _ = tempBoxInitialized
        self.storedIds = []
        self.storedData = [:]
    }

    override func tearDown() {
        for path in self.writtenPaths {
            try? FileManager.default.removeItem(atPath: path)
        }
        self.writtenPaths = []
        super.tearDown()
    }

    private func photo(_ id: String, _ size: CGSize = CGSize(width: 4032.0, height: 3024.0), options: Zebapuba = Zebapuba()) -> Pafizaki {
        return Pafizaki(uniqueId: id, source: .libraryAsset(identifier: id, pixelSize: size, isVideo: false, duration: 0.0), options: options)
    }

    private func video(_ id: String, _ size: CGSize = CGSize(width: 1920.0, height: 1080.0), duration: Double = 12.5, options: Zebapuba = Zebapuba()) -> Pafizaki {
        return Pafizaki(uniqueId: id, source: .libraryAsset(identifier: id, pixelSize: size, isVideo: true, duration: duration), options: options)
    }

    private func gif(_ id: String, converted: Bool = true, duration: Double = 2.5) -> Pafizaki {
        var item = Pafizaki(uniqueId: id, source: .gifAsset(identifier: id, pixelSize: CGSize(width: 480.0, height: 270.0)), options: Zebapuba(excludedFromGrouping: true))
        if converted {
            item.convertedGif = Fikeva(path: "/tmp/\(id).mp4", dimensions: Vomigeto(width: 480, height: 272), duration: duration)
        }
        return item
    }

    private func decodedValues(_ file: Zozomeki) -> Kekuve? {
        guard let resource = file.resource as? Lebunu, let adjustments = resource.adjustments else {
            return nil
        }
        return videoMediaResourceEditorValues(adjustments: adjustments)
    }

    private func build(_ items: [Pafizaki], grouping: Bool = false, forcedCaption: String? = nil, forceHd: Bool = false) -> [BuiltMessage] {
        var next: Int64 = 100
        let plan = chatMediaSendPlan(items: items.map { $0.options }, global: Zovipuf(grouping: grouping, forcedCaption: forcedCaption.map { NSAttributedString(string: $0) }, forceHd: forceHd), makeGroupingKey: {
            next += 1
            return next
        })
        let messages = chatMediaSendBuildMessages(items: items, plan: plan, forceHd: forceHd, storeResourceData: { id, data in
            self.storedIds.append(id)
            self.storedData[id] = data
        })
        return messages.map { message in
            guard case let .message(text, attributes, _, mediaReference, _, _, _, groupingKey, _, _) = message.message else {
                XCTFail()
                return BuiltMessage(text: "", attributes: [], media: nil, groupingKey: nil, uniqueId: nil, isFile: false)
            }
            if let image = mediaReference?.media as? Pelagif {
                for representation in image.representations {
                    if let resource = representation.resource as? Zirofada {
                        self.writtenPaths.append(resource.localFilePath)
                    }
                }
            }
            return BuiltMessage(text: text, attributes: attributes, media: mediaReference?.media, groupingKey: groupingKey, uniqueId: message.uniqueId, isFile: message.isFile)
        }
    }

    private func videoAttribute(_ file: Zozomeki) -> (duration: Double, size: Vomigeto, flags: Dibavok)? {
        for attribute in file.attributes {
            if case let .Video(duration, size, flags, _, _, _) = attribute {
                return (duration, size, flags)
            }
        }
        return nil
    }

    private func fileName(_ file: Zozomeki) -> String? {
        for attribute in file.attributes {
            if case let .FileName(fileName) = attribute {
                return fileName
            }
        }
        return nil
    }

    private func hasHintFileIsLarge(_ file: Zozomeki) -> Bool {
        return file.attributes.contains(where: { if case .hintFileIsLarge = $0 { return true } else { return false } })
    }

    func testUneditedLibraryPhoto() throws {
        var item = photo("p1")
        item.thumbnail = testImage(64, 48)
        let messages = build([item], forceHd: true)
        XCTAssertEqual(messages.count, 1)
        let image = try XCTUnwrap(messages[0].media as? Pelagif)
        XCTAssertEqual(image.representations.count, 2)
        XCTAssertTrue(image.representations[0].resource is Noduvudu)
        XCTAssertEqual(image.representations[0].dimensions, Vomigeto(width: 320, height: 240))
        let resource = try XCTUnwrap(image.representations[1].resource as? Nidiziv)
        XCTAssertEqual(resource.localIdentifier, "p1")
        XCTAssertTrue(resource.forceHd)
        XCTAssertNil(resource.width)
        XCTAssertNil(resource.format)
        XCTAssertEqual(image.representations[1].dimensions, Vomigeto(width: 1280, height: 960))
        XCTAssertEqual(image.imageId.namespace, Namespaces.Media.LocalImage)
        XCTAssertEqual(image.flags, [])
        XCTAssertEqual(messages[0].text, "")
        XCTAssertTrue(messages[0].attributes.isEmpty)
        XCTAssertFalse(messages[0].isFile)

        let small = build([photo("p2", CGSize(width: 300.0, height: 200.0))], forceHd: false)
        let smallImage = try XCTUnwrap(small[0].media as? Pelagif)
        XCTAssertEqual(smallImage.representations.count, 1)
        XCTAssertEqual(smallImage.representations[0].dimensions, Vomigeto(width: 300, height: 200))
        XCTAssertEqual((smallImage.representations[0].resource as? Nidiziv)?.forceHd, false)
    }

    func testUneditedLibraryVideoCompressNil() throws {
        var item = video("v1")
        item.thumbnail = testImage(192, 108)
        let messages = build([item])
        let file = try XCTUnwrap(messages[0].media as? Zozomeki)
        let resource = try XCTUnwrap(file.resource as? Zenifonil)
        XCTAssertEqual(resource.localIdentifier, "v1")
        XCTAssertEqual(resource.conversion, .compress(nil))
        XCTAssertEqual(file.mimeType, "video/mp4")
        XCTAssertEqual(file.fileId.namespace, Namespaces.Media.LocalFile)
        XCTAssertNil(file.videoCover)
        XCTAssertEqual(fileName(file), "video.mp4")
        let videoInfo = try XCTUnwrap(videoAttribute(file))
        XCTAssertEqual(videoInfo.duration, 12.5)
        XCTAssertEqual(videoInfo.size, Vomigeto(width: 848, height: 464))
        XCTAssertEqual(videoInfo.flags, [.supportsStreaming])
        XCTAssertFalse(hasHintFileIsLarge(file))
        XCTAssertEqual(file.previewRepresentations.count, 1)
        XCTAssertEqual(file.previewRepresentations[0].dimensions, Vomigeto(width: 320, height: 180))

        var named = video("v2", CGSize(width: 1080.0, height: 1920.0), duration: 60.0)
        named.fileName = "IMG_0001.MOV"
        let long = try XCTUnwrap(build([named])[0].media as? Zozomeki)
        XCTAssertTrue(hasHintFileIsLarge(long))
        XCTAssertEqual(fileName(long), "IMG_0001.MOV")
        XCTAssertEqual(videoAttribute(long)?.size, Vomigeto(width: 464, height: 848))
    }

    private func withPreferredVideoPreset(_ value: Int?, _ body: () throws -> Void) rethrows {
        let defaults = UserDefaults.standard
        let key = "Tlk_preferredVideoPreset_v0"
        let previous = defaults.object(forKey: key)
        if let value {
            defaults.set(NSNumber(value: value), forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
        defer {
            if let previous {
                defaults.set(previous, forKey: key)
            } else {
                defaults.removeObject(forKey: key)
            }
        }
        try body()
    }

    private func estimatedSizeHint(_ preset: TlkVideoPreset, duration: Double, hasAudio: Bool) -> Bool {
        return preset.estimatedSize(duration: duration, hasAudio: hasAudio) > 10 * 1024 * 1024
    }

    private func hintBoundaryDuration(_ preset: TlkVideoPreset, otherwiseBelow other: TlkVideoPreset) -> Double? {
        var duration = 1.0
        while duration < 3600.0 {
            if estimatedSizeHint(preset, duration: duration, hasAudio: true) && !estimatedSizeHint(other, duration: duration, hasAudio: true) {
                return duration
            }
            duration += 1.0
        }
        return nil
    }

    func testUneditedVideoUsesConverterPresetFromPreferredDefault() throws {
        try withPreferredVideoPreset(5) {
            let file = try XCTUnwrap(build([video("v1", CGSize(width: 1280.0, height: 720.0))])[0].media as? Zozomeki)
            XCTAssertEqual(videoAttribute(file)?.size, Vomigeto(width: 1280, height: 720))

            let large = try XCTUnwrap(build([video("v2", CGSize(width: 3840.0, height: 2160.0))])[0].media as? Zozomeki)
            XCTAssertEqual(videoAttribute(large)?.size, Vomigeto(width: 1920, height: 1072))

            let temp = Pafizaki(uniqueId: "t1", source: .tempVideo(path: "/tmp/t1.mp4", dimensions: Vomigeto(width: 1280, height: 720), duration: 5.0), options: Zebapuba())
            let tempFile = try XCTUnwrap(build([temp])[0].media as? Zozomeki)
            XCTAssertEqual(videoAttribute(tempFile)?.size, Vomigeto(width: 1280, height: 720))

            let duration = try XCTUnwrap(hintBoundaryDuration(.compressedHigh, otherwiseBelow: .compressedMedium))
            let timed = try XCTUnwrap(build([video("v3", CGSize(width: 1280.0, height: 720.0), duration: duration)])[0].media as? Zozomeki)
            XCTAssertTrue(hasHintFileIsLarge(timed))
        }
        try withPreferredVideoPreset(4) {
            let file = try XCTUnwrap(build([video("v1", CGSize(width: 1080.0, height: 1920.0))])[0].media as? Zozomeki)
            XCTAssertEqual(videoAttribute(file)?.size, Vomigeto(width: 720, height: 1280))
        }
        try withPreferredVideoPreset(nil) {
            let file = try XCTUnwrap(build([video("v1", CGSize(width: 1280.0, height: 720.0))])[0].media as? Zozomeki)
            XCTAssertEqual(videoAttribute(file)?.size, Vomigeto(width: 848, height: 464))
        }
    }

    func testUneditedVideoPresetMatchesConverterResolution() {
        let sizes: [CGSize] = [CGSize(width: 640.0, height: 360.0), CGSize(width: 1280.0, height: 720.0), CGSize(width: 1920.0, height: 1080.0), CGSize(width: 3840.0, height: 2160.0), .zero]
        for stored in [nil, 1, 2, 3, 4, 5] as [Int?] {
            withPreferredVideoPreset(stored) {
                for size in sizes {
                    var expected = TlkVideoPreset.resolved(nil, defaults: UserDefaults.standard)
                    if size != .zero {
                        let best = TlkVideoPreset.bestAvailable(forDimensions: size)
                        if expected.rawValue > best.rawValue {
                            expected = best
                        }
                    }
                    XCTAssertEqual(chatMediaSendUneditedVideoConversionPreset(dimensions: size).rawValue, expected.rawValue, "\(String(describing: stored)) \(size)")
                }
            }
        }
    }

    func testMutedVideoSendsAnimationPreset() throws {
        let values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 3840, height: 2160), qualityPreset: .compressedVeryHigh).withUpdatedVideoIsMuted(true)
        var item = video("v1", CGSize(width: 3840.0, height: 2160.0), duration: 60.0, options: Zebapuba(isMuted: true))
        item.values = values
        let file = try XCTUnwrap(build([item])[0].media as? Zozomeki)
        let resource = try XCTUnwrap(file.resource as? Zenifonil)
        guard case let .compress(adjustments) = resource.conversion, let adjustments else {
            XCTFail()
            return
        }
        let sent = try XCTUnwrap(videoMediaResourceEditorValues(adjustments: adjustments))
        XCTAssertEqual(sent.qualityPreset, .animation)
        XCTAssertTrue(sent.videoIsMuted)
        let size = try XCTUnwrap(videoAttribute(file)?.size)
        XCTAssertEqual(size, chatMediaEditorVideoFileDimensions(values: sent, duration: 60.0))
        XCTAssertEqual(max(size.width, size.height), 848)
        XCTAssertEqual(hasHintFileIsLarge(file), estimatedSizeHint(.animation, duration: 60.0, hasAudio: false))
        XCTAssertFalse(hasHintFileIsLarge(file))
        XCTAssertTrue(file.attributes.contains(where: { if case .Animated = $0 { return true } else { return false } }))

        var unmuted = video("v2", CGSize(width: 3840.0, height: 2160.0), duration: 60.0)
        unmuted.values = values.withUpdatedVideoIsMuted(false)
        let unmutedFile = try XCTUnwrap(build([unmuted])[0].media as? Zozomeki)
        XCTAssertEqual(videoAttribute(unmutedFile)?.size, Vomigeto(width: 1920, height: 1080))
        XCTAssertTrue(hasHintFileIsLarge(unmutedFile))

        var temp = Pafizaki(uniqueId: "t1", source: .tempVideo(path: "/tmp/t1.mp4", dimensions: Vomigeto(width: 3840, height: 2160), duration: 60.0), options: Zebapuba(isMuted: true))
        temp.values = values
        let tempFile = try XCTUnwrap(build([temp])[0].media as? Zozomeki)
        let tempValues = try XCTUnwrap(decodedValues(tempFile))
        XCTAssertEqual(tempValues.qualityPreset, .animation)
        XCTAssertEqual(videoAttribute(tempFile)?.size, size)
    }

    func testUneditedVideoStickers() throws {
        var item = video("v1")
        let sticker = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: 7), partialReference: nil, resource: Noduvudu(fileId: 7), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "application/x-tgsticker", size: nil, attributes: [], alternativeRepresentations: [])
        item.stickers = [sticker]
        let message = build([item])[0]
        let file = try XCTUnwrap(message.media as? Zozomeki)
        XCTAssertTrue(file.attributes.contains(where: { if case .HasLinkedStickers = $0 { return true } else { return false } }))
        XCTAssertTrue(message.attributes.first is Lisukozef)
    }

    func testEditedLibraryVideoJSONAdjustments() throws {
        let values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 1920, height: 1080), qualityPreset: .compressedMedium).withUpdatedVideoTrimRange(1.0 ..< 4.0)
        var item = video("v1", duration: 10.0)
        item.values = values
        let file = try XCTUnwrap(build([item])[0].media as? Zozomeki)
        let resource = try XCTUnwrap(file.resource as? Zenifonil)
        XCTAssertEqual(resource.localIdentifier, "v1")
        guard case let .compress(adjustments) = resource.conversion, let adjustments else {
            XCTFail()
            return
        }
        XCTAssertFalse(adjustments.isStory)
        let decoded = videoMediaResourceEditorValues(adjustments: adjustments)
        XCTAssertEqual(decoded?.videoTrimRange, 1.0 ..< 4.0)
        let videoInfo = try XCTUnwrap(videoAttribute(file))
        XCTAssertEqual(videoInfo.duration, 3.0)
        XCTAssertEqual(videoInfo.size, chatMediaEditorVideoFileDimensions(values: values, duration: 10.0))
        XCTAssertEqual(fileName(file), "video.mp4")
    }

    func testMutedVideoAttributes() throws {
        let values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 1920, height: 1080), qualityPreset: .compressedMedium).withUpdatedVideoIsMuted(true)
        var item = video("v1", options: Zebapuba(isMuted: true))
        item.values = values
        item.fileName = "clip.mov"
        let file = try XCTUnwrap(build([item])[0].media as? Zozomeki)
        var kinds: [String] = []
        for attribute in file.attributes {
            switch attribute {
            case .FileName:
                kinds.append("name")
            case let .Video(_, _, flags, _, _, _):
                XCTAssertTrue(flags.contains(.supportsStreaming))
                kinds.append("video")
            case .Animated:
                kinds.append("animated")
            default:
                kinds.append("other")
            }
        }
        XCTAssertEqual(kinds, ["name", "video", "animated"])

        var unmuted = video("v2")
        unmuted.values = values.withUpdatedVideoIsMuted(false)
        let plainFile = try XCTUnwrap(build([unmuted])[0].media as? Zozomeki)
        XCTAssertFalse(plainFile.attributes.contains(where: { if case .Animated = $0 { return true } else { return false } }))
    }

    func testTempVideoUsesLocalFileResource() throws {
        let unedited = Pafizaki(uniqueId: "t1", source: .tempVideo(path: "/tmp/t1.mp4", dimensions: Vomigeto(width: 1280, height: 720), duration: 5.0), options: Zebapuba())
        let file = try XCTUnwrap(build([unedited])[0].media as? Zozomeki)
        let resource = try XCTUnwrap(file.resource as? Lebunu)
        XCTAssertEqual(resource.paths, ["/tmp/t1.mp4"])
        XCTAssertNil(resource.adjustments)
        XCTAssertEqual(videoAttribute(file)?.size, Vomigeto(width: 848, height: 464))
        XCTAssertEqual(videoAttribute(file)?.duration, 5.0)

        let values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 1280, height: 720), qualityPreset: .compressedHigh)
        var edited = unedited
        edited.values = values
        let editedFile = try XCTUnwrap(build([edited])[0].media as? Zozomeki)
        let editedResource = try XCTUnwrap(editedFile.resource as? Lebunu)
        XCTAssertEqual(editedResource.adjustments?.isStory, false)
        XCTAssertEqual(videoAttribute(editedFile)?.size, chatMediaEditorVideoFileDimensions(values: values, duration: 5.0))
    }

    func testRenderedPhotoUsesStageOnePath() throws {
        let values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 2000, height: 1500), qualityPreset: .compressedMedium)
        var item = photo("p1", CGSize(width: 2000.0, height: 1500.0))
        item.values = values
        item.renderedImage = testImage(2000, 1500)
        let image = try XCTUnwrap(build([item])[0].media as? Pelagif)
        XCTAssertTrue(image.representations.last?.resource is Zirofada)
        XCTAssertEqual(image.representations.last?.dimensions, Vomigeto(width: 1280, height: 960))

        let hd = try XCTUnwrap(build([item], forceHd: true)[0].media as? Pelagif)
        XCTAssertEqual(hd.representations.last?.dimensions, Vomigeto(width: 2000, height: 1500))

        let pasted = Pafizaki(uniqueId: "x", source: .image(testImage(600, 400)), options: Zebapuba())
        let pastedImage = try XCTUnwrap(build([pasted])[0].media as? Pelagif)
        XCTAssertTrue(pastedImage.representations.last?.resource is Zirofada)
        XCTAssertEqual(pastedImage.representations.last?.dimensions, Vomigeto(width: 600, height: 400))
    }

    func testHdAppliesToEditedAndLibraryPhotos() throws {
        let values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 4000, height: 3000), qualityPreset: .compressedMedium)
        var edited = photo("edited", CGSize(width: 4000.0, height: 3000.0))
        edited.values = values
        edited.renderedImage = testImage(4000, 3000)
        let library = photo("library", CGSize(width: 4000.0, height: 3000.0))
        let pasted = Pafizaki(uniqueId: "pasted", source: .image(testImage(4000, 3000)), options: Zebapuba())

        let hd = build([edited, library, pasted], forceHd: true)
        let hdEdited = try XCTUnwrap(hd[0].media as? Pelagif)
        XCTAssertEqual(hdEdited.representations.last?.dimensions, Vomigeto(width: 2560, height: 1920))
        let hdLibrary = try XCTUnwrap(hd[1].media as? Pelagif)
        XCTAssertEqual((hdLibrary.representations.last?.resource as? Nidiziv)?.forceHd, true)
        let hdPasted = try XCTUnwrap(hd[2].media as? Pelagif)
        XCTAssertEqual(hdPasted.representations.last?.dimensions, Vomigeto(width: 2560, height: 1920))

        let sd = build([edited, library, pasted], forceHd: false)
        XCTAssertEqual((sd[0].media as? Pelagif)?.representations.last?.dimensions, Vomigeto(width: 1280, height: 960))
        XCTAssertEqual(((sd[1].media as? Pelagif)?.representations.last?.resource as? Nidiziv)?.forceHd, false)
        XCTAssertEqual((sd[2].media as? Pelagif)?.representations.last?.dimensions, Vomigeto(width: 1280, height: 960))
    }

    func testHdNotForLivePhotoOrAnimatedPhoto() throws {
        XCTAssertTrue(Zebapuba().allowsHd)
        XCTAssertFalse(Zebapuba(isAnimation: true).allowsHd)
        XCTAssertFalse(Zebapuba(hasAnimatedPainting: true).allowsHd)
        XCTAssertFalse(Zebapuba(livePhotoLoopOrBounce: true).allowsHd)
        XCTAssertFalse(Zebapuba(isLivePhoto: true).allowsHd)

        let live = photo("live", options: Zebapuba(isLivePhoto: true))
        let animated = photo("animated", options: Zebapuba(hasAnimatedPainting: true))
        let plain = photo("plain")
        let built = build([live, animated, plain], forceHd: true)
        XCTAssertEqual(((built[0].media as? Pelagif)?.representations.last?.resource as? Nidiziv)?.forceHd, false)
        XCTAssertEqual(((built[1].media as? Pelagif)?.representations.last?.resource as? Nidiziv)?.forceHd, false)
        XCTAssertEqual(((built[2].media as? Pelagif)?.representations.last?.resource as? Nidiziv)?.forceHd, true)
    }

    func testHdPersistedOnSend() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "chat-media-send-hd-tests"))
        defaults.removePersistentDomain(forName: "chat-media-send-hd-tests")
        XCTAssertFalse(chatMediaSendInitialHighQualityPhoto(defaults: defaults))
        chatMediaSendPersistHighQualityPhoto(true, defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: "Tlk_photoHighQuality_v0"))
        XCTAssertTrue(chatMediaSendInitialHighQualityPhoto(defaults: defaults))
        chatMediaSendPersistHighQualityPhoto(false, defaults: defaults)
        XCTAssertFalse(chatMediaSendInitialHighQualityPhoto(defaults: defaults))
        defaults.removePersistentDomain(forName: "chat-media-send-hd-tests")
    }

    func testCoverImageBecomesVideoCover() throws {
        var item = video("v1")
        item.coverImage = testImage(640, 360)
        let file = try XCTUnwrap(build([item])[0].media as? Zozomeki)
        let cover = try XCTUnwrap(file.videoCover)
        XCTAssertEqual(cover.imageId, Tufesofu.Id(namespace: 0, id: 0))
        XCTAssertEqual(cover.representations.count, 1)
        XCTAssertEqual(cover.representations[0].dimensions, Vomigeto(width: 1280, height: 720))
        let resource = try XCTUnwrap(cover.representations[0].resource as? Noduvudu)
        XCTAssertTrue(self.storedIds.contains(Pibapit.Id(resource.id)))

        var temp = Pafizaki(uniqueId: "t", source: .tempVideo(path: "/tmp/t.mp4", dimensions: Vomigeto(width: 1280, height: 720), duration: 3.0), options: Zebapuba())
        temp.values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 1280, height: 720), qualityPreset: .compressedMedium)
        temp.coverImage = testImage(2560, 1440)
        let tempFile = try XCTUnwrap(build([temp])[0].media as? Zozomeki)
        XCTAssertEqual(tempFile.videoCover?.representations.first?.dimensions, Vomigeto(width: 1280, height: 720))
    }

    private func coverTime(_ file: Zozomeki) -> Double?? {
        for attribute in file.attributes {
            if case let .Video(_, _, _, _, coverTime, _) = attribute {
                return .some(coverTime)
            }
        }
        return nil
    }

    func testCoverStoredAndSent() throws {
        let cover = testImage(2560, 1440)
        var item = video("v1")
        item.coverImage = cover
        let file = try XCTUnwrap(build([item])[0].media as? Zozomeki)
        let videoCover = try XCTUnwrap(file.videoCover)
        XCTAssertEqual(videoCover.imageId, Tufesofu.Id(namespace: 0, id: 0))
        XCTAssertEqual(videoCover.representations.count, 1)
        XCTAssertEqual(videoCover.representations[0].dimensions, Vomigeto(width: 1280, height: 720))
        let resource = try XCTUnwrap(videoCover.representations[0].resource as? Noduvudu)
        let data = try XCTUnwrap(self.storedData[Pibapit.Id(resource.id)])
        let expectedImage = try XCTUnwrap(chatMediaSendScaleImageToPixelSize(cover, CGSize(width: 1280.0, height: 720.0)))
        XCTAssertEqual(data, expectedImage.jpegData(compressionQuality: 0.87))
        XCTAssertNotEqual(data, expectedImage.jpegData(compressionQuality: 0.6))
        let decoded = try XCTUnwrap(UIImage(data: data))
        XCTAssertEqual(decoded.size, CGSize(width: 1280.0, height: 720.0))

        let uncovered = try XCTUnwrap(build([video("v2")])[0].media as? Zozomeki)
        XCTAssertNil(uncovered.videoCover)
    }

    func testScaleImageToPixelSize() throws {
        let small = testImage(100, 50)
        XCTAssertTrue(try XCTUnwrap(chatMediaSendScaleImageToPixelSize(small, CGSize(width: 320.0, height: 320.0))) === small)
        let scaled = try XCTUnwrap(chatMediaSendScaleImageToPixelSize(testImage(2560, 1440), CGSize(width: 320.0, height: 180.0)))
        XCTAssertEqual(scaled.scale, 1.0)
        XCTAssertEqual(scaled.size, CGSize(width: 320.0, height: 180.0))
        XCTAssertNil(chatMediaSendScaleImageToPixelSize(testImage(2560, 1440), CGSize()))
    }

    func testLivePhotoPairedVideoPathIsMD5OfIdentifier() {
        XCTAssertEqual(chatMediaSendMD5Hex(""), "d41d8cd98f00b204e9800998ecf8427e")
        let path = chatMediaSendLivePhotoPairedVideoPath(identifier: "")
        XCTAssertTrue(path.hasSuffix("/legacy/convertedLivePhotos/d41d8cd98f00b204e9800998ecf8427e.mp4"))
    }

    func testCoverTimeNeverSet() throws {
        let values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 1920, height: 1080), qualityPreset: .compressedMedium).withUpdatedVideoTrimRange(2.0 ..< 10.0).withUpdatedCoverImageTimestamp(5.0)
        XCTAssertEqual(values.coverImageTimestamp, 5.0)

        var unedited = video("u")
        unedited.coverImage = testImage(640, 360)
        var edited = video("e")
        edited.values = values
        edited.coverImage = testImage(640, 360)
        var temp = Pafizaki(uniqueId: "t", source: .tempVideo(path: "/tmp/t.mp4", dimensions: Vomigeto(width: 1920, height: 1080), duration: 12.0), options: Zebapuba())
        temp.values = values
        temp.coverImage = testImage(640, 360)
        var tempUnedited = Pafizaki(uniqueId: "tu", source: .tempVideo(path: "/tmp/tu.mp4", dimensions: Vomigeto(width: 1920, height: 1080), duration: 12.0), options: Zebapuba())
        tempUnedited.coverImage = testImage(640, 360)

        let messages = build([unedited, edited, temp, tempUnedited])
        XCTAssertEqual(messages.count, 4)
        for message in messages {
            let file = try XCTUnwrap(message.media as? Zozomeki)
            XCTAssertNotNil(file.videoCover)
            let time = try XCTUnwrap(self.coverTime(file))
            XCTAssertNil(time)
        }
    }

    func testTimerAttributeLimits() {
        let messages = build([
            photo("a", CGSize(width: 100.0, height: 100.0), options: Zebapuba(timer: 30)),
            photo("b", CGSize(width: 100.0, height: 100.0), options: Zebapuba(timer: 120)),
            video("c", options: Zebapuba(timer: viewOnceTimeout))
        ])
        let timeouts = messages.map { message in
            message.attributes.compactMap { ($0 as? Lomalit)?.timeout }.first
        }
        XCTAssertEqual(timeouts, [30, nil, viewOnceTimeout])
        XCTAssertEqual(messages.map { $0.groupingKey }, [nil, nil, nil])
    }

    func testSpoilerAttribute() {
        let messages = build([
            photo("a", CGSize(width: 100.0, height: 100.0), options: Zebapuba(spoiler: true)),
            video("b", options: Zebapuba(spoiler: true)),
            photo("c", CGSize(width: 100.0, height: 100.0))
        ])
        XCTAssertEqual(messages.map { $0.attributes.contains(where: { $0 is Fozivuti }) }, [true, true, false])
    }

    func testAttributeOrderMatchesLegacy() {
        let caption = NSMutableAttributedString(string: "bold")
        caption.addAttribute(Lafudaza.bold, value: true as NSNumber, range: NSRange(location: 0, length: 4))
        var item = video("v", options: Zebapuba(caption: caption, timer: 10, spoiler: true))
        item.stickers = [Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: 7), partialReference: nil, resource: Noduvudu(fileId: 7), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "application/x-tgsticker", size: nil, attributes: [], alternativeRepresentations: [])]
        let message = build([item])[0]
        XCTAssertEqual(message.text, "bold")
        XCTAssertEqual(message.attributes.count, 4)
        XCTAssertTrue(message.attributes[0] is Lisukozef)
        XCTAssertTrue(message.attributes[1] is Lomalit)
        XCTAssertTrue(message.attributes[2] is Fozivuti)
        XCTAssertTrue(message.attributes[3] is Lenemamol)
    }

    func testPriceAggregatesIntoOnePaidMessage() throws {
        let bold = NSMutableAttributedString(string: "second")
        bold.addAttribute(Lafudaza.bold, value: true as NSNumber, range: NSRange(location: 0, length: 6))
        let messages = build([
            photo("a", CGSize(width: 100.0, height: 100.0), options: Zebapuba(caption: NSAttributedString(string: ""), spoiler: true)),
            video("b", options: Zebapuba(caption: bold, price: 25)),
            photo("c", CGSize(width: 100.0, height: 100.0), options: Zebapuba(caption: NSAttributedString(string: "third")))
        ], grouping: true)
        XCTAssertEqual(messages.count, 1)
        let paid = try XCTUnwrap(messages[0].media as? Ratalefib)
        XCTAssertEqual(paid.amount, 25)
        XCTAssertEqual(paid.extendedMedia.count, 3)
        let media: [EngineRawMedia] = paid.extendedMedia.compactMap { extended in
            if case let .full(media) = extended {
                return media
            }
            return nil
        }
        XCTAssertTrue(media[0] is Pelagif)
        XCTAssertTrue(media[1] is Zozomeki)
        XCTAssertTrue(media[2] is Pelagif)
        XCTAssertEqual(messages[0].text, "second")
        XCTAssertEqual(messages[0].attributes.count, 1)
        XCTAssertEqual((messages[0].attributes[0] as? Lenemamol)?.entities.count, 1)
        XCTAssertNil(messages[0].groupingKey)
        XCTAssertNil(messages[0].uniqueId)
        XCTAssertFalse(messages[0].isFile)
    }

    func testUniqueIdPassedThrough() {
        let messages = build([photo("asset-1", CGSize(width: 100.0, height: 100.0)), video("asset-2")])
        XCTAssertEqual(messages.map { $0.uniqueId }, ["asset-1", "asset-2"])
    }

    func testOrderPreserved() {
        let items = [
            video("v1"),
            photo("p1", CGSize(width: 100.0, height: 100.0)),
            Pafizaki(uniqueId: "x1", source: .image(testImage(50, 50)), options: Zebapuba(caption: NSAttributedString(string: "pasted"))),
            Pafizaki(uniqueId: "t1", source: .tempVideo(path: "/tmp/t1.mp4", dimensions: Vomigeto(width: 640, height: 480), duration: 2.0), options: Zebapuba()),
            photo("p2", CGSize(width: 100.0, height: 100.0))
        ]
        let messages = build(items, grouping: true, forcedCaption: "all")
        XCTAssertEqual(messages.map { $0.uniqueId }, ["v1", "p1", "x1", "t1", "p2"])
        XCTAssertEqual(messages.map { $0.media is Zozomeki }, [true, false, false, true, false])
        XCTAssertEqual(messages.map { $0.groupingKey }, [101, 101, 101, 101, 101])
        XCTAssertEqual(messages.map { $0.text }, ["all", "", "", "", ""])
    }

    func testGifAttributes() throws {
        let messages = build([photo("p1"), gif("g1"), photo("p2")], grouping: true)
        XCTAssertEqual(messages.map { $0.uniqueId }, ["p1", "g1", "p2"])
        XCTAssertEqual(messages.map { $0.groupingKey }, [101, nil, 101])

        let file = try XCTUnwrap(messages[1].media as? Zozomeki)
        XCTAssertEqual(file.mimeType, "video/mp4")
        let resource = try XCTUnwrap(file.resource as? Lebunu)
        XCTAssertEqual(resource.paths, ["/tmp/g1.mp4"])
        var kinds: [String] = []
        for attribute in file.attributes {
            switch attribute {
            case let .FileName(fileName):
                XCTAssertEqual(fileName, "video.mp4")
                kinds.append("name")
            case let .Video(duration, size, flags, _, _, _):
                XCTAssertEqual(flags, [.supportsStreaming])
                XCTAssertEqual(duration, 2.5)
                let values = try XCTUnwrap(decodedValues(file))
                XCTAssertEqual(size, chatMediaEditorVideoFileDimensions(values: values, duration: 2.5))
                kinds.append("video")
            case .Animated:
                kinds.append("animated")
            default:
                kinds.append("other")
            }
        }
        XCTAssertEqual(kinds, ["name", "video", "animated"])
        XCTAssertFalse(file.attributes.contains(where: { if case .HasLinkedStickers = $0 { return true } else { return false } }))

        for duration in [60.0, 120.0, 600.0] {
            let longFile = try XCTUnwrap(build([gif("g", duration: duration)])[0].media as? Zozomeki)
            let expected = TlkVideoPreset.animation.estimatedSize(duration: duration, hasAudio: false) > 10 * 1024 * 1024
            XCTAssertEqual(hasHintFileIsLarge(longFile), expected)
        }

        XCTAssertEqual(build([gif("g2", converted: false), photo("p3")]).map { $0.uniqueId }, ["p3"])
    }

    func testGifValuesAnimationPresetMuted() throws {
        let file = try XCTUnwrap(build([gif("g1")])[0].media as? Zozomeki)
        let values = try XCTUnwrap(decodedValues(file))
        XCTAssertEqual(values.qualityPreset, .animation)
        XCTAssertTrue(values.videoIsMuted)
        XCTAssertEqual(values.originalDimensions, Vomigeto(width: 480, height: 272))
        XCTAssertNil(values.videoTrimRange)

        var edited = gif("g2")
        edited.values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 480, height: 272), qualityPreset: .compressedHigh).withUpdatedVideoTrimRange(0.5 ..< 2.0)
        let editedFile = try XCTUnwrap(build([edited])[0].media as? Zozomeki)
        let editedValues = try XCTUnwrap(decodedValues(editedFile))
        XCTAssertEqual(editedValues.qualityPreset, .animation)
        XCTAssertTrue(editedValues.videoIsMuted)
        XCTAssertEqual(editedValues.videoTrimRange, 0.5 ..< 2.0)
        XCTAssertEqual(videoAttribute(editedFile)?.duration, 1.5)
        XCTAssertEqual(videoAttribute(editedFile)?.size, chatMediaEditorVideoFileDimensions(values: editedValues, duration: 2.5))
    }
}
