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
        
        return OCRResult(
            ocrText: text,
            detectedAmount: amount,
            detectedDate: date,
            merchantCandidate: merchant
        )
    }
    
    // MARK: - Extraction Logic
    
    private func extractAmount(from text: String, lines: [String]) -> Money? {
        // Regex for detecting amounts like 10.99, 10,99, $10.99, 10.99€
        let pattern = #"(?:\$|€|£|¥)?\s*(\d+[.,]\d{2})(?:\s*(?:\$|€|£|¥))?"#
        
        // 1. Look for lines containing keywords like "Total", "Amount", "Sum"
        let keywords = ["Total", "Amount", "Sum", "Subtotal", "Grand Total", "Net"]
        
        var bestAmount: Decimal?
        var bestCurrency = Locale.current.currency?.identifier ?? "USD"
        
        // Helper to parse amount string
        func parseAmount(_ string: String) -> Decimal? {
            let cleanString = string.replacingOccurrences(of: ",", with: ".")
            return Decimal(string: cleanString)
        }
        
        // Strategy A: Look for "Total" lines first (most reliable)
        for line in lines.reversed() { // Totals are usually at the bottom
            if keywords.contains(where: { line.localizedCaseInsensitiveContains($0) }) {
                if let match = findMatch(pattern: pattern, in: line) {
                    if let amount = parseAmount(match) {
                        // Check if currency symbol is present to guess currency
                        if line.contains("€") { bestCurrency = "EUR" }
                        else if line.contains("£") { bestCurrency = "GBP" }
                        else if line.contains("¥") { bestCurrency = "JPY" }
                        else if line.contains("$") { bestCurrency = "USD" }
                        
                        return Money(amount, currencyCode: bestCurrency)
                    }
                }
            }
        }
        
        // Strategy B: Find the largest number in the text that looks like a price
        // This is a fallback if no "Total" keyword is found
        let allMatches = findAllMatches(pattern: pattern, in: text)
        let potentialAmounts = allMatches.compactMap { parseAmount($0) }
        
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

