//
//  TransactionsViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Testing
import SwiftData
@testable import Spendlyst

@Suite("TransactionsViewModel Tests")
struct TransactionsViewModelTests {
    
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
    
    @Test("Grouped sections should not be empty with seed data")
    func testGrouping() async throws {
        let modelContext = try createTestModelContext()
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            // Seed some test data
            try? persistenceService.seedTestData()
            let vm = TransactionsViewModel(persistenceService: persistenceService)
            #expect(vm.groupedSections.isEmpty == false)
        }
    }
    
    @Test("Search should filter items")
    func testSearchFilters() async throws {
        let modelContext = try createTestModelContext()
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            // Create a test transaction with "Starbucks" in the name
            let transaction = Transaction(
                name: "Starbucks Coffee",
                amount: Decimal(-5.50),
                currencyCode: "USD",
                date: Date(),
                kind: .expense,
                category: "Food & Drink",
                paymentMethod: "Card"
            )
            try? persistenceService.saveTransaction(transaction)
            
            let vm = TransactionsViewModel(persistenceService: persistenceService)
            vm.searchText = "Starbucks"
            let sections = vm.groupedSections
            let names = sections.flatMap { $0.items.map { $0.name } }
            #expect(names.contains("Starbucks Coffee"))
        }
    }
}


