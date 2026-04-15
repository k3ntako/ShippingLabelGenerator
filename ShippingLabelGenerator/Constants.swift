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

    // MARK: - Platform
    // All platform-specific values live here. To change the look on one
    // platform, update the value for that platform's branch only.
    enum Platform {
        #if os(iOS)
        static let headerIconSize: CGFloat = 40
        static let homeNavigationTitle = "Shipping Label Generator"
        static let homeTopPadding: CGFloat = 0       // uniform .padding() handles it
        #else
        static let headerIconSize: CGFloat = 64
        static let homeNavigationTitle = ""
        static let homeTopPadding: CGFloat = 16
        #endif
        static let windowWidth: CGFloat = 450
        static let windowHeight: CGFloat = 650
    }
}

// MARK: - Platform View Extensions
// Compound modifier combos that differ by platform. Adding a new platform
// value? Update the constant above and, if the modifier structure changes,
// update the extension below.
extension View {
    /// Applies the correct frame for the home screen on each platform.
    func platformHomeFrame() -> some View {
        #if os(macOS)
        self.frame(width: AppConstants.Platform.windowWidth,
                   height: AppConstants.Platform.windowHeight)
        #else
        self.frame(maxWidth: .infinity, maxHeight: .infinity)
        #endif
    }

    /// Applies the correct padding for the home screen content on each platform.
    func platformHomePadding() -> some View {
        #if os(macOS)
        self.padding(.horizontal)
            .padding(.bottom)
            .padding(.top, AppConstants.Platform.homeTopPadding)
        #else
        self.padding()
        #endif
    }
}
