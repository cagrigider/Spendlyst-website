//
//  TransactionsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine

@MainActor
class TransactionsViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var items: [TransactionItem] = []
    @Published var selectedCategory: String? = nil
    @Published var selectedPaymentMethod: String? = nil
    @Published var selectedTransactionKind: TransactionKind? = nil
    
    init() {
        seed()
    }
    
    func seed() {
        let now = Date()
        items = [
            TransactionItem(name: "Groceries", amount: Money(45.20), date: now, kind: .expense, category: "Food & Drink", paymentMethod: "Card"),
            TransactionItem(name: "Starbucks Coffee", amount: Money(5.75), date: Calendar.current.date(byAdding: .minute, value: -90, to: now)!, kind: .expense, category: "Food & Drink", paymentMethod: "Apple Pay"),
            TransactionItem(name: "Netflix Subscription", amount: Money(15.49), date: Calendar.current.date(byAdding: .day, value: -1, to: now)!, kind: .expense, category: "Entertainment", paymentMethod: "Card"),
            TransactionItem(name: "Monthly Salary", amount: Money(3500.00), date: Calendar.current.date(byAdding: .day, value: -32, to: now)!, kind: .income, category: "Income", paymentMethod: nil)
        ]
    }
    
    var groupedSections: [(title: String, items: [TransactionItem])] {
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        let filtered = items.filter { item in
            guard !searchText.isEmpty else { return true }
            return item.name.localizedCaseInsensitiveContains(searchText) ||
                   (item.category?.localizedCaseInsensitiveContains(searchText) ?? false)
        }.filter { item in
            if let kind = selectedTransactionKind {
                if item.kind != kind { return false }
            }
            if let cat = selectedCategory, !cat.isEmpty {
                if !(item.category?.localizedCaseInsensitiveContains(cat) ?? false) { return false }
            }
            if let pm = selectedPaymentMethod, !pm.isEmpty {
                if (item.paymentMethod ?? "").localizedCaseInsensitiveContains(pm) == false { return false }
            }
            return true
        }
        
        let todayItems = filtered.filter { calendar.isDate($0.date, inSameDayAs: today) }
        let yesterdayItems = filtered.filter { calendar.isDate($0.date, inSameDayAs: yesterday) }
        let earlierItems = filtered.filter { !calendar.isDate($0.date, inSameDayAs: today) && !calendar.isDate($0.date, inSameDayAs: yesterday) }
        
        var sections: [(String, [TransactionItem])] = []
        if !todayItems.isEmpty { sections.append(("transactions.section.today".localized, todayItems)) }
        if !yesterdayItems.isEmpty { sections.append(("transactions.section.yesterday".localized, yesterdayItems)) }
        if !earlierItems.isEmpty { sections.append(("transactions.section.earlier".localized, earlierItems)) }
        return sections
    }
    
    var availableCategories: [String] {
        Array(Set(items.compactMap { $0.category })).sorted()
    }
    
    var availablePaymentMethods: [String] {
        Array(Set(items.compactMap { $0.paymentMethod })).sorted()
    }
}
