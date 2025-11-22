//
//  DesignSystem.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

// MARK: - Colors (from Assets)
extension Color {
    // Brand
    static let spendlystPrimary = Color("SpendlystAppPrimary")
    static let spendlystSecondary = Color("SpendlystAppSecondary")
    static let spendlystAccent = Color("Accent")
    
    // Surfaces
    static let spendlystBackground = Color("Background")
    static let spendlystCardBackground = Color("CardBackground")
    
    // Content
    static let spendlystTextPrimary = Color("TextPrimary")
    static let spendlystTextSecondary = Color("TextSecondary")
    
    // UI
    static let spendlystIconGray = Color("IconGray")
    static let spendlystDivider = Color("Divider")
    
    // Category palette
    static let spendlystCategoryCoral = Color("CategoryCoral")
    static let spendlystCategoryOrange = Color("CategoryOrange")
    static let spendlystCategoryYellow = Color("CategoryYellow")
    static let spendlystCategoryLime = Color("CategoryLime")
    static let spendlystCategoryTeal = Color("CategoryTeal")
    static let spendlystCategoryCyan = Color("CategoryCyan")
    static let spendlystCategoryPurple = Color("CategoryPurple")
    static let spendlystCategoryGreen = Color("CategoryGreen")
}

// MARK: - Typography
extension Font {
    static let spendlystTitle = Font.system(size: 28, weight: .bold, design: .default)
    static let spendlystHeadline = Font.system(size: 22, weight: .semibold, design: .default)
    static let spendlystBody = Font.system(size: 16, weight: .regular, design: .default)
    static let spendlystSubheadline = Font.system(size: 18, weight: .semibold, design: .default)
    static let spendlystCaption = Font.system(size: 14, weight: .regular, design: .default)
    static let spendlystCaption2 = Font.system(size: 12, weight: .regular, design: .default)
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

    static let buttonHeightXS = Constants.ButtonHeight.xSmall
    static let buttonHeightS = Constants.ButtonHeight.small
    static let buttonHeightM = Constants.ButtonHeight.medium
    static let buttonHeightL = Constants.ButtonHeight.large
    static let buttonHeightXL = Constants.ButtonHeight.xLarge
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
