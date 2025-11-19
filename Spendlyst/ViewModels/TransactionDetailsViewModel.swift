//
//  TransactionDetailsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftData

@MainActor
class TransactionDetailsViewModel: ObservableObject {
    @Published var item: TransactionItem
    @Published var errorMessage: String?
    @Published var categoryIcon: String = "arrow.up.circle.fill"
    @Published var categoryColor: CategoryColorToken = .coral
    
    private var persistenceService: PersistenceService?
    var transaction: Transaction?
    
    init(item: TransactionItem, transaction: Transaction? = nil) {
        self.item = item
        self.transaction = transaction
    }
    
    func setModelContext(_ modelContext: ModelContext) {
        if persistenceService == nil {
            persistenceService = PersistenceService(modelContext: modelContext)
            // If transaction wasn't provided, try to fetch it
            if transaction == nil {
                transaction = persistenceService?.fetchTransaction(byId: item.id)
            }
            // Load category icon
            loadCategoryIcon()
        }
    }
    
    func loadCategoryIcon() {
        guard let persistenceService = persistenceService,
              let categoryName = item.category else {
            // Use default icon based on transaction kind
            categoryIcon = item.kind == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill"
            return
        }
        
        // Try to find the category in the database
        if let categoryData = persistenceService.fetchCategory(byName: categoryName) {
            categoryIcon = categoryData.iconSystemName.isEmpty ? "dollarsign" : categoryData.iconSystemName
            categoryColor = CategoryColorToken(rawValue: categoryData.colorToken) ?? .coral
        } else {
            // Fallback to default icon based on transaction kind
            categoryIcon = item.kind == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill"
        }
    }
    
    func refreshTransaction() {
        guard let persistenceService = persistenceService else { return }
        
        // Reload the transaction from the database
        if let updatedTransaction = persistenceService.fetchTransaction(byId: item.id) {
            transaction = updatedTransaction
            // Update the item with the latest data
            item = updatedTransaction.toTransactionItem()
            // Reload category icon
            loadCategoryIcon()
        }
    }
    
    func deleteTransaction() -> Bool {
        errorMessage = nil
        
        guard let persistenceService = persistenceService else {
            errorMessage = "Data service not initialized"
            return false
        }
        
        // Get the transaction to delete - try multiple ways
        var transactionToDelete: Transaction?
        
        // First, try to use the stored transaction
        if let existingTransaction = transaction {
            transactionToDelete = existingTransaction
        } else {
            // Try to find transaction by ID
            transactionToDelete = persistenceService.fetchTransaction(byId: item.id)
        }
        
        guard let transaction = transactionToDelete else {
            errorMessage = "Transaction not found. Please try again."
            return false
        }
        
        // Delete the transaction
        do {
            try persistenceService.deleteTransaction(transaction)
            // Notify other views that transactions changed
            NotificationCenter.default.post(name: .transactionsDidChange, object: nil)
            return true
        } catch {
            errorMessage = "Failed to delete transaction: \(error.localizedDescription)"
            return false
        }
    }
    
    var titleText: String {
        item.name.isEmpty ? "txDetails.unknown".localized : item.name
    }
    
    var formattedAmount: String {
        // For expenses, the amount is already negative, so format the absolute value
        // For income, show with + prefix
        if item.kind == .income {
            return "+\(item.amount.formatted())"
        } else {
            // Use absolute value to avoid double negative
            let absAmount = Money(abs(item.amount.amount), currencyCode: item.amount.currencyCode)
            return "-\(absAmount.formatted())"
        }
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
