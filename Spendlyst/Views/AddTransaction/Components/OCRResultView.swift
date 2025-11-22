//
//  OCRResultView.swift
//  Spendlyst
//
//  Created by Spendlyst Team on 22.11.2025.
//

import SwiftUI

struct OCRResultView: View {
    let result: OCRResult
    @StateObject private var storeService = StoreKitService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            headerSection
            
            if !result.lineItems.isEmpty {
                lineItemsSection
            }
            
            breakdownSection
            
            if !storeService.isProUser {
                proUpsellSection
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                .stroke(Color.spendlystPrimary.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var headerSection: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.system(size: 20))
            Text("Receipt Scanned Successfully")
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            Spacer()
        }
    }
    
    private var lineItemsSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("Items Found")
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
            
            ForEach(result.lineItems.prefix(5)) { item in
                HStack {
                    Text(item.description)
                        .font(.spendlystBody)
                        .foregroundColor(.spendlystTextPrimary)
                        .lineLimit(1)
                    Spacer()
                    Text(item.totalPrice.formatted())
                        .font(.spendlystBody)
                        .foregroundColor(.spendlystTextSecondary)
                }
            }
            
            if result.lineItems.count > 5 {
                Text("+ \(result.lineItems.count - 5) more items")
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
                    .italic()
            }
        }
        .padding(.vertical, Constants.Padding.s)
    }
    
    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            if let tax = result.taxAmount {
                breakdownRow(label: "Tax", amount: tax)
            }
            
            if let discount = result.discountAmount {
                breakdownRow(label: "Discount", amount: discount, isDiscount: true)
            }
            
            if let tip = result.tipAmount {
                breakdownRow(label: "Tip", amount: tip)
            }
            
            if let total = result.detectedAmount {
                Divider()
                    .background(Color.spendlystDivider)
                    .padding(.vertical, Constants.Padding.xs)
                
                HStack {
                    Text("Total")
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextPrimary)
                    Spacer()
                    Text(total.formatted())
                        .font(.spendlystSubheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.spendlystPrimary)
                }
            }
        }
    }
    
    private func breakdownRow(label: String, amount: Money, isDiscount: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
            Spacer()
            Text(amount.formatted())
                .font(.spendlystCaption)
                .foregroundColor(isDiscount ? .green : .spendlystTextSecondary)
        }
    }
    
    private var proUpsellSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Divider()
                .background(Color.spendlystDivider)
                .padding(.vertical, Constants.Padding.xs)
            
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.spendlystPrimary)
                Text("Get detailed breakdowns, line items, and more with Pro")
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
            }
        }
    }
}

#Preview {
    OCRResultView(result: OCRResult(
        ocrText: "Sample receipt text",
        detectedAmount: Money(125.50),
        detectedDate: Date(),
        merchantCandidate: "Coffee Shop",
        lineItems: [
            LineItem(description: "Cappuccino", totalPrice: Money(4.50)),
            LineItem(description: "Croissant", totalPrice: Money(3.00))
        ],
        taxAmount: Money(0.60),
        paymentMethod: "Card"
    ))
    .padding()
}

