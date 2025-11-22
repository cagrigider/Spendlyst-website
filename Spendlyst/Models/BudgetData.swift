//
//  BudgetData.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import SwiftData

@Model
final class BudgetData {
    @Attribute(.unique) var id: UUID
    var categoryName: String
    var amount: Decimal
    var currencyCode: String
    var period: String // Raw value of BudgetPeriod
    var startDate: Date
    var endDate: Date?
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        categoryName: String,
        amount: Decimal,
        currencyCode: String = LocaleManager.shared.preferredCurrencyCode,
        period: BudgetPeriod = .monthly,
        startDate: Date = Date(),
        endDate: Date? = nil
    ) {
        self.id = id
        self.categoryName = categoryName
        self.amount = amount
        self.currencyCode = currencyCode
        self.period = period.rawValue
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = Date()
    }
    
    // Computed property for Money type
    var money: Money {
        Money(amount, currencyCode: currencyCode)
    }
    
    // Computed property for BudgetPeriod
    var budgetPeriod: BudgetPeriod {
        BudgetPeriod(rawValue: period) ?? .monthly
    }
    
    // Convenience initializer from Budget (for migration)
    convenience init(from budget: Budget) {
        self.init(
            id: budget.id,
            categoryName: budget.categoryName,
            amount: budget.amount.amount,
            currencyCode: budget.amount.currencyCode,
            period: budget.period,
            startDate: budget.startDate,
            endDate: budget.endDate
        )
    }
}

// Extension to convert to Budget for backward compatibility
extension BudgetData {
    func toBudget() -> Budget {
        Budget(
            id: id,
            categoryName: categoryName,
            amount: money,
            period: budgetPeriod,
            startDate: startDate,
            endDate: endDate
        )
    }
}

// Budget struct and BudgetStatus enum are defined in Budget.swift

