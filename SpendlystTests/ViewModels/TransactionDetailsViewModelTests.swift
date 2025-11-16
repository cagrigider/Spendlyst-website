//
//  TransactionDetailsViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Testing
import Foundation
@testable import Spendlyst

@Suite("TransactionDetailsViewModel Tests")
struct TransactionDetailsViewModelTests {
    
    @Test("Formatting reflects income and expense correctly")
    func testFormatting() async {
        await MainActor.run {
            let income = TransactionItem(
                name: "Salary",
                amount: Money(1000.0),
                date: Date(),
                kind: .income,
                category: "Income",
                paymentMethod: nil
            )
            let vmIncome = TransactionDetailsViewModel(item: income)
            #expect(vmIncome.formattedAmount.hasPrefix("+"))
            #expect(vmIncome.amountColorIsIncome)
            
            let expense = TransactionItem(
                name: "Groceries",
                amount: Money(78.5),
                date: Date(),
                kind: .expense,
                category: "Food",
                paymentMethod: nil
            )
            let vmExpense = TransactionDetailsViewModel(item: expense)
            #expect(vmExpense.formattedAmount.hasPrefix("-"))
            #expect(vmExpense.amountColorIsIncome == false)
        }
    }
}


