//
//  LabelStyle.swift
//  ShippingLabelGenerator
//

import Foundation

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

    var showToLabel: Bool {
        switch self {
        case .vertical, .horizontalLeft: return true
        case .horizontalCentered: return false
        }
    }

    var showFromLabel: Bool {
        switch self {
        case .vertical, .horizontalLeft: return true
        case .horizontalCentered: return false
        }
    }

    var toAddressFirst: Bool {
        switch self {
        case .vertical, .horizontalLeft: return true
        case .horizontalCentered: return false
        }
    }

    var centerToAddress: Bool { self == .horizontalCentered }
    var isHorizontal: Bool { self == .horizontalLeft || self == .horizontalCentered }
}
