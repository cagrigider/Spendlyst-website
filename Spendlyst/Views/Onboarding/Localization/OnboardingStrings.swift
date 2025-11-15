//
//  OnboardingStrings.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation

enum OnboardingStrings: String {
    case headline = "Take Control of Your Spending."
    case subtitle = "Spendlyst helps you track expenses, understand habits, and plan smarter — effortlessly."
    case smartCategorization = "Smart\nCategorization"
    case insightfulAnalytics = "Insightful\nAnalytics"
    case fastExpenseTracking = "Fast Expense\nTracking"
    case getStarted = "Get Started"
    case logIn = "Log In"
    
    var localized: String {
        NSLocalizedString(self.rawValue, comment: "")
    }
}
