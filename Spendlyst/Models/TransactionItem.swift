//
//  TransactionItem.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation

enum TransactionKind { case income, expense }

struct TransactionItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let amount: Money
    let date: Date
    let kind: TransactionKind
    let category: String?
    let paymentMethod: String?
}
