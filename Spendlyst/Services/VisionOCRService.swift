//
//  VisionOCRService.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import Foundation
import Vision
import UIKit

enum OCRError: Error, LocalizedError {
    case invalidImage
    case processingFailed(String)
    case noTextFound
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Could not process the image. Please try again."
        case .processingFailed(let reason):
            return "OCR processing failed: \(reason)"
        case .noTextFound:
            return "No text could be recognized in the image."
        }
    }
}

@MainActor
class VisionOCRService {
    
    // Shared instance if needed, or just instantiated by ViewModels
    static let shared = VisionOCRService()
    
    // Privacy notice suitable for display in UI
    static let privacyDisclaimer = "Receipt scanning happens entirely on your device. No images or text are sent to external servers."
    
    func scanImage(_ image: UIImage) async throws -> OCRResult {
        guard let cgImage = image.cgImage else {
            throw OCRError.invalidImage
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { [weak self] request, error in
                if let error = error {
                    continuation.resume(throwing: OCRError.processingFailed(error.localizedDescription))
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation], !observations.isEmpty else {
                    continuation.resume(throwing: OCRError.noTextFound)
                    return
                }
                
                let extractedText = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
                
                if extractedText.isEmpty {
                    continuation.resume(throwing: OCRError.noTextFound)
                    return
                }
                
                // Parse the extracted text for specific fields
                let result = self?.processExtractedText(extractedText) ?? OCRResult(ocrText: extractedText)
                continuation.resume(returning: result)
            }
            
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            // Added "tr-TR" for Turkish support, along with other common languages
            request.recognitionLanguages = ["en-US", "en-GB", "tr-TR", "fr-FR", "de-DE", "it-IT", "es-ES"] 
            
            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up, options: [:])
            
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: OCRError.processingFailed(error.localizedDescription))
            }
        }
    }
    
    private func processExtractedText(_ text: String) -> OCRResult {
        let lines = text.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        
        let amount = extractAmount(from: text, lines: lines)
        let date = extractDate(from: text)
        let merchant = extractMerchant(from: lines)
        
        // Enhanced extraction (Pro features)
        let lineItems = extractLineItems(from: lines, text: text)
        let taxAmount = extractTax(from: lines, text: text)
        let discountAmount = extractDiscount(from: lines, text: text)
        let tipAmount = extractTip(from: lines, text: text)
        let paymentMethod = extractPaymentMethod(from: lines, text: text)
        let suggestedCategory = suggestCategory(from: merchant, lineItems: lineItems)
        
        return OCRResult(
            ocrText: text,
            detectedAmount: amount,
            detectedDate: date,
            merchantCandidate: merchant,
            lineItems: lineItems,
            taxAmount: taxAmount,
            discountAmount: discountAmount,
            tipAmount: tipAmount,
            paymentMethod: paymentMethod,
            suggestedCategory: suggestedCategory
        )
    }
    
    // MARK: - Enhanced Extraction Methods
    
    private func extractLineItems(from lines: [String], text: String) -> [LineItem] {
        var items: [LineItem] = []
        let currency = LocaleManager.shared.preferredCurrencyCode
        
        // Skip keywords that indicate summary lines, not product lines
        let skipKeywords = ["toplam", "total", "subtotal", "sub-total", "sub total", "tax", "kdv", "vergi", 
                           "tip", "gratuity", "discount", "coupon", "indirim", "receipt", "invoice", 
                           "date", "time", "merchant", "thank", "visit", "teşekkürler", "fiş", "kredi",
                           "onay", "approval", "ref", "batch", "kasıyer", "cashier", "pos", "terminal"]
        
        // Pattern to match prices: supports Turkish format (comma as decimal) and various currency symbols
        let pricePattern = #"(\*?\s*)?(\d{1,3}(?:[.,]\d{3})*[.,]\d{2}|\d+[.,]\d{2})"#
        
        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Skip empty lines or very short lines
            if trimmed.count < 3 {
                continue
            }
            
            // Skip lines with summary keywords
            let lowerLine = trimmed.lowercased()
            if skipKeywords.contains(where: { lowerLine.contains($0) }) {
                continue
            }
            
            // Skip lines that look like headers (all caps, very short, or contain dates/times)
            if trimmed.count < 10 && trimmed.uppercased() == trimmed {
                continue
            }
            
            // Find all price matches in the line
            let allPrices = findAllMatches(pattern: pricePattern, in: trimmed)
            guard !allPrices.isEmpty else { continue }
            
            // For Turkish receipts, prices often appear at the end with * prefix
            // Format: "PRODUCT NAME *unit_price *total_price %vat"
            // Or: "PRODUCT NAME quantity unit_price total_price"
            
            // Try to extract the last price as total price (most common pattern)
            var totalPrice: Decimal?
            var unitPrice: Decimal?
            var quantity: Decimal?
            
            // Parse prices - usually the last one is total, second to last might be unit price
            let prices = allPrices.compactMap { parseAmount($0) }
            
            if prices.count >= 1 {
                totalPrice = prices.last // Last price is usually total
            }
            
            if prices.count >= 2 {
                // Second to last might be unit price
                unitPrice = prices[prices.count - 2]
            }
            
            // Try to extract quantity (look for patterns like "0,656gr", "0.798gr", "x2", "2x")
            let quantityPatterns = [
                #"(\d+[.,]\d+)\s*(?:gr|kg|g|ml|l|adet|pcs|p)"#, // Weight/quantity with unit
                #"(\d+)\s*x\s*\d+"#, // "2 x 3" format
                #"x\s*(\d+)"#, // "x 2" format
            ]
            
            for pattern in quantityPatterns {
                if let qtyMatch = findMatch(pattern: pattern, in: trimmed) {
                    if let qty = parseAmount(qtyMatch) {
                        quantity = qty
                        break
                    }
                }
            }
            
            // Extract description - everything before the first price
            var description = trimmed
            if let firstPrice = allPrices.first {
                let priceRange = (trimmed as NSString).range(of: firstPrice).location
                if priceRange > 0 {
                    description = String(trimmed.prefix(priceRange)).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
            
            // Clean up description - remove common prefixes/suffixes
            description = description
                .replacingOccurrences(of: #"^\*+\s*"#, with: "", options: .regularExpression)
                .replacingOccurrences(of: #"\s*%\d+\s*$"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Only add if we have a valid description and total price
            if !description.isEmpty && description.count > 2, let total = totalPrice {
                // Skip if description is just numbers or very short
                if description.count >= 3 && description.rangeOfCharacter(from: .letters) != nil {
                    items.append(LineItem(
                        description: description,
                        quantity: quantity,
                        unitPrice: unitPrice.map { Money($0, currencyCode: currency) },
                        totalPrice: Money(total, currencyCode: currency)
                    ))
                }
            }
        }
        
        return items
    }
    
    private func extractTax(from lines: [String], text: String) -> Money? {
        let keywords = ["tax", "vat", "gst", "hst", "kdv", "vergi"]
        let pattern = #"(?:\$|€|£|¥|₺)?\s*(\d+[.,]\d{2})"#
        
        for line in lines {
            if keywords.contains(where: { line.localizedCaseInsensitiveContains($0) }) {
                if let match = findMatch(pattern: pattern, in: line) {
                    if let amount = parseAmount(match) {
                        return Money(amount, currencyCode: LocaleManager.shared.preferredCurrencyCode)
                    }
                }
            }
        }
        return nil
    }
    
    private func extractDiscount(from lines: [String], text: String) -> Money? {
        let keywords = ["discount", "coupon", "promo", "savings", "reduction", "indirim"]
        let pattern = #"(?:\$|€|£|¥|₺)?\s*(\d+[.,]\d{2})"#
        
        for line in lines {
            if keywords.contains(where: { line.localizedCaseInsensitiveContains($0) }) {
                if let match = findMatch(pattern: pattern, in: line) {
                    if let amount = parseAmount(match) {
                        return Money(amount, currencyCode: LocaleManager.shared.preferredCurrencyCode)
                    }
                }
            }
        }
        return nil
    }
    
    private func extractTip(from lines: [String], text: String) -> Money? {
        let keywords = ["tip", "gratuity", "service charge", "bahşiş"]
        let pattern = #"(?:\$|€|£|¥|₺)?\s*(\d+[.,]\d{2})"#
        
        for line in lines {
            if keywords.contains(where: { line.localizedCaseInsensitiveContains($0) }) {
                if let match = findMatch(pattern: pattern, in: line) {
                    if let amount = parseAmount(match) {
                        return Money(amount, currencyCode: LocaleManager.shared.preferredCurrencyCode)
                    }
                }
            }
        }
        return nil
    }
    
    private func extractPaymentMethod(from lines: [String], text: String) -> String? {
        let paymentKeywords: [String: String] = [
            "cash": "Cash",
            "card": "Card",
            "credit": "Card",
            "debit": "Card",
            "visa": "Card",
            "mastercard": "Card",
            "amex": "Card",
            "apple pay": "Apple Pay",
            "paypal": "PayPal",
            "contactless": "Contactless",
            "chip": "Card"
        ]
        
        let lowerText = text.lowercased()
        for (keyword, method) in paymentKeywords {
            if lowerText.contains(keyword) {
                return method
            }
        }
        return nil
    }
    
    private func suggestCategory(from merchant: String?, lineItems: [LineItem]) -> String? {
        guard let merchant = merchant?.lowercased() else { return nil }
        
        // Category mapping based on merchant names and product keywords
        let categoryKeywords: [String: String] = [
            // Food & Dining
            "restaurant": "Food & Dining",
            "cafe": "Food & Dining",
            "coffee": "Food & Dining",
            "pizza": "Food & Dining",
            "burger": "Food & Dining",
            "food": "Food & Dining",
            "café": "Food & Dining",
            "pide": "Food & Dining",
            "kafe": "Food & Dining",

            // Groceries
            "grocery": "Groceries",
            "supermarket": "Groceries",
            "market": "Groceries",
            "mart": "Groceries",
            "store": "Groceries",
            "bakkal": "Groceries",
            
            // Transport
            "gas": "Transport",
            "fuel": "Transport",
            "petrol": "Transport",
            "uber": "Transport",
            "taxi": "Transport",
            "metro": "Transport",
            "bus": "Transport",
            "otobüs": "Transport",
            "taksi": "Transport",
            
            // Shopping
            "shop": "Shopping",
            "mall": "Shopping",
            "retail": "Shopping",
            "clothing": "Shopping",
            "apparel": "Shopping",
            "giyim": "Shopping",

            // Entertainment
            "cinema": "Entertainment",
            "movie": "Entertainment",
            "theater": "Entertainment",
            "netflix": "Entertainment",
            "spotify": "Entertainment",
            "sinema": "Entertainment",

            // Health
            "pharmacy": "Health",
            "drug": "Health",
            "medical": "Health",
            "hospital": "Health",
            "hastane": "Health",
            "eczane": "Health",

            // Bills
            "electric": "Bills",
            "water": "Bills",
            "internet": "Bills",
            "phone": "Bills",
            "utility": "Bills",
            "elektrik": "Bills",
            "su": "Bills",
            "gaz": "Bills"
        ]
        
        // Check merchant name
        for (keyword, category) in categoryKeywords {
            if merchant.contains(keyword) {
                return category
            }
        }
        
        // Check line items for category hints
        for item in lineItems {
            let itemLower = item.description.lowercased()
            for (keyword, category) in categoryKeywords {
                if itemLower.contains(keyword) {
                    return category
                }
            }
        }
        
        return nil
    }
    
    private func parseAmount(_ string: String) -> Decimal? {
        // Handle Turkish number format: comma as decimal separator, dot as thousands separator
        // Examples: "498,00" -> 498.00, "1.107,48" -> 1107.48
        
        var cleanString = string.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Remove currency symbols and asterisks
        cleanString = cleanString.replacingOccurrences(of: #"[*$€£¥₺\s]"#, with: "", options: .regularExpression)
        
        // Check if it's Turkish format (comma as decimal separator)
        // Pattern: has comma followed by 2 digits, and possibly dots before comma
        let turkishPattern = #"^\d{1,3}(?:\.\d{3})*,\d{2}$"# // e.g., "1.107,48"
        let simpleTurkishPattern = #"^\d+,\d{2}$"# // e.g., "498,00"
        
        let turkishRegex = try? NSRegularExpression(pattern: turkishPattern)
        let simpleTurkishRegex = try? NSRegularExpression(pattern: simpleTurkishPattern)
        let range = NSRange(cleanString.startIndex..., in: cleanString)
        
        if (turkishRegex?.firstMatch(in: cleanString, range: range) != nil) ||
           (simpleTurkishRegex?.firstMatch(in: cleanString, range: range) != nil) {
            // Turkish format: replace comma with dot, remove dots (thousands separators)
            cleanString = cleanString.replacingOccurrences(of: ".", with: "") // Remove thousands separator
            cleanString = cleanString.replacingOccurrences(of: ",", with: ".") // Replace decimal comma with dot
        } else if cleanString.contains(",") && cleanString.contains(".") {
            // Mixed format: assume comma is decimal if it comes after dot
            if let commaIndex = cleanString.lastIndex(of: ","), 
               let dotIndex = cleanString.lastIndex(of: "."),
               commaIndex > dotIndex {
                // Comma is decimal separator
                cleanString = cleanString.replacingOccurrences(of: ".", with: "")
                cleanString = cleanString.replacingOccurrences(of: ",", with: ".")
            } else {
                // Dot is decimal separator
                cleanString = cleanString.replacingOccurrences(of: ",", with: "")
            }
        } else if cleanString.contains(",") {
            // Only comma - check if it's followed by 2 digits (likely decimal separator)
            if let commaIndex = cleanString.firstIndex(of: ",") {
                let afterComma = cleanString[cleanString.index(after: commaIndex)...].prefix(2)
                if afterComma.count == 2 && afterComma.allSatisfy({ $0.isNumber }) {
                    // Turkish format: comma is decimal separator
                    cleanString = cleanString.replacingOccurrences(of: ",", with: ".")
                } else {
                    // Not Turkish format, treat comma as thousands separator
                    cleanString = cleanString.replacingOccurrences(of: ",", with: "")
                }
            } else {
                // No comma found, treat as standard format
                cleanString = cleanString.replacingOccurrences(of: ",", with: "")
            }
        } else {
            // Standard format: dot as decimal separator
            // Remove any dots that might be thousands separators (keep only the last one if it's followed by 1-2 digits)
            if let lastDotIndex = cleanString.lastIndex(of: ".") {
                let afterDot = cleanString[cleanString.index(after: lastDotIndex)...]
                if afterDot.count <= 2 && afterDot.allSatisfy({ $0.isNumber }) {
                    // Last dot is decimal separator, remove others
                    let beforeLastDot = String(cleanString[..<lastDotIndex])
                    let afterLastDot = String(afterDot)
                    cleanString = beforeLastDot.replacingOccurrences(of: ".", with: "") + "." + afterLastDot
                }
            }
        }
        
        return Decimal(string: cleanString)
    }
    
    // MARK: - Extraction Logic
    
    private func extractAmount(from text: String, lines: [String]) -> Money? {
        // Enhanced pattern for Turkish receipts: supports formats like "1.107,48", "*1.107,48", "1.107,48 TL"
        // Also supports standard formats: "1107.48", "$1107.48"
        // Pattern breakdown:
        // - Optional asterisk and whitespace: (?:\*?\s*)?
        // - Turkish format with thousands: (\d{1,3}(?:\.\d{3})*[.,]\d{2})
        // - OR simple format: (\d+[.,]\d{2})
        // - Optional currency: (?:\s*(?:TL|₺|\$|€|£|¥))?
        let pattern = #"(?:\*?\s*)?(\d{1,3}(?:\.\d{3})*[.,]\d{2}|\d+[.,]\d{2})(?:\s*(?:TL|₺|\$|€|£|¥))?"#
        
        // 1. Look for lines containing keywords like "Total", "Amount", "Sum"
        let keywords = ["Total", "Amount", "Sum", "Subtotal", "Grand Total", "Net", "Toplam", "Tutar", "TOPLAM"]

        var bestCurrency = LocaleManager.shared.preferredCurrencyCode
        
        // Strategy A: Look for "Total" lines first (most reliable)
        for line in lines.reversed() { // Totals are usually at the bottom
            let lowerLine = line.lowercased()
            if keywords.contains(where: { lowerLine.contains($0.lowercased()) }) {
                // Try to find price in this line - use findAllMatches to get all prices
                let allPricesInLine = findAllMatches(pattern: pattern, in: line)
                let amountsInLine = allPricesInLine.compactMap { self.parseAmount($0) }
                
                if let maxAmount = amountsInLine.max() {
                    // Check if currency symbol is present to guess currency
                    if line.contains("€") { bestCurrency = "EUR" }
                    else if line.contains("£") { bestCurrency = "GBP" }
                    else if line.contains("¥") { bestCurrency = "JPY" }
                    else if line.contains("$") { bestCurrency = "USD" }
                    else if line.contains("₺") || line.contains("TL") || line.contains("tl") { bestCurrency = "TRY" }
                    
                    return Money(maxAmount, currencyCode: bestCurrency)
                }
            }
        }
        
        // Strategy B: Find the largest number in the text that looks like a price
        // This is a fallback if no "Total" keyword is found
        let allMatches = findAllMatches(pattern: pattern, in: text)
        let potentialAmounts = allMatches.compactMap { self.parseAmount($0) }
        
        if let maxAmount = potentialAmounts.max() {
            return Money(maxAmount, currencyCode: bestCurrency)
        }
        
        return nil
    }
    
    private func extractDate(from text: String) -> Date? {
        // Common date formats
        let patterns = [
            #"\b\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\b"#, // 12/01/2023 or 12-01-23
            #"\b\d{4}[/-]\d{1,2}[/-]\d{1,2}\b"#,   // 2023-01-12
            #"\b(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]* \d{1,2},? \d{4}\b"# // Jan 12, 2023
        ]
        
        let formatters = [
            "MM/dd/yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "MM-dd-yyyy", "dd-MM-yyyy",
            "MMM dd, yyyy", "d MMM yyyy", "yyyy.MM.dd"
        ]
        
        for pattern in patterns {
            if let match = findMatch(pattern: pattern, in: text) {
                // Try to parse the date
                let dateFormatter = DateFormatter()
                dateFormatter.locale = Locale(identifier: "en_US_POSIX")
                
                for format in formatters {
                    dateFormatter.dateFormat = format
                    if let date = dateFormatter.date(from: match) {
                        return date
                    }
                }
            }
        }
        
        return nil
    }
    
    private func extractMerchant(from lines: [String]) -> String? {
        // Usually the merchant is on the very first lines
        // Skip lines that are likely headers or garbage
        let skipWords = ["receipt", "invoice", "copy", "customer", "merchant", "transaction", "sale", "credit card", "terminal"]
        
        for line in lines.prefix(4) {
            let cleanLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if cleanLine.count > 1 && !skipWords.contains(where: { cleanLine.localizedCaseInsensitiveContains($0) }) {
                // Check if it looks like a merchant name (mostly letters, not just numbers/symbols)
                if cleanLine.rangeOfCharacter(from: .letters) != nil {
                    return cleanLine
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Regex Helpers
    
    private func findMatch(pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { return nil }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        if let match = regex.firstMatch(in: text, options: [], range: range) {
            // Use the first capture group if available, otherwise whole match
            let matchRange = match.numberOfRanges > 1 ? match.range(at: 1) : match.range
            if let swiftRange = Range(matchRange, in: text) {
                return String(text[swiftRange])
            }
        }
        return nil
    }
    
    private func findAllMatches(pattern: String, in text: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { return [] }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        let matches = regex.matches(in: text, options: [], range: range)
        
        return matches.compactMap { match in
            let matchRange = match.numberOfRanges > 1 ? match.range(at: 1) : match.range
            if let swiftRange = Range(matchRange, in: text) {
                return String(text[swiftRange])
            }
            return nil
        }
    }
}

