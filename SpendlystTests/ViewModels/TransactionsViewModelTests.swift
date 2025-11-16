//
//  TransactionsViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Testing
@testable import Spendlyst

@Suite("TransactionsViewModel Tests")
struct TransactionsViewModelTests {
    
    @Test("Grouped sections should not be empty with seed data")
    func testGrouping() async {
        await MainActor.run {
            let vm = TransactionsViewModel()
            #expect(vm.groupedSections.isEmpty == false)
        }
    }
    
    @Test("Search should filter items")
    func testSearchFilters() async {
        await MainActor.run {
            let vm = TransactionsViewModel()
            vm.searchText = "Starbucks"
            let sections = vm.groupedSections
            let names = sections.flatMap { $0.items.map { $0.name } }
            #expect(names.contains("Starbucks Coffee"))
        }
    }
}


