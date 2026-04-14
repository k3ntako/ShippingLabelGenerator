//
//  Constants.swift
//  ShippingLabelGenerator
//
//  Created by K on 4/13/26.
//

import SwiftUI

enum AppConstants {
    // MARK: - Label Dimensions
    enum Label {
        static let width: CGFloat = 400
        static let height: CGFloat = 500
    }
    
    // MARK: - Spacing
    enum Spacing {
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 20
        static let extraLarge: CGFloat = 24
    }
    
    // MARK: - Preview
    enum Preview {
        static let topPadding: CGFloat = 20
        static let sidebarWidth: CGFloat = 280
        static let previewAreaWidth: CGFloat = Label.height + 40
        static let shadowRadius: CGFloat = 8
        static let shadowOpacity: Double = 0.2
        static let shadowOffset: CGPoint = CGPoint(x: 0, y: 4)
    }
    
    // MARK: - Animation
    enum Animation {
        static let styleDuration: Double = 0.3
        static let propertyDuration: Double = 0.2
    }
    
    // MARK: - Border
    enum Border {
        static let width: CGFloat = 2
    }
}
