//
//  ShippingLabelPreview.swift
//  ShippingLabelGenerator
//
//  Created by K on 4/13/26.
//

import SwiftUI

struct ShippingLabelPreview: View {
    let fromName: String
    let fromAddress: String
    let fromCity: String
    let fromState: String
    let fromZip: String
    
    let toName: String
    let toAddress: String
    let toCity: String
    let toState: String
    let toZip: String
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                ShippingLabelView(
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
                .padding()
                
                Spacer()
                
                ShareLink(
                    item: renderedLabel(),
                    preview: SharePreview("Shipping Label", image: renderedLabel())
                ) {
                    Label("Share Label", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding()
            }
            .navigationTitle("Label Preview")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    @MainActor
    private func renderedLabel() -> Image {
        let renderer = ImageRenderer(
            content: ShippingLabelView(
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
            .frame(width: 600, height: 400)
        )
        
        renderer.scale = 3.0
        
        if let nsImage = renderer.nsImage {
            return Image(nsImage: nsImage)
        } else {
            return Image(systemName: "exclamationmark.triangle")
        }
    }
}

#Preview {
    ShippingLabelPreview(
        fromName: "Jane Smith",
        fromAddress: "123 Sender St",
        fromCity: "San Francisco",
        fromState: "CA",
        fromZip: "94102",
        toName: "John Doe",
        toAddress: "456 Receiver Ave",
        toCity: "New York",
        toState: "NY",
        toZip: "10001"
    )
}
