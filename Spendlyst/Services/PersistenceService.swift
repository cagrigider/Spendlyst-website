//
//  PersistenceService.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import SwiftData

@MainActor
class PersistenceService {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - Transactions
    
    func saveTransaction(_ transaction: Transaction) throws {
        modelContext.insert(transaction)
        try modelContext.save()
    }
    
    func fetchTransactions(
        kind: TransactionKind? = nil,
        category: String? = nil,
        startDate: Date? = nil,
        endDate: Date? = nil,
        searchText: String? = nil
    ) -> [Transaction] {
        var descriptor = FetchDescriptor<Transaction>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        
        // Build simple predicates that can be combined
        var predicates: [Predicate<Transaction>] = []
        
        if let kind = kind {
            let kindValue = kind.rawValue
            predicates.append(#Predicate<Transaction> { $0.kind == kindValue })
        }
        
        if let category = category {
            predicates.append(#Predicate<Transaction> { $0.category == category })
        }
        
        if let startDate = startDate {
            predicates.append(#Predicate<Transaction> { $0.date >= startDate })
        }
        
        if let endDate = endDate {
            predicates.append(#Predicate<Transaction> { $0.date <= endDate })
        }
        
        // Apply predicates if any
        if !predicates.isEmpty {
            // Combine predicates - use first one and filter others in memory
            descriptor.predicate = predicates.first
        }
        
        var results = (try? modelContext.fetch(descriptor)) ?? []
        
        // Apply remaining filters in memory (for complex search text)
        if let searchText = searchText, !searchText.isEmpty {
            results = results.filter { transaction in
                transaction.name.localizedStandardContains(searchText) ||
                (transaction.category?.localizedStandardContains(searchText) ?? false) ||
                (transaction.merchant?.localizedStandardContains(searchText) ?? false) ||
                (transaction.note?.localizedStandardContains(searchText) ?? false)
            }
        }
        
        // Apply additional predicates in memory if we had multiple
        if predicates.count > 1 {
            for predicate in predicates.dropFirst() {
                // Re-fetch with this predicate and intersect
                var tempDescriptor = FetchDescriptor<Transaction>(sortBy: [SortDescriptor(\.date, order: .reverse)])
                tempDescriptor.predicate = predicate
                let tempResults = (try? modelContext.fetch(tempDescriptor)) ?? []
                results = results.filter { tempResults.contains($0) }
            }
        }
        
        return results
    }
    
    func fetchTransaction(byId id: UUID) -> Transaction? {
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate<Transaction> { $0.id == id }
        )
        return try? modelContext.fetch(descriptor).first
    }
    
    func deleteTransaction(_ transaction: Transaction) throws {
        modelContext.delete(transaction)
        try modelContext.save()
    }
    
    func updateTransaction(_ transaction: Transaction) throws {
        try modelContext.save()
    }
    
    // MARK: - Categories
    
    func saveCategory(_ category: CategoryData) throws {
        modelContext.insert(category)
        try modelContext.save()
    }
    
    func fetchCategories() -> [CategoryData] {
        let descriptor = FetchDescriptor<CategoryData>(
            sortBy: [SortDescriptor(\.name)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func fetchCategory(byId id: UUID) -> CategoryData? {
        let descriptor = FetchDescriptor<CategoryData>(
            predicate: #Predicate<CategoryData> { $0.id == id }
        )
        return try? modelContext.fetch(descriptor).first
    }
    
    func fetchCategory(byName name: String) -> CategoryData? {
        let descriptor = FetchDescriptor<CategoryData>(
            predicate: #Predicate<CategoryData> { $0.name == name }
        )
        return try? modelContext.fetch(descriptor).first
    }
    
    func deleteCategory(_ category: CategoryData) throws {
        modelContext.delete(category)
        try modelContext.save()
    }
    
    func updateCategory(_ category: CategoryData) throws {
        try modelContext.save()
    }
    
    // MARK: - Budgets
    
    func saveBudget(_ budget: BudgetData) throws {
        modelContext.insert(budget)
        try modelContext.save()
    }
    
    func fetchBudgets(
        categoryName: String? = nil,
        startDate: Date? = nil,
        endDate: Date? = nil
    ) -> [BudgetData] {
        var descriptor = FetchDescriptor<BudgetData>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        
        // Build simple predicates
        var predicates: [Predicate<BudgetData>] = []
        
        if let categoryName = categoryName {
            predicates.append(#Predicate<BudgetData> { $0.categoryName == categoryName })
        }
        
        if let startDate = startDate {
            predicates.append(#Predicate<BudgetData> { $0.startDate >= startDate })
        }
        
        if let endDate = endDate {
            predicates.append(#Predicate<BudgetData> { $0.endDate == nil || $0.endDate! <= endDate })
        }
        
        // Apply first predicate if any
        if let firstPredicate = predicates.first {
            descriptor.predicate = firstPredicate
        }
        
        var results = (try? modelContext.fetch(descriptor)) ?? []
        
        // Apply remaining predicates in memory
        for predicate in predicates.dropFirst() {
            var tempDescriptor = FetchDescriptor<BudgetData>(sortBy: [SortDescriptor(\.startDate, order: .reverse)])
            tempDescriptor.predicate = predicate
            let tempResults = (try? modelContext.fetch(tempDescriptor)) ?? []
            results = results.filter { tempResults.contains($0) }
        }
        
        return results
    }
    
    func fetchBudget(byId id: UUID) -> BudgetData? {
        let descriptor = FetchDescriptor<BudgetData>(
            predicate: #Predicate<BudgetData> { $0.id == id }
        )
        return try? modelContext.fetch(descriptor).first
    }
    
    func deleteBudget(_ budget: BudgetData) throws {
        modelContext.delete(budget)
        try modelContext.save()
    }
    
    func updateBudget(_ budget: BudgetData) throws {
        try modelContext.save()
    }
    
    // MARK: - Aggregations
    
    func getTotalBalance() -> Decimal {
        let transactions = fetchTransactions()
        return transactions.reduce(Decimal(0)) { total, transaction in
            total + transaction.amount
        }
    }
    
    func getTotalForPeriod(startDate: Date, endDate: Date, kind: TransactionKind) -> Decimal {
        let transactions = fetchTransactions(
            kind: kind,
            startDate: startDate,
            endDate: endDate
        )
        return transactions.reduce(Decimal(0)) { total, transaction in
            total + abs(transaction.amount)
        }
    }
    
    func getSpendingByCategory(startDate: Date, endDate: Date) -> [String: Decimal] {
        let transactions = fetchTransactions(
            kind: .expense,
            startDate: startDate,
            endDate: endDate
        )
        
        var categoryTotals: [String: Decimal] = [:]
        for transaction in transactions {
            let category = transaction.category ?? "Uncategorized"
            categoryTotals[category, default: 0] += abs(transaction.amount)
        }
        
        return categoryTotals
    }
    
    func getSpentForBudget(_ budget: BudgetData, startDate: Date, endDate: Date) -> Decimal {
        let transactions = fetchTransactions(
            kind: .expense,
            category: budget.categoryName,
            startDate: max(startDate, budget.startDate),
            endDate: budget.endDate ?? endDate
        )
        return transactions.reduce(Decimal(0)) { total, transaction in
            total + abs(transaction.amount)
        }
    }
    
    // MARK: - Test Data Seeding
    
    func seedTestData() throws {
        // Check if data already exists
        let existingTransactions = fetchTransactions()
        guard existingTransactions.isEmpty else { return }
        
        let calendar = Calendar.current
        let now = Date()
        var transactions: [Transaction] = []
        
        // Add income transactions (monthly salary)
        for month in 0..<3 {
            if let date = calendar.date(byAdding: .month, value: -month, to: now) {
                let salaryDate = calendar.date(byAdding: .day, value: -3, to: date) ?? date
                let transaction = Transaction(
                    name: "Monthly Salary",
                    amount: Decimal(3500.0),
                    currencyCode: "USD",
                    date: salaryDate,
                    kind: .income,
                    category: "Income",
                    paymentMethod: nil,
                    note: "Monthly salary payment",
                    merchant: nil,
                    tags: []
                )
                transactions.append(transaction)
            }
        }
        
        // Add expense transactions for the last 30 days with varying amounts
        let categories = [
            ("Groceries", "Card"),
            ("Transport", "Card"),
            ("Bills", "Bank Transfer"),
            ("Shopping", "Card"),
            ("Entertainment", "Card"),
            ("Health", "Card"),
            ("Food & Drink", "Apple Pay")
        ]
        
        // Create expenses with a trend (more spending in recent days)
        for day in 0..<30 {
            guard let date = calendar.date(byAdding: .day, value: -day, to: now) else { continue }
            
            // More expenses in recent days (trending up)
            let expenseCount = day < 7 ? Int.random(in: 2...4) : Int.random(in: 1...3)
            
            for _ in 0..<expenseCount {
                let cat = categories.randomElement() ?? ("Other", "Cash")
                // Vary amounts - higher amounts in recent days
                let baseAmount = day < 7 ? Double.random(in: 20.0...150.0) : Double.random(in: 10.0...80.0)
                let amount = Decimal(baseAmount)
                
                // Random time during the day
                let hour = Int.random(in: 8...20)
                let minute = Int.random(in: 0...59)
                let transactionDate = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: date) ?? date
                
                let transaction = Transaction(
                    name: cat.0,
                    amount: -abs(amount), // Negative for expenses
                    currencyCode: "USD",
                    date: transactionDate,
                    kind: .expense,
                    category: cat.0,
                    paymentMethod: cat.1,
                    note: "Purchase at \(cat.0)",
                    merchant: cat.0,
                    tags: []
                )
                transactions.append(transaction)
            }
        }
        
        // Save all transactions
        for transaction in transactions {
            modelContext.insert(transaction)
        }
        try modelContext.save()
    }
}

