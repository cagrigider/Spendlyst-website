//
//  CategoriesViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftUI
import SwiftData

@MainActor
final class CategoriesViewModel: ObservableObject {
    @Published var categories: [Category] = []
    @Published var isPresentingEditor: Bool = false
    @Published var editingCategory: Category?
    @Published var errorMessage: String?
    
    // Editor state
    @Published var name: String = ""
    @Published var selectedIconSystemName: String = "cart"
    @Published var selectedColorToken: CategoryColorToken = .coral
    
    private var persistenceService: PersistenceService?
    
    var isEditing: Bool { editingCategory != nil }
    var isFormValid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    
    init(persistenceService: PersistenceService? = nil) {
        self.persistenceService = persistenceService
        if persistenceService != nil {
            loadCategories()
        }
    }
    
    func setModelContext(_ modelContext: ModelContext) {
        if persistenceService == nil {
            persistenceService = PersistenceService(modelContext: modelContext)
            loadCategories()
        }
    }
    
    func loadCategories() {
        guard let persistenceService = persistenceService else { return }
        
        let categoryData = persistenceService.fetchCategories()
        categories = categoryData.map { $0.toCategory() }
        
        // Initialize default categories if none exist
        if categories.isEmpty {
            initializeDefaultCategories()
            let categoryData = persistenceService.fetchCategories()
            categories = categoryData.map { $0.toCategory() }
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
    
    func startAdding() {
        editingCategory = nil
        name = ""
        selectedIconSystemName = "cup.and.saucer"
        selectedColorToken = .coral
        errorMessage = nil
        isPresentingEditor = true
    }
    
    func startEditing(category: Category) {
        editingCategory = category
        name = category.name
        selectedIconSystemName = category.iconSystemName
        selectedColorToken = category.colorToken
        errorMessage = nil
        isPresentingEditor = true
    }
    
    func cancelEditing() {
        isPresentingEditor = false
        editingCategory = nil
    }
    
    func saveCategory() {
        guard let persistenceService = persistenceService else {
            errorMessage = "Data service not initialized"
            return
        }
        
        guard isFormValid else { return }
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Check if editing existing category
        if let editingCategory = editingCategory {
            // Update existing category
            if let categoryData = persistenceService.fetchCategory(byId: editingCategory.id) {
                // Check if name is being changed and if the new name already exists (case-insensitive)
                let nameChanged = categoryData.name.caseInsensitiveCompare(trimmedName) != .orderedSame
                if nameChanged {
                    // Check if another category with this name exists
                    if let existingCategory = persistenceService.fetchCategory(byName: trimmedName),
                       existingCategory.id != editingCategory.id {
                        errorMessage = "A category with this name already exists"
                        return
                    }
                }
                
                categoryData.name = trimmedName
                categoryData.iconSystemName = selectedIconSystemName
                categoryData.colorToken = selectedColorToken.rawValue
                do {
                    try persistenceService.updateCategory(categoryData)
                    loadCategories() // Reload to update UI
                    // Notify other views that categories changed
                    NotificationCenter.default.post(name: .categoriesDidChange, object: nil)
                } catch {
                    errorMessage = "Failed to update category: \(error.localizedDescription)"
                }
            }
        } else {
            // Create new category - Check Pro access
            if !StoreKitService.shared.canCreateCustomCategories() {
                errorMessage = "store.limit.customCategories".localized
                return
            }
            
            // Check if category with same name already exists (case-insensitive check)
            let categoryExists = categories.contains { categoryData in
                categoryData.name.caseInsensitiveCompare(trimmedName) == .orderedSame
            }
            if categoryExists {
                errorMessage = "A category with this name already exists"
                return
            }
            
            let categoryData = CategoryData(
                name: trimmedName,
                iconSystemName: selectedIconSystemName,
                colorToken: selectedColorToken,
                isDefault: false
            )
            
            do {
                try persistenceService.saveCategory(categoryData)
                loadCategories() // Reload to update UI
                // Notify other views that categories changed
                NotificationCenter.default.post(name: .categoriesDidChange, object: nil)
            } catch {
                errorMessage = "Failed to save category: \(error.localizedDescription)"
            }
        }
        
        isPresentingEditor = false
        editingCategory = nil
        errorMessage = nil
    }
    
    func deleteCategory(at offsets: IndexSet) {
        guard let persistenceService = persistenceService else { return }
        
        let categoriesToDelete = offsets.map { categories[$0] }
        
        for category in categoriesToDelete {
            if let categoryData = persistenceService.fetchCategory(byId: category.id) {
                // Don't allow deleting default categories
                if categoryData.isDefault {
                    errorMessage = "Cannot delete default categories"
                    continue
                }
                
                do {
                    try persistenceService.deleteCategory(categoryData)
                    // Notify other views that categories changed
                    NotificationCenter.default.post(name: .categoriesDidChange, object: nil)
                } catch {
                    errorMessage = "Failed to delete category: \(error.localizedDescription)"
                }
            }
        }
        
        loadCategories() // Reload to update UI
    }
    
    func refresh() {
        loadCategories()
    }
}

extension CategoriesViewModel {
    static let defaultCategories: [Category] = [
        // Income Categories
        Category(name: "Salary", iconSystemName: "dollarsign.circle.fill", colorToken: .lime),
        Category(name: "Extra Payment", iconSystemName: "plus.circle.fill", colorToken: .green),
        
        // Expense Categories
        Category(name: "Groceries", iconSystemName: "cart.fill", colorToken: .coral),
        Category(name: "Transport", iconSystemName: "tram.fill", colorToken: .orange),
        Category(name: "Bills", iconSystemName: "doc.text.fill", colorToken: .yellow),
        Category(name: "Food & Dining", iconSystemName: "fork.knife", colorToken: .teal),
        Category(name: "Shopping", iconSystemName: "bag.fill", colorToken: .purple),
        Category(name: "Entertainment", iconSystemName: "popcorn.fill", colorToken: .cyan),
        Category(name: "Health", iconSystemName: "heart.fill", colorToken: .coral),
        Category(name: "Education", iconSystemName: "book.fill", colorToken: .orange),
        Category(name: "Other", iconSystemName: "square.grid.2x2.fill", colorToken: .cyan)
    ]
}
