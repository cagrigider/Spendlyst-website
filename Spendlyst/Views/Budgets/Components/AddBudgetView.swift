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
                        
                        // Error message
                        if let errorMessage = viewModel.errorMessage {
                            errorSection(errorMessage)
                        }
                        
                        // Budget limit info for free users
                        if !viewModel.canAddMoreBudgets {
                            budgetLimitSection
                        }
                        
                        amountSection
                        categorySection
                        periodSection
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
                        if viewModel.errorMessage == nil {
                            dismiss()
                        }
                    }
                    .foregroundColor(.spendlystPrimary)
                    .disabled(!viewModel.isFormValid || viewModel.availableCategories.isEmpty || !viewModel.canAddMoreBudgets)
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
                Text(LocaleManager.shared.preferredCurrencySymbol) // Dynamic Currency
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
    
    private var periodSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("Budget Period") // TODO: Localize
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            
            VStack(spacing: 0) {
                Picker("Period", selection: $viewModel.selectedPeriod) {
                    ForEach(BudgetPeriod.allCases) { period in
                        Text(period.localizedName).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                if viewModel.selectedPeriod == .custom {
                    Divider()
                    
                    VStack(spacing: Constants.Spacing.m) {
                        DatePicker("Start Date", selection: $viewModel.startDate, displayedComponents: .date)
                            .font(.spendlystBody)
                            .foregroundColor(.spendlystTextPrimary)
                        
                        DatePicker("End Date", selection: $viewModel.endDate, in: viewModel.startDate..., displayedComponents: .date)
                            .font(.spendlystBody)
                            .foregroundColor(.spendlystTextPrimary)
                    }
                    .padding()
                }
            }
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.m)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                    .stroke(Color.spendlystDivider, lineWidth: 1)
            )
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
    
    private var budgetLimitSection: some View {
        HStack {
            Image(systemName: "info.circle.fill")
                .foregroundColor(.blue)
            VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                Text("Budget Limit Reached")
                    .font(.spendlystSubheadline)
                    .foregroundColor(.spendlystTextPrimary)
                Text("Free users can create up to 3 budgets. Upgrade to Pro for unlimited budgets.")
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, Constants.Padding.m)
        .padding(.vertical, Constants.Padding.m)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(Constants.CornerRadius.m)
    }
}

#Preview {
    AddBudgetView(viewModel: BudgetsViewModel())
}
