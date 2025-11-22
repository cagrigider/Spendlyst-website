//
//  Validation.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 21.11.2025.
//

import Foundation

enum ValidationError: LocalizedError {
    case emptyAmount
    case invalidAmount
    case negativeAmount
    case amountTooLarge
    case emptyName
    case nameTooLong
    case invalidDate
    case futureDate
    case dateTooOld
    case emptyCategory
    case invalidEmail
    case weakPassword
    case passwordMismatch
    
    var errorDescription: String? {
        switch self {
        case .emptyAmount:
            return "validation.error.emptyAmount".localized
        case .invalidAmount:
            return "validation.error.invalidAmount".localized
        case .negativeAmount:
            return "validation.error.negativeAmount".localized
        case .amountTooLarge:
            return "validation.error.amountTooLarge".localized
        case .emptyName:
            return "validation.error.emptyName".localized
        case .nameTooLong:
            return "validation.error.nameTooLong".localized
        case .invalidDate:
            return "validation.error.invalidDate".localized
        case .futureDate:
            return "validation.error.futureDate".localized
        case .dateTooOld:
            return "validation.error.dateTooOld".localized
        case .emptyCategory:
            return "validation.error.emptyCategory".localized
        case .invalidEmail:
            return "validation.error.invalidEmail".localized
        case .weakPassword:
            return "validation.error.weakPassword".localized
        case .passwordMismatch:
            return "validation.error.passwordMismatch".localized
        }
    }
}

struct Validator {
    // MARK: - Transaction Validation
    
    static func validateAmount(_ text: String) throws -> Decimal {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.emptyAmount
        }
        
        // Remove currency symbols and whitespace
        var cleanedText = text.replacingOccurrences(of: "[^0-9.,]", with: "", options: .regularExpression)
        
        // Handle Turkish number format (dot as thousands separator, comma as decimal separator)
        // Examples: "1.107,48" -> "1107.48", "498,00" -> "498.00"
        if cleanedText.contains(",") && cleanedText.contains(".") {
            // Has both comma and dot - check which is decimal separator
            // In Turkish format, comma comes after dot (e.g., "1.107,48")
            if let commaIndex = cleanedText.lastIndex(of: ","),
               let dotIndex = cleanedText.lastIndex(of: "."),
               commaIndex > dotIndex {
                // Comma is decimal separator (Turkish format)
                cleanedText = cleanedText.replacingOccurrences(of: ".", with: "") // Remove thousands separator
                cleanedText = cleanedText.replacingOccurrences(of: ",", with: ".") // Replace decimal comma with dot
            } else {
                // Dot is decimal separator (standard format)
                cleanedText = cleanedText.replacingOccurrences(of: ",", with: "") // Remove thousands separator
            }
        } else if cleanedText.contains(",") {
            // Only comma - check if it's followed by 1-2 digits (likely decimal separator)
            if let commaIndex = cleanedText.firstIndex(of: ",") {
                let afterComma = cleanedText[cleanedText.index(after: commaIndex)...].prefix(2)
                if afterComma.count <= 2 && afterComma.allSatisfy({ $0.isNumber }) {
                    // Turkish format: comma is decimal separator
                    cleanedText = cleanedText.replacingOccurrences(of: ",", with: ".")
                } else {
                    // Not Turkish format, treat comma as thousands separator
                    cleanedText = cleanedText.replacingOccurrences(of: ",", with: "")
                }
            }
        } else if cleanedText.contains(".") {
            // Only dot - check if it's followed by 1-2 digits (likely decimal separator)
            if let lastDotIndex = cleanedText.lastIndex(of: ".") {
                let afterDot = cleanedText[cleanedText.index(after: lastDotIndex)...]
                if afterDot.count <= 2 && afterDot.allSatisfy({ $0.isNumber }) {
                    // Last dot is decimal separator, remove others (thousands separators)
                    let beforeLastDot = String(cleanedText[..<lastDotIndex])
                    let afterLastDot = String(afterDot)
                    cleanedText = beforeLastDot.replacingOccurrences(of: ".", with: "") + "." + afterLastDot
                }
            }
        }
        
        guard let amount = Decimal(string: cleanedText) else {
            throw ValidationError.invalidAmount
        }
        
        guard amount > 0 else {
            throw ValidationError.negativeAmount
        }
        
        // Maximum amount check (e.g., 1 billion)
        guard amount <= 1_000_000_000 else {
            throw ValidationError.amountTooLarge
        }
        
        return amount
    }
    
    static func validateTransactionName(_ name: String) throws -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmed.isEmpty else {
            throw ValidationError.emptyName
        }
        
        guard trimmed.count <= 100 else {
            throw ValidationError.nameTooLong
        }
        
        return trimmed
    }
    
    static func validateDate(_ date: Date) throws -> Date {
        let calendar = Calendar.current
        let now = Date()
        
        // Check if date is not in the future (allow today)
        if date > now {
            let startOfToday = calendar.startOfDay(for: now)
            let startOfSelectedDay = calendar.startOfDay(for: date)
            
            if startOfSelectedDay > startOfToday {
                throw ValidationError.futureDate
            }
        }
        
        // Check if date is not too old (e.g., 10 years)
        if let tenYearsAgo = calendar.date(byAdding: .year, value: -10, to: now),
           date < tenYearsAgo {
            throw ValidationError.dateTooOld
        }
        
        return date
    }
    
    static func validateCategory(_ category: String?) throws -> String {
        guard let category = category, !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ValidationError.emptyCategory
        }
        return category
    }
    
    // MARK: - Email & Password Validation
    
    static func validateEmail(_ email: String) throws -> String {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmed.isEmpty else {
            throw ValidationError.invalidEmail
        }
        
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        
        guard emailPredicate.evaluate(with: trimmed) else {
            throw ValidationError.invalidEmail
        }
        
        return trimmed
    }
    
    static func validatePassword(_ password: String) throws -> String {
        guard password.count >= 6 else {
            throw ValidationError.weakPassword
        }
        
        return password
    }
    
    static func validatePasswordMatch(_ password: String, _ confirmPassword: String) throws {
        guard password == confirmPassword else {
            throw ValidationError.passwordMismatch
        }
    }
    
    // MARK: - Budget Validation
    
    static func validateBudgetAmount(_ text: String) throws -> Decimal {
        // Similar to transaction amount but might have different rules
        return try validateAmount(text)
    }
}

// MARK: - Real-time validation helpers

extension Validator {
    /// Returns true if the amount text is potentially valid (for real-time feedback)
    static func isValidAmountFormat(_ text: String) -> Bool {
        if text.isEmpty { return true } // Allow empty during typing
        
        // Use the same normalization logic as validateAmount
        var cleanedText = text.replacingOccurrences(of: "[^0-9.,]", with: "", options: .regularExpression)
        
        // Handle Turkish number format
        if cleanedText.contains(",") && cleanedText.contains(".") {
            if let commaIndex = cleanedText.lastIndex(of: ","),
               let dotIndex = cleanedText.lastIndex(of: "."),
               commaIndex > dotIndex {
                cleanedText = cleanedText.replacingOccurrences(of: ".", with: "")
                cleanedText = cleanedText.replacingOccurrences(of: ",", with: ".")
            } else {
                cleanedText = cleanedText.replacingOccurrences(of: ",", with: "")
            }
        } else if cleanedText.contains(",") {
            if let commaIndex = cleanedText.firstIndex(of: ",") {
                let afterComma = cleanedText[cleanedText.index(after: commaIndex)...].prefix(2)
                if afterComma.count <= 2 && afterComma.allSatisfy({ $0.isNumber }) {
                    cleanedText = cleanedText.replacingOccurrences(of: ",", with: ".")
                } else {
                    cleanedText = cleanedText.replacingOccurrences(of: ",", with: "")
                }
            }
        } else if cleanedText.contains(".") {
            if let lastDotIndex = cleanedText.lastIndex(of: ".") {
                let afterDot = cleanedText[cleanedText.index(after: lastDotIndex)...]
                if afterDot.count <= 2 && afterDot.allSatisfy({ $0.isNumber }) {
                    let beforeLastDot = String(cleanedText[..<lastDotIndex])
                    let afterLastDot = String(afterDot)
                    cleanedText = beforeLastDot.replacingOccurrences(of: ".", with: "") + "." + afterLastDot
                }
            }
        }
        
        return Decimal(string: cleanedText) != nil
    }
    
    /// Returns true if the email format looks valid (for real-time feedback)
    static func isValidEmailFormat(_ email: String) -> Bool {
        if email.isEmpty { return true } // Allow empty during typing
        return (try? validateEmail(email)) != nil
    }
}


