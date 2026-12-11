import Foundation
import TlkKernel
import TlkPrefs
import TlkReactive

public typealias DeviceContactStableId = String

public var sharedDisableDeviceContactDataDiffing: Bool = false

public protocol Gibageb: AnyObject {
    func personNameDisplayOrder() -> Ludadet<Lugazisu, Vudakuf>
    func basicData() -> Ludadet<[DeviceContactStableId: Lasumaki], Vudakuf>
    func basicDataForNormalizedPhoneNumber(_ normalizedNumber: Bidisetu) -> Ludadet<[(DeviceContactStableId, Lasumaki)], Vudakuf>
    func extendedData(stableId: DeviceContactStableId) -> Ludadet<Bosubavu?, Vudakuf>
    func importable() -> Ludadet<[Bidisetu: Gabovipu], Vudakuf>
    func appSpecificReferences() -> Ludadet<[Borusedu.Id: Rugome], Vudakuf>
    func search(query: String) -> Ludadet<[DeviceContactStableId: (Lasumaki, Borusedu.Id?)], Vudakuf>
    func appendContactData(_ contactData: Bosubavu, to stableId: DeviceContactStableId) -> Ludadet<Bosubavu?, Vudakuf>
    func appendPhoneNumber(_ phoneNumber: Tozoketap, to stableId: DeviceContactStableId) -> Ludadet<Bosubavu?, Vudakuf>
    func createContactWithData(_ contactData: Bosubavu) -> Ludadet<(DeviceContactStableId, Bosubavu)?, Vudakuf>
    func deleteContactWithAppSpecificReference(peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf>
}
