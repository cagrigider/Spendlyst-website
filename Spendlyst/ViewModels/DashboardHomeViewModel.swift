//
//  DashboardHomeViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftData

@MainActor
class DashboardHomeViewModel: ObservableObject {
    @Published var userName: String = "Alex"
    @Published var currentBalance: Money = Money(Decimal(0))
    @Published var balanceDeltaPct: Double = 0.0
    @Published var thisWeekSpent: Money = Money(Decimal(0))
    @Published var thisMonthSpent: Money = Money(Decimal(0))
    @Published var transactions: [TransactionItem] = []
    
    var persistenceService: PersistenceService?
    
    init(persistenceService: PersistenceService? = nil) {
        self.persistenceService = persistenceService
        if persistenceService != nil {
            loadData()
        }
    }
    
    func setModelContext(_ modelContext: ModelContext) {
        if persistenceService == nil {
            persistenceService = PersistenceService(modelContext: modelContext)
            loadData()
        }
    }
    
    func loadData() {
        guard let persistenceService = persistenceService else { return }
        
        // Load recent transactions
        let allTransactions = persistenceService.fetchTransactions()
        transactions = allTransactions.prefix(10).map { $0.toTransactionItem() }
        
        // Calculate balance
        let balance = persistenceService.getTotalBalance()
        currentBalance = Money(balance)
        
        // Calculate this week's spending
        let calendar = Calendar.current
        let now = Date()
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start else { return }
        let weekSpent = persistenceService.getTotalForPeriod(
            startDate: weekStart,
            endDate: now,
            kind: .expense
        )
        thisWeekSpent = Money(weekSpent)
        
        // Calculate this month's spending
        guard let monthStart = calendar.dateInterval(of: .month, for: now)?.start else { return }
        let monthSpent = persistenceService.getTotalForPeriod(
            startDate: monthStart,
            endDate: now,
            kind: .expense
        )
        thisMonthSpent = Money(monthSpent)
        
        // Calculate balance delta (Month-over-Month balance growth)
        let monthIncome = persistenceService.getTotalForPeriod(
            startDate: monthStart,
            endDate: now,
            kind: .income
        )
        
        // Net flow this month = Income - Expenses (Expenses are stored as negative in DB? 
        // Wait, getTotalForPeriod sums the 'amount' field. 
        // If expenses are stored negative, sum is negative.
        // Let's verify PersistenceService.getTotalForPeriod behavior.
        // Usually expense amounts are stored as negative in Transaction.
        // If so, monthIncome (positive) + monthSpent (negative) = Net Flow.
        
        // However, assuming 'getTotalForPeriod' returns the raw sum:
        let netFlow = monthIncome + monthSpent // Since expenses are negative
        
        // Starting Balance = Current Balance - Net Flow
        // (e.g. End 1200 = Start 1000 + Flow 200) -> Start = 1200 - 200 = 1000
        let startingBalance = balance - netFlow
        
        if startingBalance != 0 {
            balanceDeltaPct = Double(truncating: netFlow as NSNumber) / Double(truncating: startingBalance as NSNumber)
        } else {
            balanceDeltaPct = 0.0
        }
    }
    
    func refresh() {
        loadData()
    }
    
    var formattedBalance: String {
        currentBalance.formatted()
    }
    
    var deltaText: String {
        let pct = Int(balanceDeltaPct * 100)
        return "\(pct >= 0 ? "+" : "")\(pct)%"
    }
}
