//
//  Transaction.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import SwiftData

// TransactionKind is defined in TransactionItem.swift for backward compatibility

@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var name: String
    var amount: Decimal
    var currencyCode: String
    var date: Date
    var kind: String // TransactionKind rawValue
    var category: String?
    var paymentMethod: String?
    var note: String?
    var merchant: String?
    var tags: [String]
    var isRecurring: Bool // New property for subscriptions
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        amount: Decimal,
        currencyCode: String = Locale.current.currency?.identifier ?? "USD",
        date: Date = Date(),
        kind: TransactionKind,
        category: String? = nil,
        paymentMethod: String? = nil,
        note: String? = nil,
        merchant: String? = nil,
        tags: [String] = [],
        isRecurring: Bool = false
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.currencyCode = currencyCode
        self.date = date
        self.kind = kind.rawValue
        self.category = category
        self.paymentMethod = paymentMethod
        self.note = note
        self.merchant = merchant
        self.tags = tags
        self.isRecurring = isRecurring
        self.createdAt = Date()
    }
    
    // Computed property for Money type
    var money: Money {
        Money(amount, currencyCode: currencyCode)
    }
    
    // Computed property for TransactionKind
    var transactionKind: TransactionKind {
        TransactionKind(rawValue: kind) ?? .expense
    }
    
    // Convenience initializer from TransactionItem (for migration)
    convenience init(from item: TransactionItem) {
        self.init(
            id: item.id,
            name: item.name,
            amount: item.amount.amount,
            currencyCode: item.amount.currencyCode,
            date: item.date,
            kind: item.kind,
            category: item.category,
            paymentMethod: item.paymentMethod
        )
    }
}

// Extension to convert to TransactionItem for backward compatibility
extension Transaction {
    func toTransactionItem() -> TransactionItem {
        TransactionItem(
            id: id,
            name: name,
            amount: money,
            date: date,
            kind: transactionKind,
            category: category,
            paymentMethod: paymentMethod
        )
    }
}
