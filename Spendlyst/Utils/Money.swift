//
//  Money.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation

struct Money: Equatable, Hashable {
    let amount: Decimal
    let currencyCode: String
    let locale: Locale
    
    init(_ amount: Decimal,
         currencyCode: String = LocaleManager.shared.preferredCurrencyCode,
         locale: Locale = LocaleManager.shared.preferredLocale) {
        self.amount = amount
        self.currencyCode = currencyCode
        self.locale = locale
    }
    
    init(_ amount: Double,
         currencyCode: String = LocaleManager.shared.preferredCurrencyCode,
         locale: Locale = LocaleManager.shared.preferredLocale) {
        self.init(Decimal(amount), currencyCode: currencyCode, locale: locale)
    }
    
    func formatted(includeSymbol: Bool = true, maximumFractionDigits: Int = 2) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.maximumFractionDigits = maximumFractionDigits
        let number = amount as NSDecimalNumber
        guard var value = formatter.string(from: number) else { return "" }
        if !includeSymbol {
            let symbol = formatter.currencySymbol ?? ""
            value = value.replacingOccurrences(of: symbol, with: "").trimmingCharacters(in: .whitespaces)
        }
        return value
    }
    
    func formattedNoSymbol(maximumFractionDigits: Int = 2) -> String {
        formatted(includeSymbol: false, maximumFractionDigits: maximumFractionDigits)
    }
}
