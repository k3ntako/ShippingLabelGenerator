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
    private static let labelWidth = AppConstants.Label.width
    private static let labelHeight = AppConstants.Label.height
    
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
    @State private var labelStyle: LabelStyle = .horizontalCentered
    @State private var showToLabel = false
    @State private var showFromLabel = false
    @State private var toAddressFirst = false
    @State private var showDivider = false
    @State private var showBorder = false
    
    enum LabelStyle: String, CaseIterable, Identifiable {
        case horizontalCentered = "Horizontal - Centered"
        case horizontalLeft = "Horizontal - Left Aligned"
        case vertical = "Vertical"

        var id: String { rawValue }
        
        var icon: String {
            switch self {
            case .vertical:
                return "rectangle.portrait"
            case .horizontalLeft, .horizontalCentered:
                return "rectangle"
            }
        }
        
        var description: String {
            switch self {
            case .vertical:
                return "Standard shipping label"
            case .horizontalLeft:
                return "Traditional layout"
            case .horizontalCentered:
                return "Centered with return on top"
            }
        }
        
        var showToLabel: Bool {
            switch self {
            case .vertical, .horizontalLeft:
                return true
            case .horizontalCentered:
                return false
            }
        }
        
        var showFromLabel: Bool {
            switch self {
            case .vertical, .horizontalLeft:
                return true
            case .horizontalCentered:
                return false
            }
        }
        
        var toAddressFirst: Bool {
            switch self {
            case .vertical, .horizontalLeft:
                return true
            case .horizontalCentered:
                return false
            }
        }
        
        var centerToAddress: Bool {
            self == .horizontalCentered
        }
        
        var isHorizontal: Bool {
            self == .horizontalLeft || self == .horizontalCentered
        }
    }
    
    private var labelSize: (width: CGFloat, height: CGFloat) {
        labelStyle.isHorizontal
            ? (Self.labelHeight, Self.labelWidth)
            : (Self.labelWidth, Self.labelHeight)
    }
    
    var body: some View {
        NavigationStack {
            HStack(spacing: AppConstants.Spacing.large) {
                // Left side - Preview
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
                        toZip: toZip,
                        showToLabel: showToLabel,
                        showFromLabel: showFromLabel,
                        toAddressFirst: toAddressFirst,
                        centerToAddress: labelStyle.centerToAddress,
                        showBorder: showBorder,
                        showDivider: showDivider
                    )
                    .frame(width: labelSize.width, height: labelSize.height)
                    .shadow(
                        color: .black.opacity(AppConstants.Preview.shadowOpacity),
                        radius: AppConstants.Preview.shadowRadius,
                        x: AppConstants.Preview.shadowOffset.x,
                        y: AppConstants.Preview.shadowOffset.y
                    )
                    .frame(width: Self.labelHeight, height: Self.labelHeight) // Fixed size for both orientations
                    .padding(.top, AppConstants.Preview.topPadding)
                    .animation(.smooth(duration: AppConstants.Animation.styleDuration), value: labelStyle)
                    .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showToLabel)
                    .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showFromLabel)
                    .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: toAddressFirst)
                    .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showBorder)
                    .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showDivider)
                    
                    Spacer()
                    
                    // Action Buttons
                    HStack(spacing: AppConstants.Spacing.medium) {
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
                .frame(width: AppConstants.Preview.previewAreaWidth) // Fixed width for preview area
                
                // Right side - Controls
                VStack(alignment: .leading, spacing: AppConstants.Spacing.large) {
                    // Label Style Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Label Style")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        Picker("Label Style", selection: $labelStyle) {
                            ForEach(LabelStyle.allCases) { style in
                                HStack(alignment: .center, spacing: 8) {
                                    Image(systemName: style.icon)
                                        .frame(width: 20, alignment: .center)
                                    Text(style.rawValue)
                                        .font(.body)
                                }
                                .tag(style)
                                .padding(.bottom, 4)
                            }
                        }
                        .pickerStyle(.inline)
                        .labelsHidden()
                    }
                    
                    Divider()
                    
                    // Customization Options
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Customize")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            // Address Order Dropdown
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Address Order")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                Picker("Address Order", selection: $toAddressFirst) {
                                    Text("\"To\" on Top").tag(true)
                                    Text("\"From\" on Top").tag(false)
                                }
                                .pickerStyle(.menu)
                                .labelsHidden()
                            }
                            
                            Divider()
                            
                            Toggle("Show \"To\" label", isOn: $showToLabel)
                                .toggleStyle(.checkbox)
                            
                            Toggle("Show \"From\" label", isOn: $showFromLabel)
                                .toggleStyle(.checkbox)
                            
                            Toggle("Show divider", isOn: $showDivider)
                                .toggleStyle(.checkbox)
                            
                            Toggle("Show border", isOn: $showBorder)
                                .toggleStyle(.checkbox)
                        }
                    }
                    
                    Spacer()
                }
                .frame(width: AppConstants.Preview.sidebarWidth)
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
            .onChange(of: labelStyle) { _, newStyle in
                // Sync the toggles when preset changes
                showToLabel = newStyle.showToLabel
                showFromLabel = newStyle.showFromLabel
                toAddressFirst = newStyle.toAddressFirst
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
                showFromLabel: showFromLabel,
                toAddressFirst: toAddressFirst,
                centerToAddress: labelStyle.centerToAddress,
                showBorder: showBorder,
                showDivider: showDivider
            )
            .frame(width: labelSize.width, height: labelSize.height)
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
                showFromLabel: showFromLabel,
                toAddressFirst: toAddressFirst,
                centerToAddress: labelStyle.centerToAddress,
                showBorder: showBorder,
                showDivider: showDivider
            )
            .frame(width: labelSize.width, height: labelSize.height)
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
                showFromLabel: showFromLabel,
                toAddressFirst: toAddressFirst,
                centerToAddress: labelStyle.centerToAddress,
                showBorder: showBorder,
                showDivider: showDivider
            )
            .frame(width: labelSize.width, height: labelSize.height)
        )
        
        renderer.scale = 3.0
        
        if let nsImage = renderer.nsImage {
            let printInfo = NSPrintInfo.shared
            printInfo.horizontalPagination = .fit
            printInfo.verticalPagination = .fit
            printInfo.isHorizontallyCentered = true
            printInfo.isVerticallyCentered = true
            
            // Set paper orientation based on label style
            printInfo.orientation = labelStyle.isHorizontal ? .landscape : .portrait
            
            let imageView = NSImageView(frame: NSRect(x: 0, y: 0, width: labelSize.width, height: labelSize.height))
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
