//
//  BudgetCardView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct BudgetCardView: View {
    let budget: Budget
    let viewModel: BudgetsViewModel
    
    var body: some View {
        let spent = viewModel.spentAmount(for: budget)
        let status = viewModel.status(for: budget)
        let category = viewModel.availableCategories.first { $0.name == budget.categoryName }
        
        VStack(spacing: Constants.Spacing.m) {
            HStack(spacing: Constants.Spacing.m) {
                categoryIcon(category: category, status: status)
                categoryName
                Spacer()
                amountText(spent: spent, budget: budget, status: status)
            }
            progressBar(spent: spent, budget: budget, status: status)
        }
        .padding(Constants.Padding.m)
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
        .shadow(
            color: .black.opacity(Constants.Shadow.cardOpacity),
            radius: Constants.Shadow.cardRadius,
            x: 0,
            y: Constants.Shadow.cardY
        )
    }
    
    private func categoryIcon(category: Category?, status: BudgetStatus) -> some View {
        ZStack {
            Circle()
                .fill(status.color.opacity(0.15))
                .frame(width: 48, height: 48)
            Image(systemName: category?.iconSystemName ?? "dollarsign")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(status.color)
        }
    }
    
    private var categoryName: some View {
        Text(budget.categoryName)
            .font(.spendlystBody)
            .foregroundColor(.spendlystTextPrimary)
    }
    
    private func amountText(spent: Money, budget: Budget, status: BudgetStatus) -> some View {
        return HStack(spacing: Constants.Spacing.xs) {
            if status == .exceeded {
                Text(spent.formatted())
                    .foregroundColor(status.color)
            }
            Text("/")
                .foregroundColor(.spendlystTextSecondary)
            Text(budget.amount.formatted())
                .foregroundColor(.spendlystTextSecondary)
        }
        .font(.spendlystSubheadline)
    }
    
    private func progressBar(spent: Money, budget: Budget, status: BudgetStatus) -> some View {
        let spentValue = abs(Double(truncating: spent.amount as NSDecimalNumber))
        let budgetValue = Double(truncating: budget.amount.amount as NSDecimalNumber)
        let percentage = min(1.0, max(0.0, spentValue / budgetValue))
        
        return GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.spendlystDivider.opacity(0.3))
                    .frame(height: 8)
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(status.color)
                    .frame(width: geometry.size.width * percentage, height: 8)
            }
        }
        .frame(height: 8)
    }
}

