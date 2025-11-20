//
//  AddBudgetView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct AddBudgetView: View {
    @ObservedObject var viewModel: BudgetsViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isAmountFocused: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Constants.Spacing.l) {
                        headerSection
                        amountSection
                        categorySection
                    }
                    .padding(.horizontal, Constants.Padding.l)
                    .padding(.vertical, Constants.Padding.m)
                }
            }
            .navigationTitle(viewModel.editingBudget != nil ? "budgets.edit.title".localized : "budgets.add.title".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("budgets.button.cancel".localized) {
                        viewModel.cancelEditing()
                        dismiss()
                    }
                    .foregroundColor(.spendlystTextPrimary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("budgets.button.save".localized) {
                        viewModel.saveBudget()
                        dismiss()
                    }
                    .foregroundColor(.spendlystPrimary)
                    .disabled(!viewModel.isFormValid)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isAmountFocused = false
                    }
                    .foregroundColor(.spendlystPrimary)
                }
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text(viewModel.editingBudget != nil ? "budgets.edit.description".localized : "budgets.add.description".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
    }
    
    private var amountSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("budgets.field.amount".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            HStack {
                Text(Locale.current.currencySymbol ?? "$") // Dynamic Currency
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                TextField("budgets.field.amountPlaceholder".localized, text: $viewModel.amountText)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextPrimary)
                    .keyboardType(.decimalPad)
                    .focused($isAmountFocused)
            }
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
    
    private var categorySection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("budgets.field.category".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            Menu {
                ForEach(viewModel.availableCategories) { category in
                    Button(action: { viewModel.selectedCategory = category }) {
                        HStack {
                            Text(category.name)
                            if viewModel.selectedCategory?.id == category.id {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    if let category = viewModel.selectedCategory {
                        HStack(spacing: Constants.Spacing.s) {
                            Image(systemName: category.iconSystemName)
                                .foregroundColor(category.colorToken.color)
                            Text(category.name)
                                .foregroundColor(.spendlystTextPrimary)
                        }
                    } else {
                        Text("budgets.field.categoryPlaceholder".localized)
                            .foregroundColor(.spendlystTextSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.spendlystIconGray)
                }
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
    }
}

#Preview {
    AddBudgetView(viewModel: BudgetsViewModel())
}
