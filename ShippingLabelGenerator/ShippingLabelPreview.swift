//
//  ShippingLabelPreview.swift
//  ShippingLabelGenerator
//
//  Created by K on 4/13/26.
//

import SwiftUI
import PDFKit
import UniformTypeIdentifiers

#if canImport(AppKit)
import AppKit
#endif

#if canImport(UIKit)
import UIKit
#endif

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
    @State private var labelStyle: LabelStyle = .horizontalCentered
    @State private var showToLabel = false
    @State private var showFromLabel = false
    @State private var toAddressFirst = false
    @State private var showDivider = false
    @State private var showBorder = false
    @State private var pdfData: Data?
    @State private var showShareSheet = false
    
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
        #if os(macOS)
        macOSBody
        #else
        iOSBody
        #endif
    }
    
    // MARK: - macOS Layout
    @ViewBuilder
    private var macOSBody: some View {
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

                    // Address Order
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Address Order")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        Picker("Address Order", selection: $toAddressFirst) {
                            Text("\"To\" on Top").tag(true)
                            Text("\"From\" on Top").tag(false)
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                    }

                    Divider()

                    // Customization Options
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Customize")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Show \"To\" label", isOn: $showToLabel)
                                #if os(macOS)
                                .toggleStyle(.checkbox)
                                #endif

                            Toggle("Show \"From\" label", isOn: $showFromLabel)
                                #if os(macOS)
                                .toggleStyle(.checkbox)
                                #endif

                            Toggle("Show divider", isOn: $showDivider)
                                #if os(macOS)
                                .toggleStyle(.checkbox)
                                #endif

                            Toggle("Show border", isOn: $showBorder)
                                #if os(macOS)
                                .toggleStyle(.checkbox)
                                #endif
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
    
    // MARK: - iOS Layout
    @ViewBuilder
    private var iOSBody: some View {
        NavigationStack {
            GeometryReader { geometry in
                #if os(iOS)
                let isPad = UIDevice.current.userInterfaceIdiom == .pad
                #else
                let isPad = false
                #endif
                let isLandscape = geometry.size.width > geometry.size.height
                
                if isPad && isLandscape {
                    // iPad landscape - use side-by-side layout like macOS
                    HStack(spacing: 20) {
                        // Preview
                        ScrollView {
                            VStack {
                                labelPreview(in: geometry)
                                actionButtons
                            }
                            .padding()
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Controls
                        ScrollView {
                            customizationControls
                                .padding()
                        }
                        .frame(width: 320)
                    }
                } else {
                    // iPhone or iPad portrait - vertical scrollable layout
                    ScrollView {
                        VStack(spacing: 24) {
                            // Centered preview
                            labelPreview(in: geometry)
                                .frame(maxWidth: .infinity)
                                .padding(.top)
                            
                            // Customization controls
                            customizationControls
                                .padding(.horizontal)
                            
                            // Action buttons at bottom
                            actionButtons
                                .padding(.horizontal)
                                .padding(.bottom, 20)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Label Preview")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                #if !os(macOS)
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            exportAsPDF()
                        } label: {
                            Label("Export PDF", systemImage: "doc.fill")
                        }
                        
                        Button {
                            printLabel()
                        } label: {
                            Label("Print", systemImage: "printer.fill")
                        }
                        
                        ShareLink(
                            item: renderedLabel(),
                            preview: SharePreview("Shipping Label", image: renderedLabel())
                        ) {
                            Label("Share Image", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Label("Actions", systemImage: "ellipsis.circle")
                    }
                }
                #endif
            }
            .onChange(of: labelStyle) { _, newStyle in
                showToLabel = newStyle.showToLabel
                showFromLabel = newStyle.showFromLabel
                toAddressFirst = newStyle.toAddressFirst
            }
        }
    }
    
    // MARK: - iOS Components
    @ViewBuilder
    private func labelPreview(in geometry: GeometryProxy) -> some View {
        let availableWidth = geometry.size.width - 40 // Account for padding
        let availableHeight = geometry.size.height * 0.4 // Use up to 40% of screen height
        
        // Calculate scale to fit within available space
        let widthScale = availableWidth / labelSize.width
        let heightScale = availableHeight / labelSize.height
        let scale = max(0.01, min(widthScale, heightScale, 1.0)) // Don't scale up, clamp to positive
        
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
        .scaleEffect(scale)
        .frame(width: labelSize.width * scale, height: labelSize.height * scale)
        .shadow(
            color: .black.opacity(AppConstants.Preview.shadowOpacity),
            radius: AppConstants.Preview.shadowRadius * scale,
            x: AppConstants.Preview.shadowOffset.x,
            y: AppConstants.Preview.shadowOffset.y
        )
        .animation(.smooth(duration: AppConstants.Animation.styleDuration), value: labelStyle)
        .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showToLabel)
        .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showFromLabel)
        .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: toAddressFirst)
        .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showBorder)
        .animation(.smooth(duration: AppConstants.Animation.propertyDuration), value: showDivider)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                exportAsPDF()
            } label: {
                Label("Export as PDF", systemImage: "doc.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            
            HStack(spacing: 12) {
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
        }
    }
    
    private var customizationControls: some View {
        VStack(spacing: 20) {
            // Label Style
            GroupBox {
                #if os(iOS)
                VStack(spacing: 0) {
                    ForEach(Array(LabelStyle.allCases.enumerated()), id: \.element.id) { index, style in
                        if index > 0 {
                            Divider()
                        }
                        Button {
                            labelStyle = style
                        } label: {
                            HStack {
                                Text(style.rawValue)
                                    .fontWeight(labelStyle == style ? .semibold : .regular)
                                    .foregroundStyle(labelStyle == style ? Color.accentColor : Color.primary)
                                Spacer()
                                if labelStyle == style {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.accentColor)
                                        .fontWeight(.semibold)
                                }
                            }
                            .padding(.vertical, 8)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                #else
                Picker("Label Style", selection: $labelStyle) {
                    ForEach(LabelStyle.allCases) { style in
                        Text(style.rawValue).tag(style)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                #endif
            } label: {
                Label("Label Style", systemImage: "rectangle.on.rectangle")
            }

            // Placement
            GroupBox {
                #if os(iOS)
                VStack(spacing: 0) {
                    ForEach([(true, "\"To\" on Top"), (false, "\"From\" on Top")], id: \.0) { value, label in
                        Button {
                            toAddressFirst = value
                        } label: {
                            HStack {
                                Text(label)
                                    .fontWeight(toAddressFirst == value ? .semibold : .regular)
                                    .foregroundStyle(toAddressFirst == value ? Color.accentColor : Color.primary)
                                Spacer()
                                if toAddressFirst == value {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.accentColor)
                                        .fontWeight(.semibold)
                                }
                            }
                            .padding(.vertical, 8)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if value == true {
                            Divider()
                        }
                    }
                }
                #else
                Picker("Address Order", selection: $toAddressFirst) {
                    Text("\"To\" on Top").tag(true)
                    Text("\"From\" on Top").tag(false)
                }
                .pickerStyle(.menu)
                .labelsHidden()
                #endif
            } label: {
                Label("Address Order", systemImage: "arrow.up.arrow.down")
            }

            // Customization
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle("Show \"To\" label", isOn: $showToLabel)
                    Toggle("Show \"From\" label", isOn: $showFromLabel)
                    Toggle("Show divider", isOn: $showDivider)
                    Toggle("Show border", isOn: $showBorder)
                }
            } label: {
                Label("Customize", systemImage: "slider.horizontal.3")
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
        
        #if canImport(AppKit)
        if let nsImage = renderer.nsImage {
            return Image(nsImage: nsImage)
        }
        #elseif canImport(UIKit)
        if let uiImage = renderer.uiImage {
            return Image(uiImage: uiImage)
        }
        #endif
        
        return Image(systemName: "exclamationmark.triangle")
    }
    
    @MainActor
    private func exportAsPDF() {
        #if os(macOS)
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "ShippingLabel.pdf"
        panel.allowedContentTypes = [.pdf]
        panel.canCreateDirectories = true
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                generatePDF(url: url)
            }
        }
        #else
        // On iOS, generate PDF and share it
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("ShippingLabel.pdf")
        generatePDF(url: tempURL)
        pdfData = try? Data(contentsOf: tempURL)
        showShareSheet = true
        #endif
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
        
        #if os(macOS)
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
        #else
        if let uiImage = renderer.uiImage {
            let printController = UIPrintInteractionController.shared
            let printInfo = UIPrintInfo(dictionary: nil)
            printInfo.jobName = "Shipping Label"
            printInfo.outputType = .general
            printInfo.orientation = labelStyle.isHorizontal ? .landscape : .portrait
            
            printController.printInfo = printInfo
            printController.printingItem = uiImage
            printController.present(animated: true)
        }
        #endif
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
