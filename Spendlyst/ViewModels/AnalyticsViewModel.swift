//
//  AnalyticsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftData

@MainActor
class AnalyticsViewModel: ObservableObject {
    enum Range { case week, month, year }
    
    @Published var range: Range = .week {
        didSet {
            loadData()
        }
    }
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
        
        let calendar = Calendar.current
        let now = Date()
        let startDate: Date
        
        switch range {
        case .week:
            startDate = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .month:
            startDate = calendar.date(byAdding: .day, value: -30, to: now) ?? now
        case .year:
            startDate = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        }
        
        let fetchedTransactions = persistenceService.fetchTransactions(
            startDate: startDate,
            endDate: now
        )
        
        transactions = fetchedTransactions.map { $0.toTransactionItem() }
    }
    
    func refresh() {
        loadData()
    }
    
    // MARK: - Filtering by selected range
    private var now: Date { Date() }
    
    private var startDate: Date {
        let cal = Calendar.current
        switch range {
        case .week:
            return cal.date(byAdding: .day, value: -7, to: now) ?? now
        case .month:
            return cal.date(byAdding: .day, value: -30, to: now) ?? now
        case .year:
            return cal.date(byAdding: .year, value: -1, to: now) ?? now
        }
    }
    
    private var filtered: [TransactionItem] {
        // Transactions are already filtered by date range when loaded
        transactions
    }
    
    // MARK: - Metrics
    var totalSpent: Money {
        Money(filtered.filter { $0.kind == .expense }.reduce(0.0) { $0 + Double(truncating: $1.amount.amount as NSDecimalNumber) })
    }
    
    var totalIncome: Money {
        Money(filtered.filter { $0.kind == .income }.reduce(0.0) { $0 + Double(truncating: $1.amount.amount as NSDecimalNumber) })
    }
    
    var categoryBreakdown: [(name: String, value: Double)] {
        let expenses = filtered.filter { $0.kind == .expense }
        let byCat = Dictionary(grouping: expenses, by: { $0.category ?? "Other" })
        return byCat.map { key, items in
            let sum = items.reduce(0.0) { $0 + Double(truncating: $1.amount.amount as NSDecimalNumber) }
            return (key, sum)
        }.sorted { $0.value > $1.value }
    }
    
    // MARK: - Chart Data
    struct ChartDataPoint: Identifiable, Equatable {
        let id = UUID()
        let date: Date
        let label: String
        let value: Double
    }
    
    var chartData: [ChartDataPoint] {
        let values = weeklyBuckets
        let labels = chartLabels
        let cal = Calendar.current
        
        // Generate corresponding dates for the x-axis
        var dates: [Date] = []
        switch range {
        case .week:
            dates = (0..<chartBins).map { i in
                cal.date(byAdding: .day, value: i - (chartBins - 1), to: now) ?? now
            }
        case .month:
            // Roughly weekly intervals
            dates = (0..<chartBins).map { i in
                cal.date(byAdding: .day, value: (i - (chartBins - 1)) * 5, to: now) ?? now
            }
        case .year:
            dates = (0..<chartBins).map { i in
                cal.date(byAdding: .month, value: i - (chartBins - 1), to: now) ?? now
            }
        }
        
        var points: [ChartDataPoint] = []
        let count = min(values.count, labels.count, dates.count)
        
        for i in 0..<count {
            points.append(ChartDataPoint(date: dates[i], label: labels[i], value: values[i]))
        }
        return points
    }
    
    var chartBins: Int {
        switch range {
        case .week: return 7   // 7 days
        case .month: return 6  // 6 buckets ~ weekly
        case .year: return 12  // 12 months
        }
    }
    
    var chartLabels: [String] {
        let cal = Calendar.current
        switch range {
        case .week:
            let fmt = DateFormatter()
            fmt.dateFormat = "E"
            return (0..<chartBins).map { i in
                let d = cal.date(byAdding: .day, value: i - (chartBins - 1), to: now) ?? now
                return fmt.string(from: d)
            }
        case .month:
            return (1...chartBins).map { "W\($0)" }
        case .year:
            let fmt = DateFormatter()
            fmt.dateFormat = "MMM"
            return (0..<chartBins).map { i in
                let d = cal.date(byAdding: .month, value: i - (chartBins - 1), to: now) ?? now
                return fmt.string(from: d)
            }
        }
    }
    
    var weeklyBuckets: [Double] {
        let totalInterval = now.timeIntervalSince(startDate)
        guard totalInterval > 0 else { return Array(repeating: 0.0, count: chartBins) }
        var buckets = Array(repeating: 0.0, count: chartBins)
        for tx in filtered where tx.kind == .expense {
            let progress = tx.date.timeIntervalSince(startDate) / totalInterval
            var idx = Int(progress * Double(chartBins))
            if idx >= chartBins { idx = chartBins - 1 }
            if idx < 0 { idx = 0 }
            buckets[idx] += Double(truncating: tx.amount.amount as NSDecimalNumber)
        }
        return buckets
    }
}


