//
//  DashboardHomeViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Testing
import SwiftData
@testable import Spendlyst

@Suite("DashboardHomeViewModel Tests")
struct DashboardHomeViewModelTests {
    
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
    
    @Test("Initial seed creates transactions and computed properties work")
    func testInitialSeed() async throws {
        let modelContext = try createTestModelContext()
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            // Seed test data
            try? persistenceService.seedTestData()
            let vm = DashboardHomeViewModel(persistenceService: persistenceService)
            #expect(vm.transactions.isEmpty == false)
            #expect(vm.formattedBalance.isEmpty == false)
            #expect(vm.deltaText.contains("%"))
        }
    }
    
    @Test("Delta text formatting produces + for positive values")
    func testDeltaFormattingPositive() async {
        await MainActor.run {
            let vm = DashboardHomeViewModel()
            vm.balanceDeltaPct = 0.10
            #expect(vm.deltaText.hasPrefix("+"))
        }
    }
    
    @Test("Delta text formatting works for negative values")
    func testDeltaFormattingNegative() async {
        await MainActor.run {
            let vm = DashboardHomeViewModel()
            vm.balanceDeltaPct = -0.03
            #expect(vm.deltaText.contains("-"))
        }
    }
}
