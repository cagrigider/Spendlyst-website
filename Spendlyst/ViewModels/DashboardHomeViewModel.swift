//
//  DashboardHomeViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine

@MainActor
class DashboardHomeViewModel: ObservableObject {
    @Published var userName: String = "Alex"
    @Published var currentBalance: Money = Money(1234.56)
    @Published var balanceDeltaPct: Double = 0.025
    @Published var thisWeekSpent: Money = Money(250.75)
    @Published var thisMonthSpent: Money = Money(834.10)
    @Published var transactions: [TransactionItem] = []
    
    init() {
        seed()
    }
    
    func seed() {
        let now = Date()
        transactions = [
            TransactionItem(
                name: "Zara",
                amount: Money(75.50),
                date: now,
                kind: .expense,
                category: "Shopping",
                paymentMethod: "Card"
            ),
            TransactionItem(
                name: "Monthly Salary",
                amount: Money(2500.00),
                date: Calendar.current.date(byAdding: .day, value: -1, to: now)!,
                kind: .income,
                category: "Income",
                paymentMethod: nil
            ),
            TransactionItem(
                name: "Starbucks",
                amount: Money(6.25),
                date: Calendar.current.date(byAdding: .day, value: -1, to: now)!,
                kind: .expense,
                category: "Food & Drink",
                paymentMethod: "Apple Pay"
            ),
            TransactionItem(
                name: "Netflix Subscription",
                amount: Money(15.99),
                date: Calendar.current.date(byAdding: .day, value: -20, to: now)!,
                kind: .expense,
                category: "Entertainment",
                paymentMethod: "Card"
            )
        ]
    }
    
    var formattedBalance: String {
        currentBalance.formatted()
    }
    
    var deltaText: String {
        let pct = Int(balanceDeltaPct * 100)
        return "\(pct >= 0 ? "+" : "")\(pct)%"
    }
}
