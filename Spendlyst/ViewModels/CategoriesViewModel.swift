//
//  CategoriesViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftUI

final class CategoriesViewModel: ObservableObject {
    @Published var categories: [Category]
    @Published var isPresentingEditor: Bool = false
    @Published var editingCategory: Category?
    
    // Editor state
    @Published var name: String = ""
    @Published var selectedIconSystemName: String = "cart"
    @Published var selectedColorToken: CategoryColorToken = .coral
    
    var isEditing: Bool { editingCategory != nil }
    var isFormValid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    
    init(categories: [Category] = CategoriesViewModel.defaultCategories) {
        self.categories = categories
    }
    
    func startAdding() {
        editingCategory = nil
        name = ""
        selectedIconSystemName = "cup.and.saucer"
        selectedColorToken = .coral
        isPresentingEditor = true
    }
    
    func startEditing(category: Category) {
        editingCategory = category
        name = category.name
        selectedIconSystemName = category.iconSystemName
        selectedColorToken = category.colorToken
        isPresentingEditor = true
    }
    
    func cancelEditing() {
        isPresentingEditor = false
        editingCategory = nil
    }
    
    func saveCategory() {
        guard isFormValid else { return }
        
        let updated = Category(
            id: editingCategory?.id ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            iconSystemName: selectedIconSystemName,
            colorToken: selectedColorToken
        )
        
        if let index = categories.firstIndex(where: { $0.id == updated.id }) {
            categories[index] = updated
        } else {
            categories.append(updated)
        }
        
        isPresentingEditor = false
        editingCategory = nil
    }
    
    func deleteCategory(at offsets: IndexSet) {
        categories.remove(atOffsets: offsets)
    }
}

extension CategoriesViewModel {
    static let defaultCategories: [Category] = [
        Category(name: "Groceries", iconSystemName: "cart", colorToken: .coral),
        Category(name: "Transport", iconSystemName: "tram.fill", colorToken: .orange),
        Category(name: "Bills", iconSystemName: "doc.text.fill", colorToken: .yellow)
    ]
}
