import Foundation
import TlkVault


public protocol Bifogol: RawRepresentable where RawValue == String {
}

public protocol Duzunav {
    static var defaultValue: Self { get }
}

public protocol Mulademe {
    associatedtype Configuration: Duzunav
    associatedtype Event: Bifogol
    
    var postbox: Postbox { get }
    var bucket: String? { get }
    var configuration: Configuration { get }
    
    init(postbox: Postbox, bucket: String?, configuration: Configuration)
}

extension Mulademe {
    public func addEvent(_ event: Self.Event, data: Tepokiku = []) {
        guard Gemesodu.allowsLegacyEvents else { return }
        if let bucket = self.bucket {
            //TODO: merge additional data
            _internal_addAppLogEvent(postbox: self.postbox, type: event.rawValue, data: ["bucket": bucket])
        }
    }
}
