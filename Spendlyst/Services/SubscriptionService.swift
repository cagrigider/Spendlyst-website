//
//  SubscriptionService.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import Foundation

struct SubscriptionCandidate: Identifiable {
    let id = UUID()
    let name: String
    let amount: Money
    let frequency: String // e.g., "Monthly (~30 days)"
    let confidence: Double // 0.0 to 1.0
    let relatedTransactions: [Transaction]
}

class SubscriptionService {
    static let shared = SubscriptionService()
    
    func detectSubscriptions(from transactions: [Transaction]) -> [SubscriptionCandidate] {
        // Only look at expenses
        let expenses = transactions.filter { $0.transactionKind == .expense && !$0.isRecurring }
        
        // Group by name (normalized)
        let grouped = Dictionary(grouping: expenses) { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        
        var candidates: [SubscriptionCandidate] = []
        
        for (name, txs) in grouped {
            // Need at least 2 transactions to establish a pattern
            guard txs.count >= 2 else { continue }
            
            // Sort by date
            let sorted = txs.sorted { $0.date < $1.date }
            
            // Check amounts
            let amounts = sorted.map { $0.amount }
            let avgAmount = amounts.reduce(0, +) / Decimal(amounts.count)
            
            // Check if amounts are consistent (variance < 10%)
            let isAmountConsistent = amounts.allSatisfy { amount in
                let diff = abs(amount - avgAmount)
                return diff <= (avgAmount * 0.1)
            }
            
            guard isAmountConsistent else { continue }
            
            // Check intervals
            var intervals: [TimeInterval] = []
            for i in 0..<(sorted.count - 1) {
                let interval = sorted[i+1].date.timeIntervalSince(sorted[i].date)
                intervals.append(interval)
            }
            
            let avgInterval = intervals.reduce(0, +) / Double(intervals.count)
            let days = avgInterval / 86400.0
            
            // We look for ~30 days (monthly) or ~7 days (weekly) or ~365 days (yearly)
            // Allow +/- 5 days margin for monthly
            
            var frequency = ""
            var confidence = 0.0
            
            if abs(days - 30) < 5 {
                frequency = "Monthly"
                confidence = 0.9
            } else if abs(days - 7) < 2 {
                frequency = "Weekly"
                confidence = 0.8
            } else if abs(days - 365) < 10 {
                frequency = "Yearly"
                confidence = 0.9
            }
            
            if confidence > 0 {
                // Check variance of intervals if count > 2
                if intervals.count > 1 {
                    // Simple check: are all intervals close to average?
                    let isIntervalConsistent = intervals.allSatisfy { interval in
                        abs(interval - avgInterval) < (86400 * 5) // within 5 days deviation
                    }
                    if !isIntervalConsistent { confidence -= 0.3 }
                }
                
                if confidence > 0.6 {
                    candidates.append(SubscriptionCandidate(
                        name: sorted.first?.name ?? name.capitalized,
                        amount: Money(avgAmount),
                        frequency: frequency,
                        confidence: confidence,
                        relatedTransactions: sorted
                    ))
                }
            }
        }
        
        return candidates
    }
}

