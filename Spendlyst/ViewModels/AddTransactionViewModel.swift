//
//  AddTransactionViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftData

@MainActor
class AddTransactionViewModel: ObservableObject {
    @Published var isExpense: Bool = true
    @Published var amountText: String = ""
    @Published var selectedCategory: Category?
    @Published var date: Date = Date()
    @Published var time: Date = Date()
    @Published var note: String = ""
    @Published var isSaving: Bool = false
    @Published var paymentMethod: String = "Card"
    @Published var errorMessage: String?
    
    private var persistenceService: PersistenceService?
    private var categories: [CategoryData] = []
    private var editingTransaction: Transaction?
    
    var availableCategories: [Category] {
        categories.map { $0.toCategory() }
    }
    
    var isEditing: Bool {
        editingTransaction != nil
    }
    
    init(persistenceService: PersistenceService? = nil, editingTransaction: Transaction? = nil) {
        self.persistenceService = persistenceService
        self.editingTransaction = editingTransaction
        if persistenceService != nil {
            loadCategories()
        }
        // Load transaction data immediately if we have it (before categories load)
        if let transaction = editingTransaction {
            loadTransactionDataBasic(transaction)
        }
    }
    
    func setEditingTransaction(_ transaction: Transaction) {
        editingTransaction = transaction
        loadTransactionDataBasic(transaction)
        // Also try to set category if categories are already loaded
        if !categories.isEmpty {
            setCategoryFromTransaction(transaction)
        }
    }
    
    private func loadTransactionDataBasic(_ transaction: Transaction) {
        isExpense = transaction.transactionKind == .expense
        amountText = abs(transaction.amount).formatted(.number.precision(.fractionLength(2)))
        date = transaction.date
        time = transaction.date
        note = transaction.note ?? ""
        paymentMethod = transaction.paymentMethod ?? "Card"
    }
    
    private func setCategoryFromTransaction(_ transaction: Transaction) {
        guard let categoryName = transaction.category else { return }
        if let category = categories.first(where: { $0.name == categoryName }) {
            selectedCategory = category.toCategory()
        }
    }
    
    func setModelContext(_ modelContext: ModelContext) {
        if persistenceService == nil {
            persistenceService = PersistenceService(modelContext: modelContext)
            loadCategories()
            // After categories are loaded, ensure transaction data is fully loaded
            if let transaction = editingTransaction {
                setCategoryFromTransaction(transaction)
            }
        } else {
            // Refresh categories in case new ones were added
            loadCategories()
            // After categories are loaded, ensure transaction data is fully loaded
            if let transaction = editingTransaction {
                setCategoryFromTransaction(transaction)
            }
        }
    }
    
    func refreshCategories() {
        loadCategories()
    }
    
    private func loadCategories() {
        guard let persistenceService = persistenceService else { return }
        categories = persistenceService.fetchCategories()
        if categories.isEmpty {
            // Initialize with default categories if none exist
            initializeDefaultCategories()
            categories = persistenceService.fetchCategories()
        }
        
        // If editing, try to set the category from transaction
        // This ensures category is set after categories are loaded
        if let transaction = editingTransaction {
            setCategoryFromTransaction(transaction)
        } else {
            // Only set default category if not editing
            if selectedCategory == nil {
                selectedCategory = availableCategories.first
            }
        }
    }
    
    private func initializeDefaultCategories() {
        guard let persistenceService = persistenceService else { return }
        let defaultCategories = CategoriesViewModel.defaultCategories
        for category in defaultCategories {
            let categoryData = CategoryData(
                name: category.name,
                iconSystemName: category.iconSystemName,
                colorToken: category.colorToken,
                isDefault: true
            )
            try? persistenceService.saveCategory(categoryData)
        }
    }
    
    var isFormValid: Bool {
        parsedAmount != nil && selectedCategory != nil && (isExpense ? !paymentMethod.isEmpty : true)
    }
    
    var parsedAmount: Money? {
        let cleaned = amountText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(cleaned) else { return nil }
        return Money(abs(value))
    }
    
    var kind: TransactionKind { isExpense ? .expense : .income }
    
    func toggleType(toExpense: Bool) {
        isExpense = toExpense
    }
    
    func save() -> Bool {
        guard let persistenceService = persistenceService else {
            errorMessage = "Data service not initialized"
            return false
        }
        
        guard isFormValid, let money = parsedAmount, let category = selectedCategory else {
            errorMessage = "Please fill in all required fields"
            return false
        }
        
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        
        let combinedDate = combine(date: date, time: time)
        let amount = isExpense ? -abs(money.amount) : money.amount
        
        if let existingTransaction = editingTransaction {
            // Update existing transaction
            // Preserve the original name if it was different from category, otherwise use category name
            // (For now, we don't have a name field in the UI, so we'll use category name)
            existingTransaction.name = category.name
            existingTransaction.amount = amount
            existingTransaction.currencyCode = money.currencyCode
            existingTransaction.date = combinedDate
            existingTransaction.kind = kind.rawValue
            existingTransaction.category = category.name
            existingTransaction.paymentMethod = isExpense ? paymentMethod : nil
            existingTransaction.note = note.isEmpty ? nil : note
            
            do {
                try persistenceService.updateTransaction(existingTransaction)
                // Notify other views that transactions changed
                NotificationCenter.default.post(name: .transactionsDidChange, object: nil)
                return true
            } catch {
                errorMessage = "Failed to update transaction: \(error.localizedDescription)"
                return false
            }
        } else {
            // Create new transaction
            let transaction = Transaction(
                name: category.name,
                amount: amount,
                currencyCode: money.currencyCode,
                date: combinedDate,
                kind: kind,
                category: category.name,
                paymentMethod: isExpense ? paymentMethod : nil,
                note: note.isEmpty ? nil : note,
                merchant: nil,
                tags: []
            )
            
            do {
                try persistenceService.saveTransaction(transaction)
                // Notify other views that transactions changed
                NotificationCenter.default.post(name: .transactionsDidChange, object: nil)
                return true
            } catch {
                errorMessage = "Failed to save transaction: \(error.localizedDescription)"
                return false
            }
        }
    }
    
    private func combine(date: Date, time: Date) -> Date {
        let cal = Calendar.current
        let d = cal.dateComponents([.year, .month, .day], from: date)
        let t = cal.dateComponents([.hour, .minute, .second], from: time)
        var comp = DateComponents()
        comp.year = d.year
        comp.month = d.month
        comp.day = d.day
        comp.hour = t.hour
        comp.minute = t.minute
        comp.second = t.second
        return cal.date(from: comp) ?? date
    }
}


