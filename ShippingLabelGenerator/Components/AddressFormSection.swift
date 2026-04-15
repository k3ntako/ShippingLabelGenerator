//
//  AddressFormSection.swift
//  ShippingLabelGenerator
//

import SwiftUI

struct AddressFormSection: View {
    let title: String
    let icon: String
    let color: Color
    let contacts: [ContactsManager.ContactInfo]
    @Binding var name: String
    @Binding var address: String
    @Binding var city: String
    @Binding var state: String
    @Binding var zip: String
    let onContactSelected: (ContactsManager.ContactInfo) -> Void

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(title, systemImage: icon)
                        .font(.headline)
                        .foregroundStyle(color)

                    Spacer()

                    if !contacts.isEmpty {
                        Menu {
                            ForEach(contacts) { contact in
                                Button(contact.displayName) {
                                    onContactSelected(contact)
                                }
                            }
                        } label: {
                            Label("From Contacts", systemImage: "person.crop.circle.fill")
                                .font(.caption)
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                    }
                }

                TextField("Name", text: $name)
                    .textFieldStyle(.roundedBorder)

                TextField("Street Address", text: $address)
                    .textFieldStyle(.roundedBorder)

                HStack(spacing: 12) {
                    TextField("City", text: $city)
                        .textFieldStyle(.roundedBorder)

                    TextField("State", text: $state)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)

                    TextField("ZIP", text: $zip)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                }
            }
            .padding(6)
        }
    }
}
