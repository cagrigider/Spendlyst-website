//
//  AddCategoryView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct AddCategoryView: View {
    @ObservedObject var viewModel: CategoriesViewModel
    @Environment(\.dismiss) private var dismiss
    
    private let availableIcons = [
        "cup.and.saucer", "fork.knife", "film.fill", "dumbbell.fill",
        "airplane", "graduationcap.fill", "cart", "tram.fill",
        "doc.text.fill", "heart.fill", "bag.fill", "house.fill"
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Constants.Spacing.l) {
                        categoryNameSection
                        
                        // Error message
                        if let errorMessage = viewModel.errorMessage {
                            errorSection(errorMessage)
                        }
                        
                        iconSelectionSection
                        colorSelectionSection
                    }
                    .padding(.horizontal, Constants.Padding.l)
                    .padding(.vertical, Constants.Padding.m)
                }
            }
            .navigationTitle(viewModel.isEditing ? "categories.edit.title".localized : "categories.add.title".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("categories.save".localized) {
                        viewModel.saveCategory()
                        if viewModel.errorMessage == nil {
                            dismiss()
                        }
                    }
                    .foregroundColor(.spendlystPrimary)
                    .disabled(!viewModel.isFormValid)
                }
            }
        }
    }
    
    private var categoryNameSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("categories.name.label".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            TextField("categories.name.placeholder".localized, text: $viewModel.name)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextPrimary)
                .padding(.horizontal, Constants.Padding.m)
                .padding(.vertical, Constants.Padding.m)
                .background(Color.spendlystCardBackground)
                .cornerRadius(Constants.CornerRadius.m)
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                        .stroke(Color.spendlystDivider, lineWidth: 1)
                )
        }
    }
    
    private var iconSelectionSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("categories.icon.label".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Constants.Spacing.m) {
                    ForEach(availableIcons, id: \.self) { iconName in
                        iconButton(iconName: iconName)
                    }
                }
                .padding(Constants.Padding.xs)
            }
        }
    }
    
    private func iconButton(iconName: String) -> some View {
        Button(action: { viewModel.selectedIconSystemName = iconName }) {
            ZStack {
                Circle()
                    .fill(viewModel.selectedIconSystemName == iconName ?
                          viewModel.selectedColorToken.color.opacity(0.2) :
                          Color.spendlystDivider.opacity(0.3))
                    .frame(width: 56, height: 56)
                Circle()
                    .stroke(viewModel.selectedIconSystemName == iconName ?
                           viewModel.selectedColorToken.color :
                           Color.clear, lineWidth: 2)
                    .frame(width: 56, height: 56)
                Image(systemName: iconName)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(viewModel.selectedIconSystemName == iconName ?
                                   viewModel.selectedColorToken.color :
                                   .spendlystIconGray)
            }
        }
    }
    
    private var colorSelectionSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("categories.color.label".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Constants.Spacing.m) {
                    ForEach(CategoryColorToken.allCases) { token in
                        colorButton(token: token)
                    }
                }
                .padding(Constants.Padding.xs)
            }
        }
    }
    
    private func colorButton(token: CategoryColorToken) -> some View {
        Button(action: { viewModel.selectedColorToken = token }) {
            ZStack {
                Circle()
                    .fill(token.color)
                    .frame(width: 44, height: 44)
                if viewModel.selectedColorToken == token {
                    Circle()
                        .stroke(Color.spendlystTextPrimary, lineWidth: 3)
                        .frame(width: 44, height: 44)
                }
            }
        }
    }
    
    private func errorSection(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text(message)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextPrimary)
            Spacer()
        }
        .padding(.horizontal, Constants.Padding.m)
        .padding(.vertical, Constants.Padding.s)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(Constants.CornerRadius.m)
    }
}

#Preview {
    AddCategoryView(viewModel: CategoriesViewModel())
}

