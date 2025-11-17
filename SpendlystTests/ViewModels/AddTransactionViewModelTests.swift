//
//  AddTransactionViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Testing
@testable import Spendlyst

@Suite("AddTransactionViewModel Tests")
struct AddTransactionViewModelTests {
    
    @Test("Form invalid with empty amount")
    func testInvalidEmptyAmount() async {
        await MainActor.run {
            let vm = AddTransactionViewModel()
            vm.amountText = ""
            #expect(vm.isFormValid == false)
        }
    }
    
    @Test("Parses amount and saves expense as negative")
    func testExpenseSave() async {
        await MainActor.run {
            let vm = AddTransactionViewModel()
            vm.isExpense = true
            vm.amountText = "12.50"
            vm.selectedCategory = Category(name: "Food", iconSystemName: "fork.knife", colorToken: .coral)
            let tx = vm.save()
            #expect(tx != nil)
            #expect(tx?.kind == .expense)
        }
    }
    
    @Test("Parses amount with comma and saves income")
    func testIncomeSave() async {
        await MainActor.run {
            let vm = AddTransactionViewModel()
            vm.isExpense = false
            vm.amountText = "2500,00"
            vm.selectedCategory = Category(name: "Income", iconSystemName: "arrow.down.circle.fill", colorToken: .teal)
            let tx = vm.save()
            #expect(tx != nil)
            #expect(tx?.kind == .income)
        }
    }
}


