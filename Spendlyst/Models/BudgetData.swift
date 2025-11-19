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
    var startDate: Date
    var endDate: Date?
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        categoryName: String,
        amount: Decimal,
        currencyCode: String = Locale.current.currency?.identifier ?? "USD",
        startDate: Date = Date(),
        endDate: Date? = nil
    ) {
        self.id = id
        self.categoryName = categoryName
        self.amount = amount
        self.currencyCode = currencyCode
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = Date()
    }
    
    // Computed property for Money type
    var money: Money {
        Money(amount, currencyCode: currencyCode)
    }
    
    // Convenience initializer from Budget (for migration)
    convenience init(from budget: Budget) {
        self.init(
            id: budget.id,
            categoryName: budget.categoryName,
            amount: budget.amount.amount,
            currencyCode: budget.amount.currencyCode,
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
            startDate: startDate,
            endDate: endDate
        )
    }
}

// Budget struct and BudgetStatus enum are defined in Budget.swift

