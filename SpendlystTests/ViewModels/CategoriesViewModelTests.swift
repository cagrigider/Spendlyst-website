//
//  CategoriesViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Testing
@testable import Spendlyst

@Suite("CategoriesViewModel Tests")
struct CategoriesViewModelTests {
    
    // MARK: - Initial State Tests
    
    @Test("Initial state should have default categories")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            
            #expect(viewModel.categories.count == 3)
            #expect(viewModel.isPresentingEditor == false)
            #expect(viewModel.editingCategory == nil)
            #expect(viewModel.name.isEmpty)
            #expect(viewModel.selectedIconSystemName == "cart")
            #expect(viewModel.selectedColorToken == .coral)
        }
    }
    
    @Test("Initial state with custom categories")
    func testInitialStateWithCustomCategories() async {
        await MainActor.run {
            let customCategories = [
                Category(name: "Test1", iconSystemName: "star", colorToken: .purple)
            ]
            let viewModel = CategoriesViewModel(categories: customCategories)
            
            #expect(viewModel.categories.count == 1)
            #expect(viewModel.categories.first?.name == "Test1")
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
    func testSaveNewCategory() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            let initialCount = viewModel.categories.count
            
            viewModel.startAdding()
            viewModel.name = "New Category"
            viewModel.selectedIconSystemName = "star"
            viewModel.selectedColorToken = .purple
            
            viewModel.saveCategory()
            
            #expect(viewModel.categories.count == initialCount + 1)
            #expect(viewModel.isPresentingEditor == false)
            #expect(viewModel.categories.last?.name == "New Category")
            #expect(viewModel.categories.last?.iconSystemName == "star")
            #expect(viewModel.categories.last?.colorToken == .purple)
        }
    }
    
    // MARK: - Editing Category Tests
    
    @Test("Start editing should populate form with category data")
    func testStartEditing() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            let category = viewModel.categories.first!
            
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
    func testSaveExistingCategory() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            let category = viewModel.categories.first!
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
    func testCancelEditing() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            let category = viewModel.categories.first!
            
            viewModel.startEditing(category: category)
            viewModel.name = "Changed"
            
            viewModel.cancelEditing()
            
            #expect(viewModel.isPresentingEditor == false)
            #expect(viewModel.editingCategory == nil)
        }
    }
    
    // MARK: - Delete Tests
    
    @Test("Delete category should remove from list")
    func testDeleteCategory() async {
        await MainActor.run {
            let viewModel = CategoriesViewModel()
            let initialCount = viewModel.categories.count
            
            viewModel.deleteCategory(at: IndexSet(integer: 0))
            
            #expect(viewModel.categories.count == initialCount - 1)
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

