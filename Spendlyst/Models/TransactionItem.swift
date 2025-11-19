//
//  TransactionItem.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation

enum TransactionKind: String, Codable {
    case income
    case expense
}

struct TransactionItem: Identifiable, Equatable {
    let id: UUID
    let name: String
    let amount: Money
    let date: Date
    let kind: TransactionKind
    let category: String?
    let paymentMethod: String?
    
    init(id: UUID = UUID(), name: String, amount: Money, date: Date, kind: TransactionKind, category: String? = nil, paymentMethod: String? = nil) {
        self.id = id
        self.name = name
        self.amount = amount
        self.date = date
        self.kind = kind
        self.category = category
        self.paymentMethod = paymentMethod
    }
}
