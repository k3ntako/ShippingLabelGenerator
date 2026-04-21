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
    var toAddressFirst: Bool = true
    var centerToAddress: Bool = false
    var showBorder: Bool = true
    var showDivider: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if toAddressFirst {
                toSection
                if showDivider {
                    Divider()
                        .padding(.vertical, 32)
                } else {
                    Spacer().frame(height: 48)
                }
                fromSection
            } else {
                fromSection
                if showDivider {
                    Divider()
                        .padding(.vertical, 32)
                } else {
                    Spacer().frame(height: 48)
                }
                toSection
            }
            
            Spacer()
        }
        .background(Color.white)
        .border(Color.black, width: showBorder ? AppConstants.Border.width : 0)
    }
    
    private var toSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showToLabel {
                Text("TO:")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.black)
            }
            
            Text(toName)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(.black)
            
            Text(toAddress)
                .font(.title)
                .fontWeight(.medium)
                .foregroundStyle(.black)
            
            Text("\(toCity), \(toState) \(toZip)")
                .font(.title)
                .fontWeight(.medium)
                .foregroundStyle(.black)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: centerToAddress ? .center : .leading)
    }
    
    private var fromSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            if showFromLabel {
                Text("FROM:")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            
            Text(fromName)
                .font(.body)
                .fontWeight(.medium)
                .foregroundStyle(.black)
            
            Text(fromAddress)
                .font(.body)
                .foregroundStyle(.black)
            
            Text("\(fromCity), \(fromState) \(fromZip)")
                .font(.body)
                .foregroundStyle(.black)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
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
