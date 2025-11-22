//
//  BudgetsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Combine
import SwiftData
import WidgetKit

@MainActor
class BudgetsViewModel: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var isPresentingEditor: Bool = false
    @Published var editingBudget: Budget?
    @Published var errorMessage: String?
    
    // Editor state
    @Published var amountText: String = ""
    @Published var selectedCategory: Category?
    @Published var selectedPeriod: BudgetPeriod = .monthly
    @Published var startDate: Date = Date()
    @Published var endDate: Date = Date().addingTimeInterval(86400 * 30)
    
    private var persistenceService: PersistenceService?
    private var categories: [CategoryData] = []
    
    private let storeKitService = StoreKitService.shared
    private let maxBudgetsForFreeUsers = 3
    
    var availableCategories: [Category] {
        let allCategories = categories.map { $0.toCategory() }
        
        // If editing an existing budget, include its current category
        if let editingBudget = editingBudget {
            return allCategories.filter { category in
                // Include categories without budgets OR the category of the budget being edited
                let hasBudget = budgets.contains { $0.categoryName == category.name }
                return !hasBudget || category.name == editingBudget.categoryName
            }
        } else {
            // When adding a new budget, exclude categories that already have budgets
            let categoriesWithBudgets = Set(budgets.map { $0.categoryName })
            return allCategories.filter { !categoriesWithBudgets.contains($0.name) }
        }
    }
    
    var canAddMoreBudgets: Bool {
        if storeKitService.isProUser {
            return true // Unlimited for pro users
        }
        return budgets.count < maxBudgetsForFreeUsers
    }
    
    var remainingBudgetSlots: Int {
        if storeKitService.isProUser {
            return Int.max
        }
        return max(0, maxBudgetsForFreeUsers - budgets.count)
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
        
        // If no categories exist, initialize default categories
        if categories.isEmpty {
            initializeDefaultCategories()
            categories = persistenceService.fetchCategories()
        }
        
        // Set default category if none selected
        if selectedCategory == nil && !availableCategories.isEmpty {
            selectedCategory = availableCategories.first
        }
    }
    
    private func initializeDefaultCategories() {
        guard let persistenceService = persistenceService else { return }
        let defaultCategories = CategoriesViewModel.defaultCategories
        for category in defaultCategories {
            let categoryData = CategoryData(
                name: category.name,
                iconSystemName: category.iconSystemName,
                colorToken: category.colorToken,
                isDefault: true
            )
            try? persistenceService.saveCategory(categoryData)
        }
    }
    
    // MARK: - Budget Status Calculation
    
    func spentAmount(for budget: Budget) -> Money {
        guard let persistenceService = persistenceService else { return Money(Decimal(0)) }
        
        let calendar = Calendar.current
        let now = Date()
        let queryStartDate: Date
        let queryEndDate: Date
        
        switch budget.period {
        case .monthly:
            queryStartDate = calendar.dateInterval(of: .month, for: now)?.start ?? now
            queryEndDate = now
        case .custom:
            queryStartDate = budget.startDate
            queryEndDate = budget.endDate ?? now
        }
        
        let spent = persistenceService.getSpentForBudget(
            BudgetData(from: budget),
            startDate: queryStartDate,
            endDate: queryEndDate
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
        // Check if user can add more budgets
        guard canAddMoreBudgets else {
            errorMessage = "You've reached the maximum of \(maxBudgetsForFreeUsers) budgets for free users. Upgrade to Pro for unlimited budgets."
            return
        }
        
        // Ensure categories are loaded before showing editor
        loadData()
        editingBudget = nil
        amountText = ""
        selectedCategory = availableCategories.first
        selectedPeriod = .monthly
        startDate = Date()
        endDate = Date().addingTimeInterval(86400 * 30)
        errorMessage = nil
        isPresentingEditor = true
    }
    
    func startEditing(budget: Budget) {
        editingBudget = budget
        amountText = String(format: "%.2f", Double(truncating: budget.amount.amount as NSDecimalNumber))
        selectedCategory = availableCategories.first { $0.name == budget.categoryName }
        selectedPeriod = budget.period
        startDate = budget.startDate
        endDate = budget.endDate ?? Date().addingTimeInterval(86400 * 30)
        errorMessage = nil
        isPresentingEditor = true
    }
    
    func cancelEditing() {
        isPresentingEditor = false
        editingBudget = nil
        errorMessage = nil
    }
    
    func saveBudget() {
        guard let persistenceService = persistenceService else {
            errorMessage = "Data service not initialized"
            return
        }
        
        guard isFormValid, let amount = parsedAmount, let category = selectedCategory else { return }
        
        // Check budget limit for free users when creating a new budget
        if editingBudget == nil && !canAddMoreBudgets {
            errorMessage = "You've reached the maximum of \(maxBudgetsForFreeUsers) budgets for free users. Upgrade to Pro for unlimited budgets."
            return
        }
        
        // Check if category already has a budget (when creating new budget)
        if editingBudget == nil {
            let existingBudgetForCategory = budgets.contains { $0.categoryName == category.name }
            if existingBudgetForCategory {
                errorMessage = "A budget for this category already exists."
                return
            }
        }
        
        if let existingBudget = editingBudget {
            // Update existing budget
            if let budgetData = persistenceService.fetchBudget(byId: existingBudget.id) {
                budgetData.categoryName = category.name
                budgetData.amount = amount.amount
                budgetData.currencyCode = amount.currencyCode
                budgetData.period = selectedPeriod.rawValue
                budgetData.startDate = startDate
                budgetData.endDate = selectedPeriod == .custom ? endDate : nil
                
                do {
                    try persistenceService.updateBudget(budgetData)
                    loadData() // Reload to update UI
                    NotificationCenter.default.post(name: .budgetsDidChange, object: nil)
                    WidgetCenter.shared.reloadTimelines(ofKind: "SpendlystWidget")
                    isPresentingEditor = false
                    editingBudget = nil
                    errorMessage = nil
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
                period: selectedPeriod,
                startDate: startDate,
                endDate: selectedPeriod == .custom ? endDate : nil
            )
            
            do {
                try persistenceService.saveBudget(budgetData)
                loadData() // Reload to update UI
                NotificationCenter.default.post(name: .budgetsDidChange, object: nil)
                WidgetCenter.shared.reloadTimelines(ofKind: "SpendlystWidget")
                isPresentingEditor = false
                editingBudget = nil
                errorMessage = nil
            } catch {
                errorMessage = "Failed to save budget: \(error.localizedDescription)"
            }
        }
    }
    
    func deleteBudget(_ budget: Budget) {
        guard let persistenceService = persistenceService else { return }
        
        if let budgetData = persistenceService.fetchBudget(byId: budget.id) {
            do {
                try persistenceService.deleteBudget(budgetData)
                loadData() // Reload to update UI
                NotificationCenter.default.post(name: .budgetsDidChange, object: nil)
                WidgetCenter.shared.reloadTimelines(ofKind: "SpendlystWidget")
            } catch {
                errorMessage = "Failed to delete budget: \(error.localizedDescription)"
            }
        }
    }
    
    func refresh() {
        loadData()
    }
}

