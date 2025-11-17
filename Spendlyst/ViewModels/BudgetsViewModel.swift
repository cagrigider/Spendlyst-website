//
//  BudgetsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Combine

@MainActor
class BudgetsViewModel: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var isPresentingEditor: Bool = false
    @Published var editingBudget: Budget?
    
    // Editor state
    @Published var amountText: String = ""
    @Published var selectedCategory: Category?
    
    private var transactions: [TransactionItem] = []
    
    var availableCategories: [Category] {
        CategoriesViewModel.defaultCategories
    }
    
    init(budgets: [Budget] = []) {
        self.budgets = budgets.isEmpty ? [] : budgets
        loadTransactions()
        if budgets.isEmpty {
            seed()
        }
    }
    
    private func loadTransactions() {
        // In a real app, this would come from a service/repository
        // For now, use demo data
        transactions = DemoData.transactionsLarge
    }
    
    func seed() {
        budgets = [
            Budget(categoryName: "Groceries", amount: Money(500.0)),
            Budget(categoryName: "Dining Out", amount: Money(300.0)),
            Budget(categoryName: "Shopping", amount: Money(500.0)),
            Budget(categoryName: "Transport", amount: Money(200.0))
        ]
    }
    
    // MARK: - Budget Status Calculation
    
    func spentAmount(for budget: Budget) -> Money {
        let expenses = transactions.filter { transaction in
            transaction.kind == .expense &&
            transaction.category == budget.categoryName &&
            isDateInBudgetPeriod(transaction.date, budget: budget)
        }
        
        let total = expenses.reduce(0.0) { sum, tx in
            sum + abs(Double(truncating: tx.amount.amount as NSDecimalNumber))
        }
        
        return Money(total)
    }
    
    private func isDateInBudgetPeriod(_ date: Date, budget: Budget) -> Bool {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        
        // For now, budgets are monthly (current month)
        return date >= startOfMonth && date <= Date()
    }
    
    func status(for budget: Budget) -> BudgetStatus {
        let spent = spentAmount(for: budget)
        return BudgetStatus.status(for: spent, budget: budget.amount)
    }
    
    // MARK: - Grouped Budgets
    
    struct BudgetGroup {
        let status: BudgetStatus
        let budgets: [Budget]
        let totalAllocated: Money
        let totalSpent: Money
        let totalLeft: Money
        let totalOver: Money
    }
    
    var groupedBudgets: [BudgetGroup] {
        let onTrack = budgets.filter { status(for: $0) == .onTrack }
        let approaching = budgets.filter { status(for: $0) == .approachingLimit }
        let exceeded = budgets.filter { status(for: $0) == .exceeded }
        
        var groups: [BudgetGroup] = []
        
        if !onTrack.isEmpty {
            let allocatedDecimal = onTrack.reduce(Decimal(0)) { $0 + $1.amount.amount }
            let spentDecimal = onTrack.reduce(Decimal(0)) { $0 + spentAmount(for: $1).amount }
            let allocated = Money(allocatedDecimal)
            let spent = Money(spentDecimal)
            let left = Money(max(Decimal(0), allocatedDecimal - spentDecimal))
            groups.append(BudgetGroup(
                status: .onTrack,
                budgets: onTrack,
                totalAllocated: allocated,
                totalSpent: spent,
                totalLeft: left,
                totalOver: Money(Decimal(0))
            ))
        }
        
        if !approaching.isEmpty {
            let allocatedDecimal = approaching.reduce(Decimal(0)) { $0 + $1.amount.amount }
            let spentDecimal = approaching.reduce(Decimal(0)) { $0 + spentAmount(for: $1).amount }
            let allocated = Money(allocatedDecimal)
            let spent = Money(spentDecimal)
            let left = Money(max(Decimal(0), allocatedDecimal - spentDecimal))
            groups.append(BudgetGroup(
                status: .approachingLimit,
                budgets: approaching,
                totalAllocated: allocated,
                totalSpent: spent,
                totalLeft: left,
                totalOver: Money(Decimal(0))
            ))
        }
        
        if !exceeded.isEmpty {
            let allocatedDecimal = exceeded.reduce(Decimal(0)) { $0 + $1.amount.amount }
            let spentDecimal = exceeded.reduce(Decimal(0)) { $0 + spentAmount(for: $1).amount }
            let allocated = Money(allocatedDecimal)
            let spent = Money(spentDecimal)
            let over = Money(max(Decimal(0), spentDecimal - allocatedDecimal))
            groups.append(BudgetGroup(
                status: .exceeded,
                budgets: exceeded,
                totalAllocated: allocated,
                totalSpent: spent,
                totalLeft: Money(Decimal(0)),
                totalOver: over
            ))
        }
        
        return groups
    }
    
    // MARK: - Editor Actions
    
    var isFormValid: Bool {
        parsedAmount != nil && selectedCategory != nil
    }
    
    var parsedAmount: Money? {
        let cleaned = amountText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(cleaned), value > 0 else { return nil }
        return Money(value)
    }
    
    func startAdding() {
        editingBudget = nil
        amountText = ""
        selectedCategory = availableCategories.first
        isPresentingEditor = true
    }
    
    func startEditing(budget: Budget) {
        editingBudget = budget
        amountText = String(format: "%.2f", Double(truncating: budget.amount.amount as NSDecimalNumber))
        selectedCategory = availableCategories.first { $0.name == budget.categoryName }
        isPresentingEditor = true
    }
    
    func cancelEditing() {
        isPresentingEditor = false
        editingBudget = nil
    }
    
    func saveBudget() {
        guard isFormValid, let amount = parsedAmount, let category = selectedCategory else { return }
        
        let budget = Budget(
            id: editingBudget?.id ?? UUID(),
            categoryName: category.name,
            amount: amount,
            startDate: editingBudget?.startDate ?? Date(),
            endDate: editingBudget?.endDate
        )
        
        if let index = budgets.firstIndex(where: { $0.id == budget.id }) {
            budgets[index] = budget
        } else {
            budgets.append(budget)
        }
        
        isPresentingEditor = false
        editingBudget = nil
    }
    
    func deleteBudget(_ budget: Budget) {
        budgets.removeAll { $0.id == budget.id }
    }
}

