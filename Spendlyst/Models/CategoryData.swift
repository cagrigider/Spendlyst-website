//
//  CategoryData.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class CategoryData {
    @Attribute(.unique) var id: UUID
    var name: String
    var iconSystemName: String
    var colorToken: String // CategoryColorToken rawValue
    var createdAt: Date
    var isDefault: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        iconSystemName: String,
        colorToken: CategoryColorToken,
        isDefault: Bool = false
    ) {
        self.id = id
        self.name = name
        self.iconSystemName = iconSystemName
        self.colorToken = colorToken.rawValue
        self.isDefault = isDefault
        self.createdAt = Date()
    }
    
    // Computed property for CategoryColorToken
    var categoryColorToken: CategoryColorToken {
        CategoryColorToken(rawValue: colorToken) ?? .coral
    }
    
    // Convenience initializer from Category (for migration)
    convenience init(from category: Category) {
        self.init(
            id: category.id,
            name: category.name,
            iconSystemName: category.iconSystemName,
            colorToken: category.colorToken
        )
    }
}

// Extension to convert to Category for backward compatibility
extension CategoryData {
    func toCategory() -> Category {
        Category(
            id: id,
            name: name,
            iconSystemName: iconSystemName,
            colorToken: categoryColorToken
        )
    }
}

// Category struct and CategoryColorToken enum are defined in Category.swift

