//
//  ContentView.swift
//  ShippingLabelGenerator
//
//  Created by K on 4/13/26.
//

import SwiftUI
internal import Contacts

struct ContentView: View {
    @State private var contactsManager = ContactsManager()

    #if DEBUG
    @State private var fromName = "Jane Smith"
    @State private var fromAddress = "123 Market Street"
    @State private var fromCity = "San Francisco"
    @State private var fromState = "CA"
    @State private var fromZip = "94102"

    @State private var toName = "John Doe"
    @State private var toAddress = "456 Broadway Avenue"
    @State private var toCity = "New York"
    @State private var toState = "NY"
    @State private var toZip = "10013"
    #else
    @State private var fromName = ""
    @State private var fromAddress = ""
    @State private var fromCity = ""
    @State private var fromState = ""
    @State private var fromZip = ""

    @State private var toName = ""
    @State private var toAddress = ""
    @State private var toCity = ""
    @State private var toState = ""
    @State private var toZip = ""
    #endif

    @State private var selectedFromContact: ContactsManager.ContactInfo?
    @State private var selectedToContact: ContactsManager.ContactInfo?
    @State private var showingPreview = false

    var body: some View {
        NavigationStack {
            Group {
                #if os(iOS)
                ScrollView {
                    formContent
                }
                .safeAreaInset(edge: .bottom) {
                    generateButton
                        .padding()
                }
                #else
                VStack {
                    Spacer(minLength: 0)
                    formContent
                    Spacer(minLength: 0)
                }
                #endif
            }
            .platformHomePadding()
            .platformHomeFrame()
            .navigationTitle(AppConstants.Platform.homeNavigationTitle)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .task {
                // Run contacts loading on background thread
                Task.detached {
                    if await contactsManager.authorizationStatus == .notDetermined {
                        _ = await contactsManager.requestAccess()
                    } else if await contactsManager.authorizationStatus == .authorized {
                        await contactsManager.fetchContacts()
                    }
                }
            }
            .sheet(isPresented: $showingPreview) {
                ShippingLabelPreview(
                    fromName: fromName,
                    fromAddress: fromAddress,
                    fromCity: fromCity,
                    fromState: fromState,
                    fromZip: fromZip,
                    toName: toName,
                    toAddress: toAddress,
                    toCity: toCity,
                    toState: toState,
                    toZip: toZip
                )
            }
        }
    }

    @ViewBuilder
    private var formContent: some View {
        VStack(spacing: 20) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: AppConstants.Platform.headerIconSize))
                    .foregroundStyle(.blue.gradient)
                Text("Shipping Label Generator")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
            }
            .padding(.bottom, 4)

            AddressFormSection(
                title: "Sender Information",
                icon: "person.fill",
                color: .blue,
                contacts: contactsManager.contacts,
                name: $fromName,
                address: $fromAddress,
                city: $fromCity,
                state: $fromState,
                zip: $fromZip,
                onContactSelected: fillFromContact
            )

            AddressFormSection(
                title: "Recipient Information",
                icon: "location.fill",
                color: .green,
                contacts: contactsManager.contacts,
                name: $toName,
                address: $toAddress,
                city: $toCity,
                state: $toState,
                zip: $toZip,
                onContactSelected: fillToContact
            )

            #if os(macOS)
            generateButton
                .padding(.top, 8)
            #endif
        }
    }

    @ViewBuilder
    private var generateButton: some View {
        Button {
            showingPreview = true
        } label: {
            Label("Generate Shipping Label", systemImage: "doc.badge.plus")
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .disabled(!isFormValid)
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }

    private var isFormValid: Bool {
        !fromName.isEmpty && !fromAddress.isEmpty && !fromCity.isEmpty &&
        !fromState.isEmpty && !fromZip.isEmpty &&
        !toName.isEmpty && !toAddress.isEmpty && !toCity.isEmpty &&
        !toState.isEmpty && !toZip.isEmpty
    }

    private func fillFromContact(_ contact: ContactsManager.ContactInfo) {
        fromName = contact.name
        fromAddress = contact.address
        fromCity = contact.city
        fromState = contact.state
        fromZip = contact.zip
        selectedFromContact = contact
    }

    private func fillToContact(_ contact: ContactsManager.ContactInfo) {
        toName = contact.name
        toAddress = contact.address
        toCity = contact.city
        toState = contact.state
        toZip = contact.zip
        selectedToContact = contact
    }
}

#Preview {
    ContentView()
}
