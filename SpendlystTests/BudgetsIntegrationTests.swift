//
//  BudgetsIntegrationTests.swift
//  SpendlystTests
//
//  Created by Spendlyst Team on 22.11.2025.
//

import Foundation
import Testing
import SwiftData
@testable import Spendlyst

@Suite("Budgets Integration Tests")
struct BudgetsIntegrationTests {
    
    private func createTestModelContext() throws -> ModelContext {
        let schema = Schema([
            Transaction.self,
            CategoryData.self,
            BudgetData.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return ModelContext(container)
    }
    
    @Test("Adding a transaction updates budget spent amount")
    func testTransactionUpdatesBudget() async throws {
        let modelContext = try createTestModelContext()
        
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let budgetsViewModel = BudgetsViewModel(persistenceService: persistenceService)
            
            // 1. Create a Category
            let categoryName = "Food"
            let categoryData = CategoryData(
                name: categoryName,
                iconSystemName: "cart",
                colorToken: .coral,
                isDefault: false
            )
            try? persistenceService.saveCategory(categoryData)
            
            // 2. Create a Budget for that Category
            let budgetAmount = Decimal(1000)
            let budgetData = BudgetData(
                categoryName: categoryName,
                amount: budgetAmount,
                currencyCode: "USD",
                startDate: Date()
            )
            try? persistenceService.saveBudget(budgetData)
            
            // Refresh ViewModel to load the new budget
            budgetsViewModel.loadData()
            
            guard let budget = budgetsViewModel.budgets.first else {
                #expect(Bool(false), "Budget should have been created")
                return
            }
            
            // 3. Check initial spent amount (should be 0)
            let initialSpent = budgetsViewModel.spentAmount(for: budget)
            #expect(initialSpent.amount == 0)
            
            // 4. Add a Transaction for that Category
            let transactionAmount = Decimal(50)
            let transaction = Transaction(
                name: "Groceries",
                amount: -transactionAmount, // Expense is negative
                currencyCode: "USD",
                date: Date(),
                kind: .expense,
                category: categoryName
            )
            try? persistenceService.saveTransaction(transaction)
            
            // 5. Check spent amount again
            // Note: spentAmount(for:) queries the database dynamically
            let updatedSpent = budgetsViewModel.spentAmount(for: budget)
            
            #expect(updatedSpent.amount == transactionAmount)
            
            // 6. Verify Status
            let status = budgetsViewModel.status(for: budget)
            #expect(status == .onTrack) // 50 / 1000 = 5%
        }
    }
    
    @Test("Budget status changes to exceeded when spending goes over limit")
    func testBudgetExceeded() async throws {
        let modelContext = try createTestModelContext()
        
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let budgetsViewModel = BudgetsViewModel(persistenceService: persistenceService)
            
            // 1. Setup Data
            let categoryName = "Entertainment"
            let categoryData = CategoryData(name: categoryName, iconSystemName: "tv", colorToken: .purple)
            try? persistenceService.saveCategory(categoryData)
            
            let budgetLimit = Decimal(100)
            let budgetData = BudgetData(categoryName: categoryName, amount: budgetLimit)
            try? persistenceService.saveBudget(budgetData)
            
            budgetsViewModel.loadData()
            guard let budget = budgetsViewModel.budgets.first else { return }
            
            // 2. Spend over the limit
            let transaction = Transaction(
                name: "Concert",
                amount: -Decimal(150),
                currencyCode: "USD",
                date: Date(),
                kind: .expense,
                category: categoryName
            )
            try? persistenceService.saveTransaction(transaction)
            
            // 3. Verify
            let spent = budgetsViewModel.spentAmount(for: budget)
            #expect(spent.amount == 150)
            
            let status = budgetsViewModel.status(for: budget)
            #expect(status == .exceeded)
        }
    }
}

