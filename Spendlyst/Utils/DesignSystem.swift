//
//  DesignSystem.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

// MARK: - Colors
extension Color {
    static let spendlystPrimary = Color(hex: "2C8AFF")
    static let spendlystSecondary = Color(hex: "0E6FFF")
    static let spendlystAccent = Color(hex: "1FD8A4")
    static let spendlystBackground = Color(hex: "F5F7FA")
    static let spendlystCardBackground = Color.white
    static let spendlystTextPrimary = Color(hex: "0A0A0A")
    static let spendlystTextSecondary = Color(hex: "6F7680")
    static let spendlystIconGray = Color(hex: "AEB4BC")
    static let spendlystDivider = Color(hex: "E6E9EF")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
extension Font {
    static let spendlystTitle = Font.system(size: 28, weight: .bold, design: .default)
    static let spendlystHeadline = Font.system(size: 22, weight: .semibold, design: .default)
    static let spendlystBody = Font.system(size: 16, weight: .regular, design: .default)
    static let spendlystSubheadline = Font.system(size: 18, weight: .semibold, design: .default)
    static let spendlystCaption = Font.system(size: 14, weight: .regular, design: .default)
}

// MARK: - Spacing & Corner Radius (Convenience extensions using Constants)
extension CGFloat {
    // Spacing
    static let spacingXS = Constants.Spacing.xs
    static let spacingS = Constants.Spacing.s
    static let spacingM = Constants.Spacing.m
    static let spacingL = Constants.Spacing.l
    static let spacingXL = Constants.Spacing.xl
    static let spacingXXL = Constants.Spacing.xxl
    
    // Corner Radius
    static let cornerRadiusS = Constants.CornerRadius.s
    static let cornerRadiusM = Constants.CornerRadius.m
    static let cornerRadiusL = Constants.CornerRadius.l

    static let buttonHeightS = Constants.ButtonHeight.small
    static let buttonHeightM = Constants.ButtonHeight.medium
    static let buttonHeightL = Constants.ButtonHeight.large
}

// MARK: - Shadow
struct SpendlystShadow {
    static let card = Shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}
