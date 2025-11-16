//
//  TransactionDetailsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine

@MainActor
class TransactionDetailsViewModel: ObservableObject {
    @Published var item: TransactionItem
    
    init(item: TransactionItem) {
        self.item = item
    }
    
    var titleText: String {
        item.name.isEmpty ? "txDetails.unknown".localized : item.name
    }
    
    var formattedAmount: String {
        let str = item.amount.formatted()
        return item.kind == .income ? "+\(str)" : "-\(str)"
    }
    
    var amountColorIsIncome: Bool {
        item.kind == .income
    }
    
    var formattedDateTime: String {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        return df.string(from: item.date)
    }
}
