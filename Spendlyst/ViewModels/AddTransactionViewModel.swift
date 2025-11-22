//
//  AddTransactionViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftData
import UIKit
import WidgetKit

@MainActor
class AddTransactionViewModel: ObservableObject {
    @Published var isExpense: Bool = true
    @Published var amountText: String = ""
    @Published var name: String = "" // Added Name field
    @Published var selectedCategory: Category?
    @Published var date: Date = Date()
    @Published var time: Date = Date()
    @Published var note: String = ""
    @Published var isSaving: Bool = false
    @Published var isScanning: Bool = false
    @Published var paymentMethod: String = "Card"
    @Published var errorMessage: String?
    @Published var lastOCRResult: OCRResult?
    
    private var persistenceService: PersistenceService?
    private var categories: [CategoryData] = []
    private var editingTransaction: Transaction?
    
    // Filter categories based on transaction type
    var availableCategories: [Category] {
        let allCats = categories.map { $0.toCategory() }
        if isExpense {
            // Exclude Income-specific categories
            return allCats.filter { $0.name != "Salary" && $0.name != "Extra Payment" }
        } else {
            // Only show Income categories
            return allCats.filter { $0.name == "Salary" || $0.name == "Extra Payment" }
        }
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
        name = transaction.name // Load name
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
            // Ensure selection is valid for current type
            validateSelectedCategory()
        }
    }
    
    // Validate selection when switching types
    func validateSelectedCategory() {
        if selectedCategory == nil || !availableCategories.contains(where: { $0.id == selectedCategory!.id }) {
            selectedCategory = availableCategories.first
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
    
    // MARK: - OCR Scanning
    
    func scanReceipt(image: UIImage) async {
        isScanning = true
        errorMessage = nil
        
        do {
            let result = try await VisionOCRService.shared.scanImage(image)
            
            // DEBUG: Print OCR Results
            print("--- OCR DEBUG START ---")
            print("Full Text: \(result.ocrText)")
            print("Detected Amount: \(String(describing: result.detectedAmount))")
            print("Detected Date: \(String(describing: result.detectedDate))")
            print("Merchant Candidate: \(String(describing: result.merchantCandidate))")
            print("Line Items: \(result.lineItems.count)")
            print("Tax: \(String(describing: result.taxAmount))")
            print("Discount: \(String(describing: result.discountAmount))")
            print("Tip: \(String(describing: result.tipAmount))")
            print("Payment Method: \(String(describing: result.paymentMethod))")
            print("Suggested Category: \(String(describing: result.suggestedCategory))")
            print("--- OCR DEBUG END ---")
            
            // Update UI with detected values
            if let amount = result.detectedAmount {
                self.amountText = amount.formattedNoSymbol()
            }
            
            if let detectedDate = result.detectedDate {
                self.date = detectedDate
            }
            
            if let merchant = result.merchantCandidate {
                // Set merchant as the Name
                self.name = merchant
            }
            
            // Set payment method if detected
            if let paymentMethod = result.paymentMethod {
                self.paymentMethod = paymentMethod
            }
            
            // Suggest category if detected
            if let suggestedCategory = result.suggestedCategory,
               let category = self.availableCategories.first(where: { $0.name == suggestedCategory }) {
                self.selectedCategory = category
            }
            
            // Store enhanced OCR result for display
            self.lastOCRResult = result
            
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isScanning = false
    }
    
    var isFormValid: Bool {
        do {
            _ = try Validator.validateAmount(amountText)
            _ = try Validator.validateTransactionName(name)
            _ = try Validator.validateDate(combine(date: date, time: time))
            _ = try Validator.validateCategory(selectedCategory?.name)
            return true
        } catch {
            return false
        }
    }
    
    var parsedAmount: Money? {
        guard let amount = try? Validator.validateAmount(amountText) else {
            return nil
        }
        return Money(amount)
    }
    
    var kind: TransactionKind { isExpense ? .expense : .income }
    
    func toggleType(toExpense: Bool) {
        isExpense = toExpense
        validateSelectedCategory() // Update category selection when type changes
    }
    
    func save() -> Bool {
        guard let persistenceService = persistenceService else {
            errorMessage = "Data service not initialized"
            return false
        }
        
        // Validate all fields
        do {
            let validatedAmount = try Validator.validateAmount(amountText)
            let validatedName = try Validator.validateTransactionName(name)
            let combinedDate = combine(date: date, time: time)
            let validatedDate = try Validator.validateDate(combinedDate)
            let validatedCategory = try Validator.validateCategory(selectedCategory?.name)
            
            isSaving = true
            errorMessage = nil
            defer { isSaving = false }
            
            let money = Money(validatedAmount)
            let amount = isExpense ? -abs(money.amount) : money.amount
        
            if let existingTransaction = editingTransaction {
                // Update existing transaction
                existingTransaction.name = validatedName
                existingTransaction.amount = amount
                existingTransaction.currencyCode = money.currencyCode
                existingTransaction.date = validatedDate
                existingTransaction.kind = kind.rawValue
                existingTransaction.category = validatedCategory
                existingTransaction.paymentMethod = isExpense ? paymentMethod : nil
                existingTransaction.note = note.isEmpty ? nil : note
                
                do {
                    try persistenceService.updateTransaction(existingTransaction)
                    NotificationCenter.default.post(name: .transactionsDidChange, object: nil)
                    WidgetCenter.shared.reloadTimelines(ofKind: "SpendlystWidget")
                    return true
                } catch {
                    errorMessage = "Failed to update transaction: \(error.localizedDescription)"
                    return false
                }
            } else {
                // Create new transaction
                let transaction = Transaction(
                    name: validatedName,
                    amount: amount,
                    currencyCode: money.currencyCode,
                    date: validatedDate,
                    kind: kind,
                    category: validatedCategory,
                    paymentMethod: isExpense ? paymentMethod : nil,
                    note: note.isEmpty ? nil : note,
                    merchant: nil,
                    tags: []
                )
                
                do {
                    try persistenceService.saveTransaction(transaction)
                    NotificationCenter.default.post(name: .transactionsDidChange, object: nil)
                    WidgetCenter.shared.reloadTimelines(ofKind: "SpendlystWidget")
                    return true
                } catch {
                    errorMessage = "Failed to save transaction: \(error.localizedDescription)"
                    return false
                }
            }
        } catch let validationError {
            errorMessage = validationError.localizedDescription
            return false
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
