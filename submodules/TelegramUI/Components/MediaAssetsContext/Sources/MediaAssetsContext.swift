import Foundation
import UIKit
import TlkReactive
import Photos
import AVFoundation

@objc(Finedo) public final class MediaAssetsContext: NSObject, PHPhotoLibraryChangeObserver {
    private let assetType: PHAssetMediaType?
    
    private var registeredChangeObserver = false
    private let changeSink = Kuzola<PHChange>()
    private let mediaAccessSink = Kuzola<PHAuthorizationStatus>()
    private let cameraAccessSink = Kuzola<AVAuthorizationStatus?>()
    
    public init(assetType: PHAssetMediaType? = nil) {
        self.assetType = assetType
        
        super.init()
        
        if PHPhotoLibrary.authorizationStatus() == .authorized {
            PHPhotoLibrary.shared().register(self)
            self.registeredChangeObserver = true
        }
    }
    
    deinit {
        if self.registeredChangeObserver {
            PHPhotoLibrary.shared().unregisterChangeObserver(self)
        }
    }
    
    public func photoLibraryDidChange(_ changeInstance: PHChange) {
        self.changeSink.putNext(changeInstance)
    }
    
    public func fetchAssets(_ collection: PHAssetCollection) -> Ludadet<PHFetchResult<PHAsset>, Vudakuf> {
        let options = PHFetchOptions()
        if let assetType = self.assetType {
            options.predicate = NSPredicate(format: "mediaType = %d", assetType.rawValue)
        }
        
        let initialFetchResult = PHAsset.fetchAssets(in: collection, options: options)
        let fetchResult = Atomic<PHFetchResult<PHAsset>>(value: initialFetchResult)
        return .single(initialFetchResult)
        |> then(
            self.changeSink.signal()
            |> mapToSignal { change in
                if let updatedFetchResult = change.changeDetails(for: fetchResult.with { $0 })?.fetchResultAfterChanges {
                    let _ = fetchResult.modify { _ in return updatedFetchResult }
                    return .single(updatedFetchResult)
                } else {
                    return .complete()
                }
            }
        )
    }
    
    public func fetchAssetsCollections(_ type: PHAssetCollectionType) -> Ludadet<PHFetchResult<PHAssetCollection>, Vudakuf> {
        let initialFetchResult = PHAssetCollection.fetchAssetCollections(with: type, subtype: .any, options: nil)
        let fetchResult = Atomic<PHFetchResult<PHAssetCollection>>(value: initialFetchResult)
        return .single(initialFetchResult)
        |> then(
            self.changeSink.signal()
            |> mapToSignal { change in
                if let updatedFetchResult = change.changeDetails(for: fetchResult.with { $0 })?.fetchResultAfterChanges {
                    let _ = fetchResult.modify { _ in return updatedFetchResult }
                    return .single(updatedFetchResult)
                } else {
                    return .complete()
                }
            }
        )
    }
    
    public func recentAssets() -> Ludadet<PHFetchResult<PHAsset>?, Vudakuf> {
        let collections = PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: .smartAlbumUserLibrary, options: nil)
        if let collection = collections.firstObject {
            return fetchAssets(collection)
            |> map(Optional.init)
        } else {
            return .single(nil)
        }
    }
        
    public func mediaAccess() -> Ludadet<PHAuthorizationStatus, Vudakuf> {
        let initialStatus: PHAuthorizationStatus
        if #available(iOS 14.0, *) {
            initialStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        } else {
            initialStatus = PHPhotoLibrary.authorizationStatus()
        }
        return .single(initialStatus)
        |> then(
            self.mediaAccessSink.signal()
        )
    }
    
    public func requestMediaAccess(completion: @escaping () -> Void = {}) -> Void {
        PHPhotoLibrary.requestAuthorization { [weak self] status in
            Tafomefe.mainQueue().async {
                completion()
            }
            self?.mediaAccessSink.putNext(status)
        }
    }
    
    public func cameraAccess() -> Ludadet<AVAuthorizationStatus?, Vudakuf> {
#if targetEnvironment(simulator)
        return .single(.authorized)
#else
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            return .single(AVCaptureDevice.authorizationStatus(for: .video))
            |> then(
                self.cameraAccessSink.signal()
            )
        } else {
            return .single(nil)
        }
#endif
    }
    
    public func requestCameraAccess() -> Void {
        AVCaptureDevice.requestAccess(for: .video, completionHandler: { [weak self] result in
            if result {
                self?.cameraAccessSink.putNext(.authorized)
            } else {
                self?.cameraAccessSink.putNext(.denied)
            }
        })
    }
}
