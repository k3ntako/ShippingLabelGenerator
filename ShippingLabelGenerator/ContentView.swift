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
                VStack(spacing: 24) {
                    formContent
                }
                #endif
            }
            #if os(macOS)
            .padding(.horizontal)
            .padding(.bottom)
            .padding(.top, 16)
            .frame(width: 450, height: 650)
            #else
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            #endif
            #if os(iOS)
            .navigationTitle("Shipping Label Generator")
            .navigationBarTitleDisplayMode(.inline)
            #else
            .navigationTitle("")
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
        VStack(spacing: 16) {
            // Header
            VStack(spacing: 6) {
                Image(systemName: "shippingbox.fill")
                    #if os(iOS)
                    .font(.system(size: 40))
                    #else
                    .font(.system(size: 64))
                    #endif
                    .foregroundStyle(.blue.gradient)
                Text("Shipping Label Generator")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
            }

            // Form sections

            // From Section
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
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
                .padding(6)
            }
            
            // To Section
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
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
                .padding(6)
            }
            
            #if os(macOS)
            generateButton
                .padding(.top, 4)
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
                #if os(macOS)
                .padding()
                .background(isFormValid ? Color.accentColor : Color.gray)
                .foregroundStyle(.white)
                .cornerRadius(10)
                #endif
        }
        .disabled(!isFormValid)
        #if os(macOS)
        .buttonStyle(.plain)
        #else
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        #endif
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
