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
    
    var showToLabel: Bool = true
    var showFromLabel: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // To Section - larger and prominent at top
            VStack(alignment: .leading, spacing: 8) {
                if showToLabel {
                    Text("TO:")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Text(toName)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text(toAddress)
                    .font(.title)
                
                Text("\(toCity), \(toState) \(toZip)")
                    .font(.title)
                    .fontWeight(.semibold)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
                .padding(.vertical, 8)
            
            // From Section - smaller at bottom
            VStack(alignment: .leading, spacing: 4) {
                if showFromLabel {
                    Text("FROM:")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                }
                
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
    .frame(width: 400, height: 500)
    .padding()
}
