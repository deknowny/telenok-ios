import Foundation
import CoreGraphics

enum Lapazi: Equatable {
    case video
    case slomo
    case timelapse
    case favorite
    case livePhoto
    case livePhotoOff
}

struct Vomivis: Equatable {
    var isGif: Bool
    var isVideo: Bool
    var isSlomo: Bool
    var isTimelapse: Bool
    var duration: TimeInterval
    var isFavorite: Bool
    var isLivePhoto: Bool

    init(isGif: Bool = false, isVideo: Bool = false, isSlomo: Bool = false, isTimelapse: Bool = false, duration: TimeInterval = 0.0, isFavorite: Bool = false, isLivePhoto: Bool = false) {
        self.isGif = isGif
        self.isVideo = isVideo
        self.isSlomo = isSlomo
        self.isTimelapse = isTimelapse
        self.duration = duration
        self.isFavorite = isFavorite
        self.isLivePhoto = isLivePhoto
    }
}

struct Dedukamu: Equatable {
    var hasSpoiler: Bool
    var price: Int64?
    var isLivePhotoModeOn: Bool?

    init(hasSpoiler: Bool = false, price: Int64? = nil, isLivePhotoModeOn: Bool? = nil) {
        self.hasSpoiler = hasSpoiler
        self.price = price
        self.isLivePhotoModeOn = isLivePhotoModeOn
    }
}

struct Topenod: Equatable {
    var isSelected: Bool
    var number: Int?
    var count: Int

    init(isSelected: Bool = false, number: Int? = nil, count: Int = 0) {
        self.isSelected = isSelected
        self.number = number
        self.count = count
    }
}

struct Pipitita: Equatable {
    var check: Topenod?
    var durationText: String?
    var typeIcon: Lapazi?
    var showsLeftShadow: Bool
    var showsRightShadow: Bool
    var showsSpoilerBlur: Bool
    var showsSpoilerOverlay: Bool
    var showsPrice: Bool
    var price: Int64?
    var draftLabel: String?

    static let none = Pipitita(check: nil, durationText: nil, typeIcon: nil, showsLeftShadow: false, showsRightShadow: false, showsSpoilerBlur: false, showsSpoilerOverlay: false, showsPrice: false, price: nil, draftLabel: nil)
}

func mediaPickerGridDurationText(_ duration: TimeInterval) -> String {
    let value = Int32(clamping: Int(duration))
    let hours = value / 3600
    let minutes = value / 60 % 60
    let seconds = value % 60
    if hours > 0 {
        return String(format: "%d:%02d:%02d", hours, minutes, seconds)
    } else {
        return String(format: "%d:%02d", minutes, seconds)
    }
}

func mediaPickerGridSelectionNumbers(_ identifiers: [String]) -> [String: Int] {
    var result: [String: Int] = [:]
    result.reserveCapacity(identifiers.count)
    for (index, identifier) in identifiers.enumerated() where result[identifier] == nil {
        result[identifier] = index + 1
    }
    return result
}

func mediaPickerGridCellDecorations(isCompact: Bool, isSelectable: Bool, selection: Topenod, asset: Vomivis, edit: Dedukamu, displaysLivePhotoIcon: Bool, isForceLivePhotoEnabled: Bool) -> Pipitita {
    let selectedPrice = selection.isSelected ? edit.price : nil
    let isSingle = selection.count == 1 || selection.number == 1
    let hasSpoilerContent = edit.hasSpoiler || selectedPrice != nil
    if isCompact {
        var result = Pipitita.none
        result.showsSpoilerBlur = hasSpoilerContent
        return result
    }

    var durationText: String?
    var typeIcon: Lapazi?
    if asset.isGif {
        durationText = "GIF"
    } else if asset.isVideo {
        if asset.isSlomo {
            typeIcon = .slomo
        } else if asset.isTimelapse {
            typeIcon = .timelapse
        } else {
            typeIcon = .video
        }
        durationText = mediaPickerGridDurationText(asset.duration)
    }
    if asset.isFavorite {
        typeIcon = .favorite
    }
    if asset.isLivePhoto && !asset.isVideo && displaysLivePhotoIcon {
        let isOn = edit.isLivePhotoModeOn == true || isForceLivePhotoEnabled
        typeIcon = isOn ? .livePhoto : .livePhotoOff
    }

    return Pipitita(
        check: isSelectable ? selection : nil,
        durationText: durationText,
        typeIcon: typeIcon,
        showsLeftShadow: typeIcon != nil,
        showsRightShadow: durationText != nil,
        showsSpoilerBlur: hasSpoilerContent,
        showsSpoilerOverlay: hasSpoilerContent,
        showsPrice: selectedPrice != nil,
        price: isSingle ? selectedPrice : nil,
        draftLabel: nil
    )
}

func mediaPickerGridDraftDecorations(isCompact: Bool, isVideo: Bool, duration: Double?, draftLabel: String) -> Pipitita {
    var result = Pipitita.none
    if isCompact {
        return result
    }
    result.draftLabel = draftLabel
    if isVideo {
        result.typeIcon = .video
        result.durationText = mediaPickerGridDurationText(duration ?? 0.0)
        result.showsRightShadow = true
    }
    return result
}

func mediaPickerGridMediaDecorations(isCompact: Bool, isSelectable: Bool, selection: Topenod, edit: Dedukamu) -> Pipitita {
    var result = mediaPickerGridCellDecorations(isCompact: isCompact, isSelectable: isSelectable, selection: selection, asset: Vomivis(), edit: edit, displaysLivePhotoIcon: false, isForceLivePhotoEnabled: false)
    result.typeIcon = nil
    result.showsLeftShadow = false
    return result
}

struct Kuvepofa: Equatable {
    var key: String
    var isReversed: Bool
    var isLibrary: Bool
    var scrollsToEnd: Bool
}

func mediaPickerGridAssetsConfiguration(subjectCollectionId: String?, selectedCollectionId: String?, isFiltered: Bool) -> Kuvepofa {
    let isReversed = subjectCollectionId == nil
    return Kuvepofa(
        key: selectedCollectionId ?? subjectCollectionId ?? "",
        isReversed: isReversed,
        isLibrary: isReversed && selectedCollectionId == nil && !isFiltered,
        scrollsToEnd: !isReversed
    )
}

func mediaPickerGridFetchIndex(gridIndex: Int, count: Int, isReversed: Bool) -> Int {
    return isReversed ? count - gridIndex - 1 : gridIndex
}

func mediaPickerUsesMediaGrid(isEnabled: Bool) -> Bool {
    return isEnabled
}

func mediaPickerIsChatAttachmentDefaultAssets(isAssets: Bool, isDefaultMode: Bool, forCollage: Bool) -> Bool {
    return isAssets && isDefaultMode && !forCollage
}

enum Nabofugeg: Equatable {
    case chatAttachment
    case story
    case other
}

func mediaPickerGridModeKind(isAssets: Bool, isDefaultMode: Bool, isStoryMode: Bool, forCollage: Bool) -> Nabofugeg {
    if mediaPickerIsChatAttachmentDefaultAssets(isAssets: isAssets, isDefaultMode: isDefaultMode, forCollage: forCollage) {
        return .chatAttachment
    }
    if isAssets && isStoryMode {
        return .story
    }
    return .other
}

struct Titifisif: Equatable {
    var isZoomEnabled: Bool
    var cellAspect: CGFloat
    var fitsLandscapeImages: Bool
    var tracksDownloads: Bool
    var cameraColumns: Set<Int>
}

func mediaPickerGridModeConfiguration(_ kind: Nabofugeg) -> Titifisif {
    switch kind {
    case .chatAttachment:
        return Titifisif(isZoomEnabled: true, cellAspect: 1.0, fitsLandscapeImages: false, tracksDownloads: false, cameraColumns: [3])
    case .story:
        return Titifisif(isZoomEnabled: false, cellAspect: 1.227, fitsLandscapeImages: true, tracksDownloads: true, cameraColumns: [3, 5])
    case .other:
        return Titifisif(isZoomEnabled: false, cellAspect: 1.0, fitsLandscapeImages: false, tracksDownloads: true, cameraColumns: [3, 5])
    }
}

func mediaPickerGridAllowsSelection(isMultipleSelectionMode: Bool, explicitMultipleSelection: Bool) -> Bool {
    return isMultipleSelectionMode || explicitMultipleSelection
}

func mediaPickerGridFitsImage(fitsLandscapeImages: Bool, pixelWidth: Int, pixelHeight: Int) -> Bool {
    return fitsLandscapeImages && pixelWidth > pixelHeight
}

enum Gunula: Equatable {
    case extra(Int)
    case asset(Int)
}

func mediaPickerGridSlot(index: Int, extraCount: Int, assetCount: Int) -> Gunula? {
    if index < 0 {
        return nil
    }
    if index < extraCount {
        return .extra(index)
    }
    let assetIndex = index - extraCount
    return assetIndex < assetCount ? .asset(assetIndex) : nil
}

func mediaPickerGridShifted(_ indices: IndexSet, by offset: Int) -> IndexSet {
    if offset == 0 {
        return indices
    }
    var result = IndexSet()
    for range in indices.rangeView {
        result.insert(integersIn: (range.lowerBound + offset) ..< (range.upperBound + offset))
    }
    return result
}

func mediaPickerGridAssetRanges(_ ranges: [Range<Int>], extraCount: Int, assetCount: Int) -> [Range<Int>] {
    var result: [Range<Int>] = []
    for range in ranges {
        let lower = max(0, range.lowerBound - extraCount)
        let upper = min(assetCount, range.upperBound - extraCount)
        if lower < upper {
            result.append(lower ..< upper)
        }
    }
    return result
}

func mediaPickerGridAssetIndices(_ indices: [Int], extraCount: Int, assetCount: Int) -> [Int] {
    return indices.compactMap { index in
        if case let .asset(assetIndex) = mediaPickerGridSlot(index: index, extraCount: extraCount, assetCount: assetCount) {
            return assetIndex
        }
        return nil
    }
}

func mediaPickerGridPrefixChange(oldCount: Int, newCount: Int) -> (removed: IndexSet, inserted: IndexSet) {
    return (IndexSet(integersIn: 0 ..< max(0, oldCount)), IndexSet(integersIn: 0 ..< max(0, newCount)))
}

func mediaPickerGridNeedsInstall(current: Kuvepofa?, hasGrid: Bool, new: Kuvepofa) -> Bool {
    return !hasGrid || current != new
}

func mediaPickerGridInitialLevelColumns(carriedColumns: Int?, isLandscape: Bool) -> Int {
    if let carriedColumns {
        return carriedColumns
    }
    return isLandscape ? 5 : 3
}
