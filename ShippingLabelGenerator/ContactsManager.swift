//
//  ContactsManager.swift
//  ShippingLabelGenerator
//
//  Created by K on 4/13/26.
//

import Foundation
internal import Contacts

@Observable
class ContactsManager {
    var contacts: [ContactInfo] = []
    var authorizationStatus: CNAuthorizationStatus = .notDetermined
    
    struct ContactInfo: Identifiable, Hashable {
        let id: String
        let name: String
        let address: String
        let city: String
        let state: String
        let zip: String
        
        var displayName: String {
            name.isEmpty ? "Unnamed Contact" : name
        }
        
        static let empty = ContactInfo(id: "", name: "", address: "", city: "", state: "", zip: "")
    }
    
    init() {
        // Don't check authorization on init to avoid main thread warning
        // It will be checked when needed
    }
    
    func checkAuthorizationStatus() {
        authorizationStatus = CNContactStore.authorizationStatus(for: .contacts)
    }
    
    func requestAccess() async -> Bool {
        // Check current status first (this can be called on any thread)
        checkAuthorizationStatus()
        
        let store = CNContactStore()
        
        // Log current status before requesting
        print("Current authorization status: \(authorizationStatus.rawValue)")
        
        do {
            let granted = try await store.requestAccess(for: .contacts)
            print("Access granted: \(granted)")
            
            await MainActor.run {
                checkAuthorizationStatus()
                print("Authorization status after request: \(authorizationStatus.rawValue)")
            }
            
            if granted {
                await fetchContacts()
            } else {
                print("Contacts access denied by user")
            }
            return granted
        } catch {
            print("Error requesting contacts access: \(error)")
            print("Error details: \(error.localizedDescription)")
            await MainActor.run {
                checkAuthorizationStatus()
            }
            return false
        }
    }
    
    func fetchContacts() async {
        // Explicitly run the contacts enumeration on a background thread
        let fetchedContacts = await Task.detached {
            let store = CNContactStore()
            let keys = [
                CNContactGivenNameKey,
                CNContactFamilyNameKey,
                CNContactPostalAddressesKey
            ] as [CNKeyDescriptor]
            
            let request = CNContactFetchRequest(keysToFetch: keys)
            
            var contacts: [ContactInfo] = []
            
            do {
                try store.enumerateContacts(with: request) { contact, _ in
                    // Process each postal address
                    for address in contact.postalAddresses {
                        let postalAddress = address.value
                        let fullName = "\(contact.givenName) \(contact.familyName)".trimmingCharacters(in: .whitespaces)
                        
                        let contactInfo = ContactInfo(
                            id: contact.identifier + address.identifier,
                            name: fullName,
                            address: postalAddress.street,
                            city: postalAddress.city,
                            state: postalAddress.state,
                            zip: postalAddress.postalCode
                        )
                        
                        // Only add contacts with complete address information
                        if !contactInfo.name.isEmpty &&
                           !contactInfo.address.isEmpty &&
                           !contactInfo.city.isEmpty &&
                           !contactInfo.state.isEmpty &&
                           !contactInfo.zip.isEmpty {
                            contacts.append(contactInfo)
                        }
                    }
                }
            } catch {
                print("Error fetching contacts: \(error)")
            }
            
            return contacts
        }.value
        
        await MainActor.run {
            self.contacts = fetchedContacts.sorted { $0.name < $1.name }
        }
    }
}
