//
//  SelectableList.swift
//  ShippingLabelGenerator
//

import SwiftUI

/// A tappable list of options where the selected item is highlighted with
/// bold accent text and a checkmark. Rows are separated by dividers.
struct SelectableList<T: Hashable>: View {
    let options: [(value: T, label: String)]
    @Binding var selection: T

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                if index > 0 {
                    Divider()
                }
                Button {
                    selection = option.value
                } label: {
                    HStack {
                        Text(option.label)
                            .fontWeight(selection == option.value ? .semibold : .regular)
                            .foregroundStyle(selection == option.value ? Color.accentColor : Color.primary)
                        Spacer()
                        if selection == option.value {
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
    }
}

#Preview {
    @Previewable @State var selected = "Horizontal - Centered"
    let options = [
        (value: "Horizontal - Centered", label: "Horizontal - Centered"),
        (value: "Horizontal - Left Aligned", label: "Horizontal - Left Aligned"),
        (value: "Vertical", label: "Vertical"),
    ]
    GroupBox {
        SelectableList(options: options, selection: $selected)
    }
    .padding()
}
