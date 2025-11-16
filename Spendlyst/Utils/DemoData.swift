//
//  DemoData.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation

struct DemoData {
    /// Deterministic random generator for reproducible demo data
    private static var rng = SeededGenerator(seed: 42)
    
    /// A large set of transactions across last 180 days for graphs/testing
    static let transactionsLarge: [TransactionItem] = {
        var results: [TransactionItem] = []
        let categories = [
            ("Food & Drink", "Card"),
            ("Transport", "Card"),
            ("Bills", "Bank Transfer"),
            ("Shopping", "Card"),
            ("Entertainment", "Card"),
            ("Health", "Card"),
            ("Other", "Cash")
        ]
        let now = Date()
        
        // Income once per month (Salary)
        for m in 0..<6 {
            if let date = Calendar.current.date(byAdding: .day, value: -(m*30 + 3), to: now) {
                let tx = TransactionItem(
                    name: "Salary",
                    amount: Money(3500.0),
                    date: date,
                    kind: .income,
                    category: "Income",
                    paymentMethod: nil
                )
                results.append(tx)
            }
        }
        
        // Create daily expenses for last 180 days
        for day in 0..<180 {
            guard let date = Calendar.current.date(byAdding: .day, value: -day, to: now) else { continue }
            // 1-4 expenses per day
            let expenseCount = Int.random(in: 1...4, using: &rng)
            for _ in 0..<expenseCount {
                let cat = categories.randomElement(using: &rng) ?? ("Other", "Cash")
                let amount = Double.random(in: 3.0...120.0, using: &rng)
                let tx = TransactionItem(
                    name: cat.0,
                    amount: Money(amount),
                    date: date.addingTimeInterval(Double.random(in: 0...(60*60*20), using: &rng)),
                    kind: .expense,
                    category: cat.0,
                    paymentMethod: cat.1
                )
                results.append(tx)
            }
        }
        return results.sorted { $0.date < $1.date }
    }()
}

// MARK: - Deterministic RNG

/// Simple deterministic random-number generator (LCG) to keep demo data stable
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { self.state = seed }
    mutating func next() -> UInt64 {
        state = 2862933555777941757 &* state &+ 3037000493
        return state
    }
}


