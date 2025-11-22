//
//  Budget.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import SwiftUI

enum BudgetPeriod: String, Codable, CaseIterable, Identifiable {
    case monthly = "Monthly"
    case custom = "Custom"
    
    var id: String { rawValue }
    
    var localizedName: String {
        switch self {
        case .monthly: return "Monthly" // TODO: Localize
        case .custom: return "Custom Period"
        }
    }
}

struct Budget: Identifiable, Equatable {
    let id: UUID
    var categoryName: String
    var amount: Money
    var period: BudgetPeriod
    var startDate: Date
    var endDate: Date?
    
    init(
        id: UUID = UUID(),
        categoryName: String,
        amount: Money,
        period: BudgetPeriod = .monthly,
        startDate: Date = Date(),
        endDate: Date? = nil
    ) {
        self.id = id
        self.categoryName = categoryName
        self.amount = amount
        self.period = period
        self.startDate = startDate
        self.endDate = endDate
    }
}

enum BudgetStatus: String {
    case onTrack
    case approachingLimit
    case exceeded
    
    static func status(for spent: Money, budget: Money) -> BudgetStatus {
        let spentValue = Double(truncating: spent.amount as NSDecimalNumber)
        let budgetValue = Double(truncating: budget.amount as NSDecimalNumber)
        let percentage = spentValue / budgetValue
        
        if percentage >= 1.0 {
            return .exceeded
        } else if percentage >= 0.8 {
            return .approachingLimit
        } else {
            return .onTrack
        }
    }
    
    var color: Color {
        switch self {
        case .onTrack: return .spendlystCategoryTeal
        case .approachingLimit: return .spendlystCategoryYellow
        case .exceeded: return .spendlystCategoryCoral
        }
    }
}
