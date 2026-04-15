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
                // Left side - Preview + actions
                VStack {
                    labelCanvas
                        .frame(width: Self.labelHeight, height: Self.labelHeight)
                        .padding(.top, AppConstants.Preview.topPadding)

                    Spacer()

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
                .frame(width: AppConstants.Preview.previewAreaWidth)

                // Right side - Controls
                VStack(alignment: .leading, spacing: AppConstants.Spacing.large) {
                    LabelCustomizationControls(
                        labelStyle: $labelStyle,
                        toAddressFirst: $toAddressFirst,
                        showToLabel: $showToLabel,
                        showFromLabel: $showFromLabel,
                        showDivider: $showDivider,
                        showBorder: $showBorder
                    )
                    Spacer()
                }
                .frame(width: AppConstants.Preview.sidebarWidth)
                .padding()
            }
            .navigationTitle("Label Preview")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onChange(of: labelStyle, syncToggles)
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
                    HStack(spacing: 20) {
                        ScrollView {
                            VStack {
                                scaledLabelCanvas(in: geometry)
                                actionButtons
                            }
                            .padding()
                        }
                        .frame(maxWidth: .infinity)

                        ScrollView {
                            LabelCustomizationControls(
                                labelStyle: $labelStyle,
                                toAddressFirst: $toAddressFirst,
                                showToLabel: $showToLabel,
                                showFromLabel: $showFromLabel,
                                showDivider: $showDivider,
                                showBorder: $showBorder
                            )
                            .padding()
                        }
                        .frame(width: 320)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            scaledLabelCanvas(in: geometry)
                                .frame(maxWidth: .infinity)
                                .padding(.top)

                            LabelCustomizationControls(
                                labelStyle: $labelStyle,
                                toAddressFirst: $toAddressFirst,
                                showToLabel: $showToLabel,
                                showFromLabel: $showFromLabel,
                                showDivider: $showDivider,
                                showBorder: $showBorder
                            )
                            .padding(.horizontal)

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
                    Button("Done") { dismiss() }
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
            .onChange(of: labelStyle, syncToggles)
        }
    }

    // MARK: - Shared Views

    /// Full-size label view with animations applied.
    private var labelCanvas: some View {
        ShippingLabelView(
            fromName: fromName, fromAddress: fromAddress,
            fromCity: fromCity, fromState: fromState, fromZip: fromZip,
            toName: toName, toAddress: toAddress,
            toCity: toCity, toState: toState, toZip: toZip,
            showToLabel: showToLabel, showFromLabel: showFromLabel,
            toAddressFirst: toAddressFirst,
            centerToAddress: labelStyle.centerToAddress,
            showBorder: showBorder, showDivider: showDivider
        )
        .frame(width: labelSize.width, height: labelSize.height)
        .shadow(
            color: .black.opacity(AppConstants.Preview.shadowOpacity),
            radius: AppConstants.Preview.shadowRadius,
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

    /// Scale-to-fit label canvas for iOS where the label may be larger than the screen.
    private func scaledLabelCanvas(in geometry: GeometryProxy) -> some View {
        let availableWidth = geometry.size.width - 40
        let availableHeight = geometry.size.height * 0.4
        let scale = max(0.01, min(availableWidth / labelSize.width, availableHeight / labelSize.height, 1.0))

        return labelCanvas
            .scaleEffect(scale)
            .frame(width: labelSize.width * scale, height: labelSize.height * scale)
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

    // MARK: - State Sync

    private func syncToggles(_ oldStyle: LabelStyle, _ newStyle: LabelStyle) {
        showToLabel = newStyle.showToLabel
        showFromLabel = newStyle.showFromLabel
        toAddressFirst = newStyle.toAddressFirst
    }

    // MARK: - Rendering

    @MainActor
    private func renderedLabel() -> Image {
        let renderer = ImageRenderer(content: labelCanvas)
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
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("ShippingLabel.pdf")
        generatePDF(url: tempURL)
        pdfData = try? Data(contentsOf: tempURL)
        showShareSheet = true
        #endif
    }

    @MainActor
    private func generatePDF(url: URL) {
        let renderer = ImageRenderer(content: labelCanvas)
        renderer.scale = 3.0

        renderer.render { size, renderFunction in
            var mediaBox = CGRect(origin: .zero, size: size)
            guard let consumer = CGDataConsumer(url: url as CFURL),
                  let pdfContext = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else { return }
            pdfContext.beginPDFPage(nil)
            renderFunction(pdfContext)
            pdfContext.endPDFPage()
            pdfContext.closePDF()
        }
    }

    @MainActor
    private func printLabel() {
        let renderer = ImageRenderer(content: labelCanvas)
        renderer.scale = 3.0

        #if os(macOS)
        if let nsImage = renderer.nsImage {
            let printInfo = NSPrintInfo.shared
            printInfo.horizontalPagination = .fit
            printInfo.verticalPagination = .fit
            printInfo.isHorizontallyCentered = true
            printInfo.isVerticallyCentered = true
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
