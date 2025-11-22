//
//  Constants.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct Constants {
    // MARK: - Spacing
    struct Spacing {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Padding
    struct Padding {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    struct CornerRadius {
        static let xs: CGFloat = 6
        static let s: CGFloat = 12
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 32
    }
    
    // MARK: - Button Heights
    struct ButtonHeight {
        static let xSmall: CGFloat = 24
        static let small: CGFloat = 44
        static let medium: CGFloat = 50
        static let large: CGFloat = 56
        static let xLarge: CGFloat = 56
    }
    
    // MARK: - Icon Sizes
    struct IconSize {
        static let xs: CGFloat = 16
        static let s: CGFloat = 20
        static let m: CGFloat = 24
        static let l: CGFloat = 32
        static let xl: CGFloat = 40
    }
    
    // MARK: - Shadow
    struct Shadow {
        static let cardRadius: CGFloat = 12
        static let cardOpacity: Double = 0.08
        static let cardY: CGFloat = 4
        
        static let buttonRadius: CGFloat = 8
        static let buttonOpacity: Double = 0.1
        static let buttonY: CGFloat = 4
    }
    
    // MARK: - Website URLs
    struct WebsiteURLs {
        static let base = "https://cagrigider.github.io/Spendlyst-website"
        static let terms = "\(base)/terms.html"
        static let privacy = "\(base)/privacy.html"
        static let support = "\(base)/support.html"
    }
}
