//
//  ShippingLabelView.swift
//  ShippingLabelGenerator
//
//  Created by K on 4/13/26.
//

import SwiftUI

struct ShippingLabelView: View {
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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // From Section
            VStack(alignment: .leading, spacing: 4) {
                Text("FROM:")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                
                Text(fromName)
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(fromAddress)
                    .font(.body)
                
                Text("\(fromCity), \(fromState) \(fromZip)")
                    .font(.body)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.gray.opacity(0.1))
            
            Divider()
            
            // To Section
            VStack(alignment: .leading, spacing: 8) {
                Text("TO:")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Text(toName)
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text(toAddress)
                    .font(.title3)
                
                Text("\(toCity), \(toState) \(toZip)")
                    .font(.title3)
                    .fontWeight(.medium)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
        }
        .background(Color.white)
        .border(Color.black, width: 2)
    }
}

#Preview {
    ShippingLabelView(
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
    .frame(width: 600, height: 400)
    .padding()
}
