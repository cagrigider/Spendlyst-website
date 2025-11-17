//
//  AddTransactionViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine

@MainActor
class AddTransactionViewModel: ObservableObject {
    @Published var isExpense: Bool = true
    @Published var amountText: String = ""
    @Published var selectedCategory: Category?
    @Published var date: Date = Date()
    @Published var time: Date = Date()
    @Published var note: String = ""
    @Published var isSaving: Bool = false
    @Published var paymentMethod: String = "Card"
    
    var availableCategories: [Category] {
        CategoriesViewModel.defaultCategories
    }
    
    init() {
        selectedCategory = availableCategories.first
    }
    
    var isFormValid: Bool {
        parsedAmount != nil && selectedCategory != nil && (isExpense ? !paymentMethod.isEmpty : true)
    }
    
    var parsedAmount: Money? {
        let cleaned = amountText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(cleaned) else { return nil }
        return Money(abs(value))
    }
    
    var kind: TransactionKind { isExpense ? .expense : .income }
    
    func toggleType(toExpense: Bool) {
        isExpense = toExpense
    }
    
    func save() -> TransactionItem? {
        guard isFormValid, let money = parsedAmount, let category = selectedCategory else { return nil }
        isSaving = true
        defer { isSaving = false }
        let combinedDate = combine(date: date, time: time)
        let finalAmount = isExpense ? Money(-abs(money.amount as NSDecimalNumber as Decimal)) : money
        return TransactionItem(
            name: category.name,
            amount: finalAmount,
            date: combinedDate,
            kind: kind,
            category: category.name,
            paymentMethod: isExpense ? paymentMethod : nil
        )
    }
    
    private func combine(date: Date, time: Date) -> Date {
        let cal = Calendar.current
        let d = cal.dateComponents([.year, .month, .day], from: date)
        let t = cal.dateComponents([.hour, .minute, .second], from: time)
        var comp = DateComponents()
        comp.year = d.year
        comp.month = d.month
        comp.day = d.day
        comp.hour = t.hour
        comp.minute = t.minute
        comp.second = t.second
        return cal.date(from: comp) ?? date
    }
}


