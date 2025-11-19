//
//  BudgetsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Combine
import SwiftData

@MainActor
class BudgetsViewModel: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var isPresentingEditor: Bool = false
    @Published var editingBudget: Budget?
    @Published var errorMessage: String?
    
    // Editor state
    @Published var amountText: String = ""
    @Published var selectedCategory: Category?
    
    private var persistenceService: PersistenceService?
    private var categories: [CategoryData] = []
    
    var availableCategories: [Category] {
        categories.map { $0.toCategory() }
    }
    
    init(persistenceService: PersistenceService? = nil) {
        self.persistenceService = persistenceService
        if persistenceService != nil {
            loadData()
        }
    }
    
    func setModelContext(_ modelContext: ModelContext) {
        if persistenceService == nil {
            persistenceService = PersistenceService(modelContext: modelContext)
            loadData()
        }
    }
    
    func loadData() {
        guard let persistenceService = persistenceService else { return }
        
        // Load budgets
        let budgetData = persistenceService.fetchBudgets()
        budgets = budgetData.map { $0.toBudget() }
        
        // Load categories
        categories = persistenceService.fetchCategories()
        if selectedCategory == nil {
            selectedCategory = availableCategories.first
        }
    }
    
    // MARK: - Budget Status Calculation
    
    func spentAmount(for budget: Budget) -> Money {
        guard let persistenceService = persistenceService else { return Money(Decimal(0)) }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        
        let spent = persistenceService.getSpentForBudget(
            BudgetData(from: budget),
            startDate: startOfMonth,
            endDate: now
        )
        
        return Money(spent)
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
        guard let persistenceService = persistenceService else {
            errorMessage = "Data service not initialized"
            return
        }
        
        guard isFormValid, let amount = parsedAmount, let category = selectedCategory else { return }
        
        if let editingBudget = editingBudget {
            // Update existing budget
            if let budgetData = persistenceService.fetchBudget(byId: editingBudget.id) {
                budgetData.categoryName = category.name
                budgetData.amount = amount.amount
                budgetData.currencyCode = amount.currencyCode
                do {
                    try persistenceService.updateBudget(budgetData)
                    loadData() // Reload to update UI
                } catch {
                    errorMessage = "Failed to update budget: \(error.localizedDescription)"
                }
            }
        } else {
            // Create new budget
            let budgetData = BudgetData(
                categoryName: category.name,
                amount: amount.amount,
                currencyCode: amount.currencyCode,
                startDate: Date(),
                endDate: nil
            )
            
            do {
                try persistenceService.saveBudget(budgetData)
                loadData() // Reload to update UI
            } catch {
                errorMessage = "Failed to save budget: \(error.localizedDescription)"
            }
        }
        
        isPresentingEditor = false
        editingBudget = nil
        errorMessage = nil
    }
    
    func deleteBudget(_ budget: Budget) {
        guard let persistenceService = persistenceService else { return }
        
        if let budgetData = persistenceService.fetchBudget(byId: budget.id) {
            do {
                try persistenceService.deleteBudget(budgetData)
                loadData() // Reload to update UI
            } catch {
                errorMessage = "Failed to delete budget: \(error.localizedDescription)"
            }
        }
    }
    
    func refresh() {
        loadData()
    }
}

