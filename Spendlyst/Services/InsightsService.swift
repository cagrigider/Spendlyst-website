//
//  InsightsService.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import Foundation

struct SpendingInsight: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let type: InsightType
    let priority: InsightPriority
    let relatedData: [String: Any]?
    
    enum InsightType {
        case spendingTrend
        case budgetAlert
        case savingsOpportunity
        case unusualPattern
        case categoryAnalysis
    }
    
    enum InsightPriority {
        case high
        case medium
        case low
    }
}

@MainActor
class InsightsService {
    static let shared = InsightsService()
    
    private init() {}
    
    // MARK: - Generate Insights
    
    func generateInsights(
        transactions: [Transaction],
        budgets: [BudgetData],
        persistenceService: PersistenceService
    ) -> [SpendingInsight] {
        var insights: [SpendingInsight] = []
        
        // Budget insights
        insights.append(contentsOf: generateBudgetInsights(budgets: budgets, persistenceService: persistenceService))
        
        // Spending trend insights
        insights.append(contentsOf: generateSpendingTrendInsights(transactions: transactions, persistenceService: persistenceService))
        
        // Unusual spending insights
        insights.append(contentsOf: generateUnusualSpendingInsights(transactions: transactions))
        
        // Category analysis insights
        insights.append(contentsOf: generateCategoryAnalysisInsights(transactions: transactions, persistenceService: persistenceService))
        
        // Savings opportunity insights
        insights.append(contentsOf: generateSavingsOpportunityInsights(transactions: transactions, persistenceService: persistenceService))
        
        // Sort by priority (high first)
        return insights.sorted { $0.priority.rawValue < $1.priority.rawValue }
    }
    
    // MARK: - Budget Insights
    
    private func generateBudgetInsights(
        budgets: [BudgetData],
        persistenceService: PersistenceService
    ) -> [SpendingInsight] {
        var insights: [SpendingInsight] = []
        
        for budget in budgets {
            let budgetModel = budget.toBudget()
            let spent = calculateSpentForBudget(budget: budgetModel, persistenceService: persistenceService)
            let spentValue = Double(truncating: spent.amount as NSDecimalNumber)
            let budgetValue = Double(truncating: budgetModel.amount.amount as NSDecimalNumber)
            
            guard budgetValue > 0 else { continue }
            
            let percentage = spentValue / budgetValue
            
            // Budget exceeded
            if percentage >= 1.0 {
                let overAmount = Money(max(Decimal(0), spent.amount - budgetModel.amount.amount))
                insights.append(SpendingInsight(
                    title: "Budget Exceeded",
                    description: "Your \(budget.categoryName) budget has been exceeded by \(overAmount.formatted()).",
                    type: .budgetAlert,
                    priority: .high,
                    relatedData: ["category": budget.categoryName, "budget": budgetModel.id.uuidString]
                ))
            }
            // Budget approaching limit (80-99%)
            else if percentage >= 0.8 {
                let remaining = Money(max(Decimal(0), budgetModel.amount.amount - spent.amount))
                let pct = Int(percentage * 100)
                insights.append(SpendingInsight(
                    title: "Budget Almost Reached",
                    description: "You've used \(pct)% of your \(budget.categoryName) budget. \(remaining.formatted()) remaining.",
                    type: .budgetAlert,
                    priority: .medium,
                    relatedData: ["category": budget.categoryName, "budget": budgetModel.id.uuidString, "percentage": pct]
                ))
            }
        }
        
        return insights
    }
    
    // MARK: - Spending Trend Insights
    
    private func generateSpendingTrendInsights(
        transactions: [Transaction],
        persistenceService: PersistenceService
    ) -> [SpendingInsight] {
        var insights: [SpendingInsight] = []
        let calendar = Calendar.current
        let now = Date()
        
        // Compare this week vs last week
        guard let thisWeekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start,
              let lastWeekStart = calendar.date(byAdding: .day, value: -7, to: thisWeekStart),
              let lastWeekEnd = calendar.date(byAdding: .day, value: -1, to: thisWeekStart) else {
            return insights
        }
        
        let thisWeekSpent = persistenceService.getTotalForPeriod(
            startDate: thisWeekStart,
            endDate: now,
            kind: .expense
        )
        
        let lastWeekSpent = persistenceService.getTotalForPeriod(
            startDate: lastWeekStart,
            endDate: lastWeekEnd,
            kind: .expense
        )
        
        if lastWeekSpent > 0 {
            let change = thisWeekSpent - lastWeekSpent
            let changePercent = (change / lastWeekSpent) * 100
            
            if abs(changePercent) >= 20 { // Significant change (20% or more)
                let isIncrease = changePercent > 0
                let changeAmount = Money(abs(change))
                let pct = abs(changePercent)

                insights.append(SpendingInsight(
                    title: isIncrease ? "Spending Increased" : "Spending Decreased",
                    description: "Your spending this week is \(pct)% \(isIncrease ? "higher" : "lower") than last week (\(changeAmount.formatted()) \(isIncrease ? "more" : "less")).",
                    type: .spendingTrend,
                    priority: isIncrease ? .medium : .low,
                    relatedData: ["changePercent": pct, "isIncrease": isIncrease]
                ))
            }
        }
        
        // Compare this month vs last month
        guard let thisMonthStart = calendar.dateInterval(of: .month, for: now)?.start,
              let lastMonthStart = calendar.dateInterval(of: .month, for: calendar.date(byAdding: .month, value: -1, to: now) ?? now)?.start,
              let lastMonthEnd = calendar.date(byAdding: .day, value: -1, to: thisMonthStart) else {
            return insights
        }
        
        let thisMonthSpent = persistenceService.getTotalForPeriod(
            startDate: thisMonthStart,
            endDate: now,
            kind: .expense
        )
        
        let lastMonthSpent = persistenceService.getTotalForPeriod(
            startDate: lastMonthStart,
            endDate: lastMonthEnd,
            kind: .expense
        )
        
        if lastMonthSpent > 0 {
            let change = thisMonthSpent - lastMonthSpent
            let changePercent = (change / lastMonthSpent) * 100
            
            if abs(changePercent) >= 15 { // Significant change (15% or more)
                let isIncrease = changePercent > 0
                let changeAmount = Money(abs(change))
                let pct = abs(changePercent)
                
                insights.append(SpendingInsight(
                    title: isIncrease ? "Monthly Spending Up" : "Monthly Spending Down",
                    description: "Your spending this month is \(pct)% \(isIncrease ? "higher" : "lower") than last month (\(changeAmount.formatted()) \(isIncrease ? "more" : "less")).",
                    type: .spendingTrend,
                    priority: .medium,
                    relatedData: ["changePercent": pct, "isIncrease": isIncrease, "period": "month"]
                ))
            }
        }
        
        return insights
    }
    
    // MARK: - Unusual Spending Insights
    
    private func generateUnusualSpendingInsights(transactions: [Transaction]) -> [SpendingInsight] {
        var insights: [SpendingInsight] = []
        let calendar = Calendar.current
        let now = Date()
        
        // Get expenses from last 7 days
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        let recentExpenses = transactions.filter { transaction in
            transaction.transactionKind == .expense &&
            transaction.date >= sevenDaysAgo &&
            transaction.date <= now
        }
        
        guard !recentExpenses.isEmpty else { return insights }
        
        // Calculate average spending per transaction
        let totalSpent = recentExpenses.reduce(Decimal(0)) { $0 + abs($1.amount) }
        let avgAmount = totalSpent / Decimal(recentExpenses.count)
        
        // Find unusually large transactions (3x average or more)
        let threshold = avgAmount * 3
        let unusualTransactions = recentExpenses.filter { abs($0.amount) >= threshold }
        
        for transaction in unusualTransactions.prefix(3) { // Limit to 3 most unusual
            let amount = Money(abs(transaction.amount))
            let merchant = transaction.merchant ?? transaction.name
            
            insights.append(SpendingInsight(
                title: "Unusual Spending Detected",
                description: "A \(amount.formatted()) purchase was made at \(merchant).",
                type: .unusualPattern,
                priority: .medium,
                relatedData: ["transactionId": transaction.id.uuidString, "amount": transaction.amount]
            ))
        }
        
        return insights
    }
    
    // MARK: - Category Analysis Insights
    
    private func generateCategoryAnalysisInsights(
        transactions: [Transaction],
        persistenceService: PersistenceService
    ) -> [SpendingInsight] {
        var insights: [SpendingInsight] = []
        let calendar = Calendar.current
        let now = Date()
        
        guard let monthStart = calendar.dateInterval(of: .month, for: now)?.start else {
            return insights
        }
        
        // Get spending by category this month
        let categorySpending = persistenceService.getSpendingByCategory(
            startDate: monthStart,
            endDate: now
        )
        
        // Find top spending category
        if let topCategory = categorySpending.max(by: { $0.value < $1.value }),
           topCategory.value > 0 {
            let totalSpent = categorySpending.values.reduce(Decimal(0), +)
            let percentage = (topCategory.value / totalSpent) * 100
            let categoryAmount = Money(topCategory.value)
            
            if percentage >= 30 { // Category is 30% or more of total spending
                let pct = percentage
                insights.append(SpendingInsight(
                    title: "Top Spending Category",
                    description: "\(topCategory.key) accounts for \(pct)% of your spending this month (\(categoryAmount.formatted())).",
                    type: .categoryAnalysis,
                    priority: .low,
                    relatedData: ["category": topCategory.key, "percentage": pct]
                ))
            }
        }
        
        return insights
    }
    
    // MARK: - Savings Opportunity Insights
    
    private func generateSavingsOpportunityInsights(
        transactions: [Transaction],
        persistenceService: PersistenceService
    ) -> [SpendingInsight] {
        var insights: [SpendingInsight] = []
        let calendar = Calendar.current
        let now = Date()
        
        // Check for recurring subscriptions that could be optimized
        let recurringTransactions = transactions.filter { $0.isRecurring }
        
        if recurringTransactions.count >= 3 {
            let totalRecurring = recurringTransactions.reduce(Decimal(0)) { $0 + abs($1.amount) }
            let monthlyRecurring = Money(totalRecurring)
            
            insights.append(SpendingInsight(
                title: "Recurring Expenses",
                description: "You have \(recurringTransactions.count) recurring subscriptions totaling \(monthlyRecurring.formatted()) per month. Review them to find potential savings.",
                type: .savingsOpportunity,
                priority: .low,
                relatedData: ["count": recurringTransactions.count, "total": totalRecurring]
            ))
        }
        
        // Check if spending is consistently high
        guard let monthStart = calendar.dateInterval(of: .month, for: now)?.start else {
            return insights
        }
        
        let thisMonthSpent = persistenceService.getTotalForPeriod(
            startDate: monthStart,
            endDate: now,
            kind: .expense
        )
        
        // If spending is very high (>$2000/month), suggest savings
        if thisMonthSpent > 2000 {
            let monthlySpent = Money(thisMonthSpent)
            insights.append(SpendingInsight(
                title: "Savings Opportunity",
                description: "Consider reviewing your spending patterns. You've spent \(monthlySpent.formatted()) this month.",
                type: .savingsOpportunity,
                priority: .low,
                relatedData: ["monthlySpent": thisMonthSpent]
            ))
        }
        
        return insights
    }
    
    // MARK: - Helper Methods
    
    private func calculateSpentForBudget(
        budget: Budget,
        persistenceService: PersistenceService
    ) -> Money {
        let calendar = Calendar.current
        let now = Date()
        let queryStartDate: Date
        let queryEndDate: Date
        
        switch budget.period {
        case .monthly:
            queryStartDate = calendar.dateInterval(of: .month, for: now)?.start ?? now
            queryEndDate = now
        case .custom:
            queryStartDate = budget.startDate
            queryEndDate = budget.endDate ?? now
        }
        
        let spent = persistenceService.getSpentForBudget(
            BudgetData(from: budget),
            startDate: queryStartDate,
            endDate: queryEndDate
        )
        
        return Money(spent)
    }
}

extension SpendingInsight.InsightPriority: Comparable {
    var rawValue: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
    
    static func < (lhs: SpendingInsight.InsightPriority, rhs: SpendingInsight.InsightPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

