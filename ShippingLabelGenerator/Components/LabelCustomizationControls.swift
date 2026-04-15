//
//  LabelCustomizationControls.swift
//  ShippingLabelGenerator
//
//  Customization controls for the label preview, shared across platforms.
//

import SwiftUI

struct LabelCustomizationControls: View {
    @Binding var labelStyle: LabelStyle
    @Binding var toAddressFirst: Bool
    @Binding var showToLabel: Bool
    @Binding var showFromLabel: Bool
    @Binding var showDivider: Bool
    @Binding var showBorder: Bool

    var body: some View {
        #if os(iOS)
        iOSControls
        #else
        macOSControls
        #endif
    }

    // MARK: - iOS

    #if os(iOS)
    private var iOSControls: some View {
        VStack(spacing: 20) {
            GroupBox {
                SelectableList(
                    options: LabelStyle.allCases.map { (value: $0, label: $0.rawValue) },
                    selection: $labelStyle
                )
            } label: {
                Label("Label Style", systemImage: "rectangle.on.rectangle")
            }

            GroupBox {
                SelectableList(
                    options: [
                        (value: true,  label: "\"To\" on Top"),
                        (value: false, label: "\"From\" on Top"),
                    ],
                    selection: $toAddressFirst
                )
            } label: {
                Label("Address Order", systemImage: "arrow.up.arrow.down")
            }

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
    #endif

    // MARK: - macOS

    #if os(macOS)
    private var macOSControls: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.large) {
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

            VStack(alignment: .leading, spacing: 16) {
                Text("Customize")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 12) {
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
        }
    }
    #endif
}
