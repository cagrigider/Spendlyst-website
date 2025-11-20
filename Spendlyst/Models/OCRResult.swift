//
//  OCRResult.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import Foundation

struct OCRResult {
    /// Full text extracted from the image
    let ocrText: String
    
    /// The most likely total amount found in the receipt
    let detectedAmount: Money?
    
    /// The most likely transaction date found in the receipt
    let detectedDate: Date?
    
    /// The probable merchant name (usually from the top of the receipt)
    let merchantCandidate: String?
    
    init(
        ocrText: String,
        detectedAmount: Money? = nil,
        detectedDate: Date? = nil,
        merchantCandidate: String? = nil
    ) {
        self.ocrText = ocrText
        self.detectedAmount = detectedAmount
        self.detectedDate = detectedDate
        self.merchantCandidate = merchantCandidate
    }
}

