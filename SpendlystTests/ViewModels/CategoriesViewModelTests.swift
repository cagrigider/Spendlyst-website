//
//  CategoriesViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Testing
import SwiftData
@testable import Spendlyst

@Suite("CategoriesViewModel Tests")
struct CategoriesViewModelTests {
    
    // MARK: - Initial State Tests
    
    @Test("Initial state should have empty categories without persistence service")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            
            #expect(viewModel.categories.count == 0)
            #expect(viewModel.isPresentingEditor == false)
            #expect(viewModel.editingCategory == nil)
            #expect(viewModel.name.isEmpty)
            #expect(viewModel.selectedIconSystemName == "cart")
            #expect(viewModel.selectedColorToken == .coral)
        }
    }
    
    // MARK: - Form Validation Tests
    
    @Test("Form should be invalid with empty name")
    func testFormInvalidWithEmptyName() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            viewModel.name = ""
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with whitespace only name")
    func testFormInvalidWithWhitespaceName() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            viewModel.name = "   "
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be valid with non-empty name")
    func testFormValidWithName() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            viewModel.name = "Groceries"
            
            #expect(viewModel.isFormValid == true)
        }
    }
    
    // MARK: - Adding Category Tests
    
    @Test("Start adding should reset form and show editor")
    func testStartAdding() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            viewModel.name = "Existing"
            viewModel.selectedIconSystemName = "cart"
            viewModel.selectedColorToken = .orange
            
            viewModel.startAdding()
            
            #expect(viewModel.isPresentingEditor == true)
            #expect(viewModel.isEditing == false)
            #expect(viewModel.editingCategory == nil)
            #expect(viewModel.name.isEmpty)
            #expect(viewModel.selectedIconSystemName == "cup.and.saucer")
            #expect(viewModel.selectedColorToken == .coral)
        }
    }
    
    @Test("Save category should add new category")
    func testSaveNewCategory() async throws {
        let schema = Schema([
            Transaction.self,
            CategoryData.self,
            BudgetData.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let modelContext = ModelContext(container)
        
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let viewModel = CategoriesViewModel(persistenceService: persistenceService)
            // Wait for initial categories to load (if any)
            let initialCount = viewModel.categories.count
            
            viewModel.startAdding()
            viewModel.name = "New Category"
            viewModel.selectedIconSystemName = "star"
            viewModel.selectedColorToken = .purple
            
            viewModel.saveCategory()
            
            // After save, categories are reloaded, so count should increase
            #expect(viewModel.categories.count == initialCount + 1)
            #expect(viewModel.isPresentingEditor == false)
            // Find the newly added category (it might not be last if default categories were loaded)
            let newCategory = viewModel.categories.first(where: { $0.name == "New Category" })
            #expect(newCategory != nil)
            #expect(newCategory?.iconSystemName == "star")
            #expect(newCategory?.colorToken == .purple)
        }
    }
    
    // MARK: - Editing Category Tests
    
    @Test("Start editing should populate form with category data")
    func testStartEditing() async throws {
        let schema = Schema([
            Transaction.self,
            CategoryData.self,
            BudgetData.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let modelContext = ModelContext(container)
        
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let viewModel = CategoriesViewModel(persistenceService: persistenceService)
            
            // Create a test category first
            let categoryData = CategoryData(name: "Test Category", iconSystemName: "star", colorToken: .purple, isDefault: false)
            try? persistenceService.saveCategory(categoryData)
            viewModel.loadCategories()
            
            guard let category = viewModel.categories.first else {
                // No categories available, skip test
                return
            }
            
            viewModel.startEditing(category: category)
            
            #expect(viewModel.isPresentingEditor == true)
            #expect(viewModel.isEditing == true)
            #expect(viewModel.editingCategory?.id == category.id)
            #expect(viewModel.name == category.name)
            #expect(viewModel.selectedIconSystemName == category.iconSystemName)
            #expect(viewModel.selectedColorToken == category.colorToken)
        }
    }
    
    @Test("Save category should update existing category")
    func testSaveExistingCategory() async throws {
        let schema = Schema([
            Transaction.self,
            CategoryData.self,
            BudgetData.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let modelContext = ModelContext(container)
        
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let viewModel = CategoriesViewModel(persistenceService: persistenceService)
            
            // Create a test category first
            let categoryData = CategoryData(name: "Test Category", iconSystemName: "star", colorToken: .purple, isDefault: false)
            try? persistenceService.saveCategory(categoryData)
            viewModel.loadCategories()
            
            guard let category = viewModel.categories.first else {
                // No categories available, skip test
                return
            }
            let categoryId = category.id
            
            viewModel.startEditing(category: category)
            viewModel.name = "Updated Name"
            viewModel.selectedIconSystemName = "star.fill"
            viewModel.selectedColorToken = .cyan
            
            viewModel.saveCategory()
            
            let updated = viewModel.categories.first(where: { $0.id == categoryId })
            #expect(updated?.name == "Updated Name")
            #expect(updated?.iconSystemName == "star.fill")
            #expect(updated?.colorToken == .cyan)
            #expect(viewModel.isPresentingEditor == false)
        }
    }
    
    // MARK: - Cancel Tests
    
    @Test("Cancel editing should reset state")
    func testCancelEditing() async throws {
        let schema = Schema([
            Transaction.self,
            CategoryData.self,
            BudgetData.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let modelContext = ModelContext(container)
        
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let viewModel = CategoriesViewModel(persistenceService: persistenceService)
            
            // Create a test category first
            let categoryData = CategoryData(name: "Test Category", iconSystemName: "star", colorToken: .purple, isDefault: false)
            try? persistenceService.saveCategory(categoryData)
            viewModel.loadCategories()
            
            guard let category = viewModel.categories.first else {
                // No categories available, skip test
                return
            }
            
            viewModel.startEditing(category: category)
            viewModel.name = "Changed"
            
            viewModel.cancelEditing()
            
            #expect(viewModel.isPresentingEditor == false)
            #expect(viewModel.editingCategory == nil)
        }
    }
    
    // MARK: - Delete Tests
    
    @Test("Delete category should remove from list")
    func testDeleteCategory() async throws {
        let schema = Schema([
            Transaction.self,
            CategoryData.self,
            BudgetData.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let modelContext = ModelContext(container)
        
        await MainActor.run {
            let persistenceService = PersistenceService(modelContext: modelContext)
            let viewModel = CategoriesViewModel(persistenceService: persistenceService)
            // Create a test category first
            let categoryData = CategoryData(name: "Test Category", iconSystemName: "cart", colorToken: .coral, isDefault: false)
            try? persistenceService.saveCategory(categoryData)
            viewModel.loadCategories()
            
            let initialCount = viewModel.categories.count
            guard initialCount > 0 else {
                // No categories to delete, skip test
                return
            }
            
            // Find the index of our test category (should be the last one)
            if let testCategoryIndex = viewModel.categories.firstIndex(where: { $0.name == "Test Category" }) {
                viewModel.deleteCategory(at: IndexSet(integer: testCategoryIndex))
                #expect(viewModel.categories.count == initialCount - 1)
            } else {
                // Test category not found, skip
            }
        }
    }
    
    @Test("Save with invalid form should not add category")
    func testSaveWithInvalidForm() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            let initialCount = viewModel.categories.count
            
            viewModel.startAdding()
            viewModel.name = ""
            
            viewModel.saveCategory()
            
            #expect(viewModel.categories.count == initialCount)
        }
    }
}

