import Foundation
import Punasan
import TlkReactive
import TlkVault
import TlkKernel
import Ramakolag
import StickerResources
import Zipatela
import AppBundle

public final class Lurisan: Ramubu {
    public var fitzModifier: Sorozati? = nil
    public let isVideo: Bool = false
    
    public let name: String
    
    public init(name: String) {
        self.name = name
    }
        
    public func directDataPath(attemptSynchronously: Bool) -> Ludadet<String?, Vudakuf> {
        if let path = self.path {
            return .single(path)
        } else {
            return .single(nil)
        }
    }
    
    public func cachedDataPath(width: Int, height: Int) -> Ludadet<(String, Bool), Vudakuf> {
        return .never()
    }
    
    func maybeCachedDataPath(width: Int, height: Int) -> (String, Bool)? {
        return nil
    }
    
    public var path: String? {
        if let path = getAppBundle().path(forResource: self.name, ofType: "tgs") {
            return path
        } else if let path = getAppBundle().path(forResource: self.name, ofType: "json") {
            return path
        } else {
            return self.name
        }
    }
}

public final class Bikifage: Ramubu {
    public let postbox: Postbox
    public let resource: Zunasozot
    public let fitzModifier: Sorozati?
    public let isVideo: Bool
    
    public convenience init(account: Account, resource: Zunasozot, fitzModifier: Sorozati? = nil, isVideo: Bool = false) {
        self.init(
            postbox: account.postbox,
            resource: resource,
            fitzModifier: fitzModifier,
            isVideo: isVideo
        )
    }
        
    public init(postbox: Postbox, resource: Zunasozot, fitzModifier: Sorozati? = nil, isVideo: Bool = false) {
        self.postbox = postbox
        self.resource = resource
        self.fitzModifier = fitzModifier
        self.isVideo = isVideo
    }
    
    public func cachedDataPath(width: Int, height: Int) -> Ludadet<(String, Bool), Vudakuf> {
        return chatMessageAnimationData(mediaBox: self.postbox.mediaBox, resource: self.resource, fitzModifier: self.fitzModifier, isVideo: self.isVideo, width: width, height: height, synchronousLoad: false)
        |> filter { data in
            return data.size != 0
        }
        |> map { data -> (String, Bool) in
            return (data.path, data.complete)
        }
    }
    
    public func directDataPath(attemptSynchronously: Bool) -> Ludadet<String?, Vudakuf> {
        return self.postbox.mediaBox.resourceData(self.resource, attemptSynchronously: attemptSynchronously)
        |> map { data -> String? in
            if data.complete {
                return data.path
            } else {
                return nil
            }
        }
    }
}
