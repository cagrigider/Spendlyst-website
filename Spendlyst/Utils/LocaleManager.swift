//
//  LocaleManager.swift
//  Spendlyst
//
//  Created by Spendlyst Team on 22.11.2025.
//

import Foundation

class LocaleManager {
    static let shared = LocaleManager()
    
    private let currencyCodeKey = "appCurrencyCode"
    private let localeIdentifierKey = "appLocaleIdentifier"
    
    private init() {}
    
    // Get the app's preferred currency code (or device default)
    var preferredCurrencyCode: String {
        if let saved = UserDefaults.standard.string(forKey: currencyCodeKey), !saved.isEmpty {
            return saved
        }
        // Fallback to device locale
        return Locale.current.currency?.identifier ?? "USD"
    }
    
    // Get the app's preferred locale (or device default)
    var preferredLocale: Locale {
        if let saved = UserDefaults.standard.string(forKey: localeIdentifierKey), !saved.isEmpty {
            return Locale(identifier: saved)
        }
        // Fallback to device locale
        return Locale.current
    }
    
    // Get currency symbol for the preferred currency
    var preferredCurrencySymbol: String {
        let locale = preferredLocale
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = preferredCurrencyCode
        return formatter.currencySymbol ?? preferredCurrencyCode
    }
    
    // Set preferred currency
    func setCurrencyCode(_ code: String) {
        UserDefaults.standard.set(code, forKey: currencyCodeKey)
    }
    
    // Set preferred locale
    func setLocaleIdentifier(_ identifier: String) {
        UserDefaults.standard.set(identifier, forKey: localeIdentifierKey)
    }
    
    // Reset to device defaults
    func resetToDeviceDefaults() {
        UserDefaults.standard.removeObject(forKey: currencyCodeKey)
        UserDefaults.standard.removeObject(forKey: localeIdentifierKey)
    }
    
    // Common currencies for selection
    static let commonCurrencies: [(code: String, name: String, symbol: String)] = [
        ("USD", "US Dollar", "$"),
        ("EUR", "Euro", "€"),
        ("GBP", "British Pound", "£"),
        ("JPY", "Japanese Yen", "¥"),
        ("TRY", "Turkish Lira", "₺"),
        ("CNY", "Chinese Yuan", "¥"),
        ("INR", "Indian Rupee", "₹"),
        ("AUD", "Australian Dollar", "A$"),
        ("CAD", "Canadian Dollar", "C$"),
        ("CHF", "Swiss Franc", "CHF"),
        ("BRL", "Brazilian Real", "R$"),
        ("MXN", "Mexican Peso", "$"),
        ("KRW", "South Korean Won", "₩"),
        ("SGD", "Singapore Dollar", "S$"),
        ("HKD", "Hong Kong Dollar", "HK$"),
    ]
}

