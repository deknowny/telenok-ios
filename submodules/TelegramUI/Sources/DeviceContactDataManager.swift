import Foundation
import TlkReactive
import TlkKernel
import Contacts
import TlkPrefs
import Vibotez
import TlkAccountHub
import Vavutale
import TlkAccountHub

// Replaced the ObjC ContactsHelper module (two NSObject result classes and two C functions); old:
// submodules/ContactsHelper@e1544f03f7 (telenok-main). CNContactStore's enumeratorFor…:error: methods are
// NS_SWIFT_UNAVAILABLE, so their implementation is called directly; the result is +0 (Cocoa naming).
private struct TlkContactsFetchState {
    let stateToken: Data?
}

private typealias TlkContactsEnumeratorIMP = @convention(c) (CNContactStore, Selector, AnyObject, AutoreleasingUnsafeMutablePointer<NSError?>?) -> Unmanaged<AnyObject>?

private func tlkEnumerateContactStore(_ store: CNContactStore, _ selectorName: String, _ request: AnyObject, _ each: (AnyObject) -> Void) -> TlkContactsFetchState? {
    let selector = NSSelectorFromString(selectorName)
    guard let method = class_getInstanceMethod(CNContactStore.self, selector) else {
        return nil
    }
    let implementation = unsafeBitCast(method_getImplementation(method), to: TlkContactsEnumeratorIMP.self)
    var error: NSError?
    guard let fetchResult = implementation(store, selector, request, &error)?.takeUnretainedValue() as? NSObject else {
        return TlkContactsFetchState(stateToken: nil)
    }
    if let enumerator = fetchResult.value(forKey: "value") as? NSEnumerator {
        while let item = enumerator.nextObject() {
            each(item as AnyObject)
        }
    }
    return TlkContactsFetchState(stateToken: fetchResult.value(forKey: "currentHistoryToken") as? Data)
}

private func tlkEnumerateContactChanges(_ store: CNContactStore, _ request: CNChangeHistoryFetchRequest, _ visitor: CNChangeHistoryEventVisitor) -> TlkContactsFetchState? {
    return tlkEnumerateContactStore(store, "enumeratorForChangeHistoryFetchRequest:error:", request, { item in
        (item as? CNChangeHistoryEvent)?.accept(visitor)
    })
}

private func tlkEnumerateContacts(_ store: CNContactStore, _ request: CNContactFetchRequest, _ onContact: (CNContact) -> Void) -> TlkContactsFetchState? {
    return tlkEnumerateContactStore(store, "enumeratorForContactFetchRequest:error:", request, { item in
        if let contact = item as? CNContact {
            onContact(contact)
        }
    })
}

private protocol Zodenemo {
    func personNameDisplayOrder() -> Lugazisu
    func getExtendedContactData(stableId: DeviceContactStableId) -> Bosubavu?
    func appendContactData(_ contactData: Bosubavu, to stableId: DeviceContactStableId) -> Bosubavu?
    func appendPhoneNumber(_ phoneNumber: Tozoketap, to stableId: DeviceContactStableId) -> Bosubavu?
    func createContactWithData(_ contactData: Bosubavu) -> (DeviceContactStableId, Bosubavu)?
    func deleteContactWithAppSpecificReference(peerId: Borusedu.Id)
}

private final class Vimivu: Zodenemo {
    let queue: Tafomefe
    let accountManager: Dagotudol<Pezivosos>
    let store = CNContactStore()
    var updateHandle: NSObjectProtocol?
    var currentContacts: [DeviceContactStableId: Lasumaki] = [:]
    var currentAppSpecificReferences: [Borusedu.Id: Rugome] = [:]
    
    private var retrieveContactsDisposable: Zinetu?
    
    init(queue: Tafomefe, accountManager: Dagotudol<Pezivosos>, updated: @escaping ([DeviceContactStableId: Lasumaki]) -> Void, appSpecificReferencesUpdated: @escaping ([Borusedu.Id: Rugome]) -> Void) {
        self.queue = queue
        self.accountManager = accountManager
        
        self.retrieveContactsDisposable?.dispose()
        self.retrieveContactsDisposable = (self.retrieveContacts()
        |> deliverOn(self.queue)).startStrict(next: { [weak self] contacts, references in
            guard let self else {
                return
            }
            
            self.currentContacts = contacts
            self.currentAppSpecificReferences = references
            updated(self.currentContacts)
            appSpecificReferencesUpdated(self.currentAppSpecificReferences)
            let handle = NotificationCenter.default.addObserver(forName: NSNotification.Name.CNContactStoreDidChange, object: nil, queue: nil, using: { [weak self] _ in
                queue.async {
                    guard let self else {
                        return
                    }
                    self.retrieveContactsDisposable?.dispose()
                    self.retrieveContactsDisposable = (self.retrieveContacts()
                    |> deliverOn(self.queue)).startStrict(next: { [weak self] contacts, references in
                        guard let self else {
                            return
                        }
                        
                        if self.currentContacts != contacts {
                            self.currentContacts = contacts
                            updated(self.currentContacts)
                        }
                        if self.currentAppSpecificReferences != references {
                            self.currentAppSpecificReferences = references
                            appSpecificReferencesUpdated(self.currentAppSpecificReferences)
                        }
                    })
                }
            })
            self.updateHandle = handle
        })
    }
    
    deinit {
        self.retrieveContactsDisposable?.dispose()
        if let updateHandle = self.updateHandle {
            NotificationCenter.default.removeObserver(updateHandle)
        }
    }
    
    private func retrieveContacts() -> Ludadet<([DeviceContactStableId: Lasumaki], [Borusedu.Id: Rugome]), Vudakuf> {
        return self.accountManager.transaction { transaction -> Zugivo? in
            return transaction.getSharedData(Giteli.deviceContacts)?.get(Zugivo.self)
        }
        |> deliverOn(self.queue)
        |> map { currentData -> ([DeviceContactStableId: Lasumaki], [Borusedu.Id: Rugome]) in
            if let currentData, let stateToken = currentData.stateToken, !sharedDisableDeviceContactDataDiffing {
                final class ChangeVisitor: NSObject, CNChangeHistoryEventVisitor {
                    let onDropEverything: () -> Void
                    let onAdd: (CNContact) -> Void
                    let onUpdate: (CNContact) -> Void
                    let onDelete: (String) -> Void
                    
                    init(onDropEverything: @escaping () -> Void, onAdd: @escaping (CNContact) -> Void, onUpdate: @escaping (CNContact) -> Void, onDelete: @escaping (String) -> Void) {
                        self.onDropEverything = onDropEverything
                        self.onAdd = onAdd
                        self.onUpdate = onUpdate
                        self.onDelete = onDelete
                        
                        super.init()
                    }
                    
                    func visit(_ event: CNChangeHistoryDropEverythingEvent) {
                        self.onDropEverything()
                    }
                    
                    func visit(_ event: CNChangeHistoryAddContactEvent) {
                        self.onAdd(event.contact)
                    }
                    
                    func visit(_ event: CNChangeHistoryUpdateContactEvent) {
                        self.onUpdate(event.contact)
                    }
                    
                    func visit(_ event: CNChangeHistoryDeleteContactEvent) {
                        self.onDelete(event.contactIdentifier)
                    }
                }
                
                let changeRequest = CNChangeHistoryFetchRequest()
                changeRequest.startingToken = stateToken
                changeRequest.additionalContactKeyDescriptors = [
                    CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
                    CNContactPhoneNumbersKey as CNKeyDescriptor,
                    CNContactUrlAddressesKey as CNKeyDescriptor
                ]
                
                var contacts: [DeviceContactStableId: Lasumaki] = currentData.contacts
                var peerContactReferences: [Borusedu.Id: String] = currentData.peerContactReferences
                var reverseTelegramReferences: [String: Set<Borusedu.Id>] = [:]
                for (peerId, id) in peerContactReferences {
                    if reverseTelegramReferences[id] == nil {
                        reverseTelegramReferences[id] = Set()
                    }
                    reverseTelegramReferences[id]?.insert(peerId)
                }
                
                let visitor = ChangeVisitor(
                    onDropEverything: {
                        contacts.removeAll()
                        peerContactReferences.removeAll()
                        reverseTelegramReferences.removeAll()
                    },
                    onAdd: { contact in
                        let stableIdAndContact = Vimivu.parseContact(contact)
                        contacts[stableIdAndContact.0] = stableIdAndContact.1
                        for address in contact.urlAddresses {
                            if address.label == "Telegram", let peerId = parseAppSpecificContactReference(address.value as String) {
                                peerContactReferences[peerId] = stableIdAndContact.0
                                if reverseTelegramReferences[stableIdAndContact.0] == nil {
                                    reverseTelegramReferences[stableIdAndContact.0] = Set()
                                }
                                reverseTelegramReferences[stableIdAndContact.0]?.insert(peerId)
                            }
                        }
                    },
                    onUpdate: { contact in
                        let stableIdAndContact = Vimivu.parseContact(contact)
                        contacts[stableIdAndContact.0] = stableIdAndContact.1
                        for address in contact.urlAddresses {
                            if address.label == "Telegram", let peerId = parseAppSpecificContactReference(address.value as String) {
                                peerContactReferences[peerId] = stableIdAndContact.0
                                peerContactReferences[peerId] = stableIdAndContact.0
                                if reverseTelegramReferences[stableIdAndContact.0] == nil {
                                    reverseTelegramReferences[stableIdAndContact.0] = Set()
                                }
                                reverseTelegramReferences[stableIdAndContact.0]?.insert(peerId)
                            }
                        }
                    },
                    onDelete: { contactId in
                        contacts.removeValue(forKey: contactId)
                        if let peerIds = reverseTelegramReferences[contactId] {
                            for peerId in peerIds {
                                peerContactReferences.removeValue(forKey: peerId)
                            }
                            reverseTelegramReferences.removeValue(forKey: contactId)
                        }
                    }
                )
                
                let resultState = tlkEnumerateContactChanges(self.store, changeRequest, visitor)
                
                let _ = self.accountManager.transaction({ transaction -> Void in
                    transaction.updateSharedData(Giteli.deviceContacts, { _ in
                        return EnginePreferencesEntry(Zugivo(
                            contacts: contacts, peerContactReferences: peerContactReferences, stateToken: resultState?.stateToken))
                    })
                }).startStandalone()
                
                var references: [Borusedu.Id: Rugome] = [:]
                for (peerId, id) in peerContactReferences {
                    if let basicData = contacts[id] {
                        references[peerId] = Rugome(stableId: id, basicData: basicData)
                    }
                }
                
                return (contacts, references)
            } else {
                let keysToFetch: [CNKeyDescriptor] = [
                    CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
                    CNContactPhoneNumbersKey as CNKeyDescriptor,
                    CNContactUrlAddressesKey as CNKeyDescriptor
                ]
                
                let request = CNContactFetchRequest(keysToFetch: keysToFetch)
                request.unifyResults = true
                
                var contacts: [String: Lasumaki] = [:]
                var peerContactReferences: [Borusedu.Id: String] = [:]
                let resultState = tlkEnumerateContacts(self.store, request, { contact in
                    let stableIdAndContact = Vimivu.parseContact(contact)
                    contacts[stableIdAndContact.0] = stableIdAndContact.1
                    for address in contact.urlAddresses {
                        if address.label == "Telegram", let peerId = parseAppSpecificContactReference(address.value as String) {
                            peerContactReferences[peerId] = stableIdAndContact.0
                        }
                    }
                })
                
                let _ = self.accountManager.transaction({ transaction -> Void in
                    transaction.updateSharedData(Giteli.deviceContacts, { _ in
                        return EnginePreferencesEntry(Zugivo(
                            contacts: contacts, peerContactReferences: peerContactReferences, stateToken: resultState?.stateToken))
                    })
                }).startStandalone()
                
                var references: [Borusedu.Id: Rugome] = [:]
                for (peerId, id) in peerContactReferences {
                    if let basicData = contacts[id] {
                        references[peerId] = Rugome(stableId: id, basicData: basicData)
                    }
                }
                
                return (contacts, references)
            }
        }
    }
    
    private static func parseContact(_ contact: CNContact) -> (DeviceContactStableId, Lasumaki) {
        var phoneNumbers: [Tozoketap] = []
        for number in contact.phoneNumbers {
            phoneNumbers.append(Tozoketap(label: number.label ?? "", value: number.value.stringValue))
        }
        return (contact.identifier, Lasumaki(firstName: contact.givenName, lastName: contact.familyName, phoneNumbers: phoneNumbers))
    }
    
    func personNameDisplayOrder() -> Lugazisu {
        switch CNContactFormatter.nameOrder(for: CNContact()) {
            case .givenNameFirst:
                return .firstLast
            default:
                return .lastFirst
        }
    }
    
    func getExtendedContactData(stableId: DeviceContactStableId) -> Bosubavu? {
        let keysToFetch: [CNKeyDescriptor] = [
            CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor,
            CNContactBirthdayKey as CNKeyDescriptor,
            CNContactSocialProfilesKey as CNKeyDescriptor,
            CNContactInstantMessageAddressesKey as CNKeyDescriptor,
            CNContactPostalAddressesKey as CNKeyDescriptor,
            CNContactUrlAddressesKey as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactJobTitleKey as CNKeyDescriptor,
            CNContactDepartmentNameKey as CNKeyDescriptor
        ]
        
        guard let contact = try? self.store.unifiedContact(withIdentifier: stableId, keysToFetch: keysToFetch) else {
            return nil
        }
        
        return Bosubavu(contact: contact)
    }
    
    func appendContactData(_ contactData: Bosubavu, to stableId: DeviceContactStableId) -> Bosubavu? {
        let keysToFetch: [CNKeyDescriptor] = [
            CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor,
            CNContactBirthdayKey as CNKeyDescriptor,
            CNContactSocialProfilesKey as CNKeyDescriptor,
            CNContactInstantMessageAddressesKey as CNKeyDescriptor,
            CNContactPostalAddressesKey as CNKeyDescriptor,
            CNContactUrlAddressesKey as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactJobTitleKey as CNKeyDescriptor,
            CNContactDepartmentNameKey as CNKeyDescriptor
        ]
        
        guard let current = try? self.store.unifiedContact(withIdentifier: stableId, keysToFetch: keysToFetch) else {
            return nil
        }
        
        let contact = contactData.asMutableCNContact()
        
        let mutableContact = current.mutableCopy() as! CNMutableContact
        mutableContact.givenName = contact.givenName
        mutableContact.familyName = contact.familyName
        
        var phoneNumbers = mutableContact.phoneNumbers
        for phoneNumber in contact.phoneNumbers.reversed() {
            var found = false
            inner: for n in phoneNumbers {
                if n.value.stringValue == phoneNumber.value.stringValue {
                    found = true
                    break inner
                }
            }
            if !found {
                phoneNumbers.insert(phoneNumber, at: 0)
            }
        }
        mutableContact.phoneNumbers = phoneNumbers
        
        var urlAddresses = mutableContact.urlAddresses
        for urlAddress in contact.urlAddresses.reversed() {
            var found = false
            inner: for n in urlAddresses {
                if n.value.isEqual(urlAddress.value) {
                    found = true
                    break inner
                }
            }
            if !found {
                urlAddresses.insert(urlAddress, at: 0)
            }
        }
        mutableContact.urlAddresses = urlAddresses
        
        var emailAddresses = mutableContact.emailAddresses
        for emailAddress in contact.emailAddresses.reversed() {
            var found = false
            inner: for n in emailAddresses {
                if n.value.isEqual(emailAddress.value) {
                    found = true
                    break inner
                }
            }
            if !found {
                emailAddresses.insert(emailAddress, at: 0)
            }
        }
        mutableContact.emailAddresses = emailAddresses
        
        var postalAddresses = mutableContact.postalAddresses
        for postalAddress in contact.postalAddresses.reversed() {
            var found = false
            inner: for n in postalAddresses {
                if n.value.isEqual(postalAddress.value) {
                    found = true
                    break inner
                }
            }
            if !found {
                postalAddresses.insert(postalAddress, at: 0)
            }
        }
        mutableContact.postalAddresses = postalAddresses
        
        if contact.birthday != nil {
            mutableContact.birthday = contact.birthday
        }
        
        var socialProfiles = mutableContact.socialProfiles
        for socialProfile in contact.socialProfiles.reversed() {
            var found = false
            inner: for n in socialProfiles {
                if n.value.username.lowercased() == socialProfile.value.username.lowercased() && n.value.service.lowercased() == socialProfile.value.service.lowercased() {
                    found = true
                    break inner
                }
            }
            if !found {
                socialProfiles.insert(socialProfile, at: 0)
            }
        }
        mutableContact.socialProfiles = socialProfiles
        
        var instantMessageAddresses = mutableContact.instantMessageAddresses
        for instantMessageAddress in contact.instantMessageAddresses.reversed() {
            var found = false
            inner: for n in instantMessageAddresses {
                if n.value.isEqual(instantMessageAddress.value) {
                    found = true
                    break inner
                }
            }
            if !found {
                instantMessageAddresses.insert(instantMessageAddress, at: 0)
            }
        }
        mutableContact.instantMessageAddresses = instantMessageAddresses
        
        let saveRequest = CNSaveRequest()
        saveRequest.update(mutableContact)
        let _ = try? self.store.execute(saveRequest)
        
        return Bosubavu(contact: mutableContact)
    }
    
    func appendPhoneNumber(_ phoneNumber: Tozoketap, to stableId: DeviceContactStableId) -> Bosubavu? {
        let keysToFetch: [CNKeyDescriptor] = [
            CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor,
            CNContactBirthdayKey as CNKeyDescriptor,
            CNContactSocialProfilesKey as CNKeyDescriptor,
            CNContactInstantMessageAddressesKey as CNKeyDescriptor,
            CNContactPostalAddressesKey as CNKeyDescriptor,
            CNContactUrlAddressesKey as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactJobTitleKey as CNKeyDescriptor,
            CNContactDepartmentNameKey as CNKeyDescriptor
        ]
        
        guard let current = try? self.store.unifiedContact(withIdentifier: stableId, keysToFetch: keysToFetch) else {
            return nil
        }
        
        let mutableContact = current.mutableCopy() as! CNMutableContact
        
        var phoneNumbers = mutableContact.phoneNumbers
        let appendPhoneNumbers: [CNLabeledValue<CNPhoneNumber>] = [CNLabeledValue<CNPhoneNumber>(label: phoneNumber.label, value: CNPhoneNumber(stringValue: phoneNumber.value))]
        for appendPhoneNumber in appendPhoneNumbers {
            var found = false
            inner: for n in phoneNumbers {
                if n.value.stringValue == appendPhoneNumber.value.stringValue {
                    found = true
                    break inner
                }
            }
            if !found {
                phoneNumbers.insert(appendPhoneNumber, at: 0)
            }
        }
        mutableContact.phoneNumbers = phoneNumbers
        
        let saveRequest = CNSaveRequest()
        saveRequest.update(mutableContact)
        let _ = try? self.store.execute(saveRequest)
        
        return Bosubavu(contact: mutableContact)
    }
    
    func createContactWithData(_ contactData: Bosubavu) -> (DeviceContactStableId, Bosubavu)? {
        let saveRequest = CNSaveRequest()
        let mutableContact = contactData.asMutableCNContact()
        saveRequest.add(mutableContact, toContainerWithIdentifier: nil)
        let _ = try? self.store.execute(saveRequest)
        
        return (mutableContact.identifier, contactData)
    }
    
    func deleteContactWithAppSpecificReference(peerId: Borusedu.Id) {
        guard let reference = self.currentAppSpecificReferences[peerId] else {
            return
        }
        guard let current = try? self.store.unifiedContact(withIdentifier: reference.stableId, keysToFetch: []) else {
            return
        }
        
        let saveRequest = CNSaveRequest()
            saveRequest.delete(current.mutableCopy() as! CNMutableContact)
        let _ = try? self.store.execute(saveRequest)
    }
}

private final class Dimazozuf {
    var value: Bosubavu?
    let subscribers = TlkSignalBag<(Bosubavu) -> Void>()
}

private final class Gagureraf {
    var value: [(DeviceContactStableId, Lasumaki)]
    let subscribers = TlkSignalBag<([(DeviceContactStableId, Lasumaki)]) -> Void>()
    
    init(value: [(DeviceContactStableId, Lasumaki)]) {
        self.value = value
    }
}

private final class Nuvoduf {
    private let queue: Tafomefe
    private let accountManager: Dagotudol<Pezivosos>
    
    private var accessInitialized = false
    
    private var dataContext: Zodenemo?
    let personNameDisplayOrder = Ketoni<Lugazisu>()
    private var extendedContexts: [DeviceContactStableId: Dimazozuf] = [:]
    
    private var stableIdToBasicContactData: [DeviceContactStableId: Lasumaki] = [:]
    private var normalizedPhoneNumberToStableId: [Bidisetu: [DeviceContactStableId]] = [:]
    private var appSpecificReferences: [Borusedu.Id: Rugome] = [:]
    private var stableIdToAppSpecificReference: [DeviceContactStableId: Borusedu.Id] = [:]
    
    private var importableContacts: [Bidisetu: Gabovipu] = [:]
    
    private var accessDisposable: Zinetu?
    private let dataDisposable = Kuzapedu()
    
    private let basicDataSubscribers = TlkSignalBag<([DeviceContactStableId: Lasumaki]) -> Void>()
    private var basicDataForNormalizedNumberContexts: [Bidisetu: Gagureraf] = [:]
    private let importableContactsSubscribers = TlkSignalBag<([Bidisetu: Gabovipu]) -> Void>()
    private let appSpecificReferencesSubscribers = TlkSignalBag<([Borusedu.Id: Rugome]) -> Void>()
    
    init(queue: Tafomefe, accountManager: Dagotudol<Pezivosos>) {
        self.queue = queue
        self.accountManager = accountManager
        self.accessDisposable = (DeviceAccess.authorizationStatus(subject: .contacts)
        |> delay(2.0, queue: .mainQueue())
        |> deliverOn(self.queue)).startStrict(next: { [weak self] authorizationStatus in
            guard let strongSelf = self, authorizationStatus != .notDetermined else {
                return
            }
            strongSelf.accessInitialized = true
            if authorizationStatus == .allowed {
                let dataContext = Vimivu(queue: strongSelf.queue, accountManager: strongSelf.accountManager, updated: { stableIdToBasicContactData in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.updateAll(stableIdToBasicContactData)
                }, appSpecificReferencesUpdated: { appSpecificReferences in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.updateAppSpecificReferences(appSpecificReferences: appSpecificReferences)
                })
                strongSelf.dataContext = dataContext
                strongSelf.personNameDisplayOrder.set(dataContext.personNameDisplayOrder())
            } else {
                strongSelf.updateAll([:])
            }
        })
    }
    
    deinit {
        self.accessDisposable?.dispose()
    }
    
    private func updateAll(_ stableIdToBasicContactData: [DeviceContactStableId: Lasumaki]) {
        self.stableIdToBasicContactData = stableIdToBasicContactData
        var normalizedPhoneNumberToStableId: [Bidisetu: [DeviceContactStableId]] = [:]
        for (stableId, basicData) in self.stableIdToBasicContactData {
            for phoneNumber in basicData.phoneNumbers {
                let normalizedPhoneNumber = Bidisetu(rawValue: formatPhoneNumber(phoneNumber.value))
                if normalizedPhoneNumberToStableId[normalizedPhoneNumber] == nil {
                    normalizedPhoneNumberToStableId[normalizedPhoneNumber] = []
                }
                normalizedPhoneNumberToStableId[normalizedPhoneNumber]!.append(stableId)
            }
        }
        self.normalizedPhoneNumberToStableId = normalizedPhoneNumberToStableId
        for f in self.basicDataSubscribers.copyItems() {
            f(self.stableIdToBasicContactData)
        }
        
        for (normalizedNumber, context) in self.basicDataForNormalizedNumberContexts {
            var value: [(DeviceContactStableId, Lasumaki)] = []
            if let ids = self.normalizedPhoneNumberToStableId[normalizedNumber] {
                for id in ids {
                    if let basicData = self.stableIdToBasicContactData[id] {
                        value.append((id, basicData))
                    }
                }
            }
            
            var updated = false
            if value.count != context.value.count {
                updated = true
            } else {
                for i in 0 ..< value.count {
                    if value[i].0 != context.value[i].0 || value[i].1 != context.value[i].1 {
                        updated = true
                        break
                    }
                }
            }
            
            if updated {
                context.value = value
                for f in context.subscribers.copyItems() {
                    f(value)
                }
            }
        }
        
        var importableContactData: [String: (DeviceContactStableId, Gabovipu)] = [:]
        for (stableId, basicData) in self.stableIdToBasicContactData {
            for phoneNumber in basicData.phoneNumbers {
                var replace = false
                var currentLocalIdentifiers: [String] = []
                if let current = importableContactData[phoneNumber.value] {
                    if stableId < current.0 {
                        replace = true
                        currentLocalIdentifiers = current.1.localIdentifiers
                    }
                } else {
                    replace = true
                }
                if replace {
                    if !currentLocalIdentifiers.contains(stableId) {
                        currentLocalIdentifiers.append(stableId)
                    }
                    importableContactData[phoneNumber.value] = (stableId, Gabovipu(firstName: basicData.firstName, lastName: basicData.lastName, localIdentifiers: currentLocalIdentifiers))
                }
            }
        }
        var importabledContacts: [Bidisetu: Gabovipu] = [:]
        for (number, data) in importableContactData {
            importabledContacts[Bidisetu(rawValue: number)] = data.1
        }
        self.importableContacts = importabledContacts
        for f in self.importableContactsSubscribers.copyItems() {
            f(importableContacts)
        }
    }
    
    private func updateAppSpecificReferences(appSpecificReferences: [Borusedu.Id: Rugome]) {
        self.appSpecificReferences = appSpecificReferences
        var stableIdToAppSpecificReference: [DeviceContactStableId: Borusedu.Id] = [:]
        for (peerId, value) in appSpecificReferences {
            stableIdToAppSpecificReference[value.stableId] = peerId
        }
        self.stableIdToAppSpecificReference = stableIdToAppSpecificReference
        for f in self.appSpecificReferencesSubscribers.copyItems() {
            f(appSpecificReferences)
        }
    }
    
    func basicData(updated: @escaping ([DeviceContactStableId: Lasumaki]) -> Void) -> Zinetu {
        let queue = self.queue
        
        let index = self.basicDataSubscribers.add({ data in
            updated(data)
        })
        
        updated(self.stableIdToBasicContactData)
        
        return Zelemefa { [weak self] in
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                strongSelf.basicDataSubscribers.remove(index)
            }
        }
    }
    
    func basicDataForNormalizedPhoneNumber(_ normalizedNumber: Bidisetu, updated: @escaping ([(DeviceContactStableId, Lasumaki)]) -> Void) -> Zinetu {
        let queue = self.queue
        let context: Gagureraf
        if let current = self.basicDataForNormalizedNumberContexts[normalizedNumber] {
            context = current
        } else {
            var value: [(DeviceContactStableId, Lasumaki)] = []
            if let ids = self.normalizedPhoneNumberToStableId[normalizedNumber] {
                for id in ids {
                    if let basicData = self.stableIdToBasicContactData[id] {
                        value.append((id, basicData))
                    }
                }
            }
            context = Gagureraf(value: value)
            self.basicDataForNormalizedNumberContexts[normalizedNumber] = context
        }
        updated(context.value)
        let index = context.subscribers.add({ value in
            updated(value)
        })
        return Zelemefa { [weak self, weak context] in
            queue.async {
                if let strongSelf = self, let foundContext = strongSelf.basicDataForNormalizedNumberContexts[normalizedNumber], foundContext === context {
                    foundContext.subscribers.remove(index)
                    if foundContext.subscribers.isEmpty {
                        strongSelf.basicDataForNormalizedNumberContexts.removeValue(forKey: normalizedNumber)
                    }
                }
            }
        }
    }
    
    func extendedData(stableId: String, updated: @escaping (Bosubavu?) -> Void) -> Zinetu {
        let current = self.dataContext?.getExtendedContactData(stableId: stableId)
        updated(current)
        
        return Zelemefa {
        }
    }
    
    func importable(updated: @escaping ([Bidisetu: Gabovipu]) -> Void) -> Zinetu {
        let queue = self.queue
        
        let index = self.importableContactsSubscribers.add({ data in
            updated(data)
        })
        if self.accessInitialized {
            updated(self.importableContacts)
        }
        
        return Zelemefa { [weak self] in
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                strongSelf.importableContactsSubscribers.remove(index)
            }
        }
    }
    
    func appSpecificReferences(updated: @escaping ([Borusedu.Id: Rugome]) -> Void) -> Zinetu {
        let queue = self.queue
        
        let index = self.appSpecificReferencesSubscribers.add({ data in
            updated(data)
        })
        if self.accessInitialized {
            updated(self.appSpecificReferences)
        }
        
        return Zelemefa { [weak self] in
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                strongSelf.appSpecificReferencesSubscribers.remove(index)
            }
        }
    }
    
    func search(query: String, updated: @escaping ([DeviceContactStableId: (Lasumaki, Borusedu.Id?)]) -> Void) -> Zinetu {
        let normalizedQuery = query.lowercased()
        var result: [DeviceContactStableId: (Lasumaki, Borusedu.Id?)] = [:]
        for (stableId, basicData) in self.stableIdToBasicContactData {
            if basicData.firstName.lowercased().hasPrefix(normalizedQuery) || basicData.lastName.lowercased().hasPrefix(normalizedQuery) {
                result[stableId] = (basicData, self.stableIdToAppSpecificReference[stableId])
            }
        }
        updated(result)
        return EmptyDisposable
    }
    
    func appendContactData(_ contactData: Bosubavu, to stableId: DeviceContactStableId, completion: @escaping (Bosubavu?) -> Void) {
        let result = self.dataContext?.appendContactData(contactData, to: stableId)
        completion(result)
    }
    
    func appendPhoneNumber(_ phoneNumber: Tozoketap, to stableId: DeviceContactStableId, completion: @escaping (Bosubavu?) -> Void) {
        let result = self.dataContext?.appendPhoneNumber(phoneNumber, to: stableId)
        completion(result)
    }
    
    func createContactWithData(_ contactData: Bosubavu, completion: @escaping ((DeviceContactStableId, Bosubavu)?) -> Void) {
        let result = self.dataContext?.createContactWithData(contactData)
        completion(result)
    }
    
    func deleteContactWithAppSpecificReference(peerId: Borusedu.Id, completion: @escaping () -> Void) {
        self.dataContext?.deleteContactWithAppSpecificReference(peerId: peerId)
        completion()
    }
}

public final class Lupamalug: Gibageb {
    private let queue = Tafomefe()
    private let impl: Totozis<Nuvoduf>
    
    init(accountManager: Dagotudol<Pezivosos>) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Nuvoduf(queue: queue, accountManager: accountManager)
        })
    }
    
    public func personNameDisplayOrder() -> Ludadet<Lugazisu, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                disposable.set(impl.personNameDisplayOrder.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            })
            return disposable
        }
    }
    
    public func basicData() -> Ludadet<[DeviceContactStableId: Lasumaki], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                disposable.set(impl.basicData(updated: { value in
                    subscriber.putNext(value)
                }))
            })
            return disposable
        }
    }
    
    public func basicDataForNormalizedPhoneNumber(_ normalizedNumber: Bidisetu) -> Ludadet<[(DeviceContactStableId, Lasumaki)], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                disposable.set(impl.basicDataForNormalizedPhoneNumber(normalizedNumber, updated: { value in
                    subscriber.putNext(value)
                }))
            })
            return disposable
        }
    }
    
    public func extendedData(stableId: DeviceContactStableId) -> Ludadet<Bosubavu?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                disposable.set(impl.extendedData(stableId: stableId, updated: { value in
                    subscriber.putNext(value)
                }))
            })
            return disposable
        }
    }
    
    public func importable() -> Ludadet<[Bidisetu: Gabovipu], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                disposable.set(impl.importable(updated: { value in
                    subscriber.putNext(value)
                }))
            })
            return disposable
        }
    }
    
    public func appSpecificReferences() -> Ludadet<[Borusedu.Id: Rugome], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                disposable.set(impl.appSpecificReferences(updated: { value in
                    subscriber.putNext(value)
                }))
            })
            return disposable
        }
    }
    
    public func search(query: String) -> Ludadet<[DeviceContactStableId: (Lasumaki, Borusedu.Id?)], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                disposable.set(impl.search(query: query, updated: { value in
                    subscriber.putNext(value)
                    subscriber.putCompletion()
                }))
            })
            return disposable
        }
    }
    
    public func appendContactData(_ contactData: Bosubavu, to stableId: DeviceContactStableId) -> Ludadet<Bosubavu?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                impl.appendContactData(contactData, to: stableId, completion: { next in
                    subscriber.putNext(next)
                    subscriber.putCompletion()
                })
            })
            return disposable
        }
    }
    
    public func appendPhoneNumber(_ phoneNumber: Tozoketap, to stableId: DeviceContactStableId) -> Ludadet<Bosubavu?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                impl.appendPhoneNumber(phoneNumber, to: stableId, completion: { next in
                    subscriber.putNext(next)
                    subscriber.putCompletion()
                })
            })
            return disposable
        }
    }
    
    public func createContactWithData(_ contactData: Bosubavu) -> Ludadet<(DeviceContactStableId, Bosubavu)?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                impl.createContactWithData(contactData, completion: { next in
                    subscriber.putNext(next)
                    subscriber.putCompletion()
                })
            })
            return disposable
        }
    }
    
    public func deleteContactWithAppSpecificReference(peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with({ impl in
                impl.deleteContactWithAppSpecificReference(peerId: peerId, completion: {
                    subscriber.putCompletion()
                })
            })
            return disposable
        }
    }
}
