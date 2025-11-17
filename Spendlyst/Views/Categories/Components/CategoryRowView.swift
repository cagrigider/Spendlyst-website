//
//  CategoryRowView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct CategoryRowView: View {
    let category: Category
    let onEdit: () -> Void
    
    var body: some View {
        HStack(spacing: Constants.Spacing.m) {
            categoryIcon
            categoryName
            Spacer()
            editButton
        }
        .padding(.horizontal, Constants.Padding.m)
        .padding(.vertical, Constants.Padding.m)
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
        .shadow(
            color: .black.opacity(Constants.Shadow.cardOpacity),
            radius: Constants.Shadow.cardRadius,
            x: 0,
            y: Constants.Shadow.cardY
        )
    }
    
    private var categoryIcon: some View {
        ZStack {
            Circle()
                .fill(category.colorToken.color.opacity(0.15))
                .frame(width: 44, height: 44)
            Image(systemName: category.iconSystemName)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(category.colorToken.color)
        }
    }
    
    private var categoryName: some View {
        Text(category.name)
            .font(.spendlystBody)
            .foregroundColor(.spendlystTextPrimary)
    }
    
    private var editButton: some View {
        Button(action: onEdit) {
            Image(systemName: "pencil")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.spendlystIconGray)
        }
    }
}

#Preview {
    CategoryRowView(
        category: Category(name: "Groceries", iconSystemName: "cart", colorToken: .coral),
        onEdit: {}
    )
    .padding()
}

