//
//  AddTransactionViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Testing
import SwiftData
@testable import Spendlyst

@Suite("AddTransactionViewModel Tests")
struct AddTransactionViewModelTests {
    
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
    
    @Test("Form invalid with empty amount")
    func testInvalidEmptyAmount() async {
        await MainActor.run {
            let vm = AddTransactionViewModel()
            vm.amountText = ""
            #expect(vm.isFormValid == false)
        }
    }
    
    @Test("Parses amount and saves expense as negative")
    func testExpenseSave() async throws {
        let modelContext = try createTestModelContext()
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let vm = AddTransactionViewModel(persistenceService: persistenceService)
            
            vm.isExpense = true
            vm.amountText = "12.50"
            vm.selectedCategory = Category(name: "Food", iconSystemName: "fork.knife", colorToken: .coral)
            
            let success = vm.save()
            #expect(success == true)
            
            // Verify transaction was saved
            let transactions = persistenceService.fetchTransactions(kind: .expense)
            #expect(transactions.count == 1)
            let transaction = transactions.first!
            #expect(transaction.transactionKind == .expense)
            #expect(transaction.amount < Decimal(0)) // Expense should be negative
        }
    }
    
    @Test("Parses amount with comma and saves income")
    func testIncomeSave() async throws {
        let modelContext = try createTestModelContext()
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let vm = AddTransactionViewModel(persistenceService: persistenceService)
            
            vm.isExpense = false
            vm.amountText = "2500,00"
            vm.selectedCategory = Category(name: "Income", iconSystemName: "arrow.down.circle.fill", colorToken: .teal)
            
            let success = vm.save()
            #expect(success == true)
            
            // Verify transaction was saved
            let transactions = persistenceService.fetchTransactions(kind: .income)
            #expect(transactions.count == 1)
            let transaction = transactions.first!
            #expect(transaction.transactionKind == .income)
            #expect(transaction.amount > Decimal(0)) // Income should be positive
        }
    }
}


