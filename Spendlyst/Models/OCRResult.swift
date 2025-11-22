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
    
    // MARK: - Enhanced Fields (Pro Feature)
    
    /// Individual line items with descriptions and prices
    let lineItems: [LineItem]
    
    /// Tax amount
    let taxAmount: Money?
    
    /// Discount or coupon amount
    let discountAmount: Money?
    
    /// Tip amount (for restaurants/services)
    let tipAmount: Money?
    
    /// Payment method detected (if visible)
    let paymentMethod: String?
    
    /// Suggested category based on merchant/products
    let suggestedCategory: String?
    
    init(
        ocrText: String,
        detectedAmount: Money? = nil,
        detectedDate: Date? = nil,
        merchantCandidate: String? = nil,
        lineItems: [LineItem] = [],
        taxAmount: Money? = nil,
        discountAmount: Money? = nil,
        tipAmount: Money? = nil,
        paymentMethod: String? = nil,
        suggestedCategory: String? = nil
    ) {
        self.ocrText = ocrText
        self.detectedAmount = detectedAmount
        self.detectedDate = detectedDate
        self.merchantCandidate = merchantCandidate
        self.lineItems = lineItems
        self.taxAmount = taxAmount
        self.discountAmount = discountAmount
        self.tipAmount = tipAmount
        self.paymentMethod = paymentMethod
        self.suggestedCategory = suggestedCategory
    }
}

// MARK: - Supporting Types

struct LineItem: Identifiable {
    let id: UUID
    let description: String
    let quantity: Decimal?
    let unitPrice: Money?
    let totalPrice: Money
    
    init(description: String, quantity: Decimal? = nil, unitPrice: Money? = nil, totalPrice: Money, id: UUID = UUID()) {
        self.id = id
        self.description = description
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.totalPrice = totalPrice
    }
}

