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
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.blue.gradient)
                    
                    Text("Shipping Label Generator")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Create shipping labels from your contacts in seconds")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 20)
                
                // From Section
                GroupBox {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Label("Sender Information", systemImage: "person.fill")
                                .font(.headline)
                                .foregroundStyle(.blue)
                            
                            Spacer()
                            
                            if !contactsManager.contacts.isEmpty {
                                Menu {
                                    ForEach(contactsManager.contacts) { contact in
                                        Button(contact.displayName) {
                                            fillFromContact(contact)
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
                        
                        TextField("Name", text: $fromName)
                            .textFieldStyle(.roundedBorder)
                        
                        TextField("Street Address", text: $fromAddress)
                            .textFieldStyle(.roundedBorder)
                        
                        HStack(spacing: 12) {
                            TextField("City", text: $fromCity)
                                .textFieldStyle(.roundedBorder)
                            
                            TextField("State", text: $fromState)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 80)
                            
                            TextField("ZIP", text: $fromZip)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 100)
                        }
                    }
                    .padding(8)
                }
                
                // To Section
                GroupBox {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Label("Recipient Information", systemImage: "location.fill")
                                .font(.headline)
                                .foregroundStyle(.green)
                            
                            Spacer()
                            
                            if !contactsManager.contacts.isEmpty {
                                Menu {
                                    ForEach(contactsManager.contacts) { contact in
                                        Button(contact.displayName) {
                                            fillToContact(contact)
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
                        
                        TextField("Name", text: $toName)
                            .textFieldStyle(.roundedBorder)
                        
                        TextField("Street Address", text: $toAddress)
                            .textFieldStyle(.roundedBorder)
                        
                        HStack(spacing: 12) {
                            TextField("City", text: $toCity)
                                .textFieldStyle(.roundedBorder)
                            
                            TextField("State", text: $toState)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 80)
                            
                            TextField("ZIP", text: $toZip)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 100)
                        }
                    }
                    .padding(8)
                }
                
                // Generate Button
                Button {
                    showingPreview = true
                } label: {
                    Label("Generate Shipping Label", systemImage: "doc.badge.plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isFormValid ? Color.accentColor : Color.gray)
                        .foregroundStyle(.white)
                        .cornerRadius(10)
                }
                .disabled(!isFormValid)
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .padding()
            .frame(width: 450, height: 650)
            .navigationTitle("Shipping Labels")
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
