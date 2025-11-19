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
    
    private var persistenceService: PersistenceService?
    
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
        
        // Calculate balance delta (simplified - compare with previous period)
        // For now, set to 0 or calculate based on previous month
        balanceDeltaPct = 0.0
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
