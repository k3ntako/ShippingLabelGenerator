//
//  ShippingLabelPreview.swift
//  ShippingLabelGenerator
//
//  Created by K on 4/13/26.
//

import SwiftUI
import PDFKit
import UniformTypeIdentifiers

struct ShippingLabelPreview: View {
    // Label dimensions - centralized for consistency
    private static let labelWidth: CGFloat = 400
    private static let labelHeight: CGFloat = 500
    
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
    @State private var showingSavePanel = false
    @State private var showToLabel = true
    @State private var showFromLabel = true
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Preview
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
                    toZip: toZip,
                    showToLabel: showToLabel,
                    showFromLabel: showFromLabel
                )
                .frame(width: Self.labelWidth, height: Self.labelHeight)
                .padding()
                
                // Label Options
                HStack(spacing: 20) {
                    Toggle("Show \"To\"", isOn: $showToLabel)
                        .toggleStyle(.checkbox)
                    
                    Toggle("Show \"From\"", isOn: $showFromLabel)
                        .toggleStyle(.checkbox)
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Action Buttons
                HStack(spacing: 16) {
                    Button {
                        exportAsPDF()
                    } label: {
                        Label("Export as PDF", systemImage: "doc.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button {
                        printLabel()
                    } label: {
                        Label("Print", systemImage: "printer.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    
                    ShareLink(
                        item: renderedLabel(),
                        preview: SharePreview("Shipping Label", image: renderedLabel())
                    ) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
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
                toZip: toZip,
                showToLabel: showToLabel,
                showFromLabel: showFromLabel
            )
            .frame(width: Self.labelWidth, height: Self.labelHeight)
        )
        
        renderer.scale = 3.0
        
        if let nsImage = renderer.nsImage {
            return Image(nsImage: nsImage)
        } else {
            return Image(systemName: "exclamationmark.triangle")
        }
    }
    
    @MainActor
    private func exportAsPDF() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "ShippingLabel.pdf"
        panel.allowedContentTypes = [.pdf]
        panel.canCreateDirectories = true
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                generatePDF(url: url)
            }
        }
    }
    
    @MainActor
    private func generatePDF(url: URL) {
        // Create the renderer for the label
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
                toZip: toZip,
                showToLabel: showToLabel,
                showFromLabel: showFromLabel
            )
            .frame(width: Self.labelWidth, height: Self.labelHeight)
        )
        
        renderer.scale = 3.0
        
        // Render to PDF
        renderer.render { size, renderFunction in
            var mediaBox = CGRect(origin: .zero, size: size)
            
            guard let consumer = CGDataConsumer(url: url as CFURL),
                  let pdfContext = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
                return
            }
            
            pdfContext.beginPDFPage(nil)
            renderFunction(pdfContext)
            pdfContext.endPDFPage()
            pdfContext.closePDF()
        }
    }
    
    @MainActor
    private func printLabel() {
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
                toZip: toZip,
                showToLabel: showToLabel,
                showFromLabel: showFromLabel
            )
            .frame(width: Self.labelWidth, height: Self.labelHeight)
        )
        
        renderer.scale = 3.0
        
        if let nsImage = renderer.nsImage {
            let printInfo = NSPrintInfo.shared
            printInfo.horizontalPagination = .fit
            printInfo.verticalPagination = .fit
            printInfo.isHorizontallyCentered = true
            printInfo.isVerticallyCentered = true
            
            let imageView = NSImageView(frame: NSRect(x: 0, y: 0, width: Self.labelWidth, height: Self.labelHeight))
            imageView.image = nsImage
            imageView.imageScaling = .scaleProportionallyUpOrDown
            
            let printOperation = NSPrintOperation(view: imageView, printInfo: printInfo)
            printOperation.showsPrintPanel = true
            printOperation.run()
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
