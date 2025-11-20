//
//  Category.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import SwiftUI

struct Category: Identifiable, Equatable {
    let id: UUID
    var name: String
    var iconSystemName: String
    var colorToken: CategoryColorToken
    
    init(
        id: UUID = UUID(),
        name: String,
        iconSystemName: String,
        colorToken: CategoryColorToken
    ) {
        self.id = id
        self.name = name
        self.iconSystemName = iconSystemName
        self.colorToken = colorToken
    }
}

enum CategoryColorToken: String, CaseIterable, Identifiable {
    case coral
    case orange
    case yellow
    case lime
    case teal
    case cyan
    case purple
    case green

    var id: String { rawValue }
    
    var color: Color {
        switch self {
        case .coral: return .spendlystCategoryCoral
        case .orange: return .spendlystCategoryOrange
        case .yellow: return .spendlystCategoryYellow
        case .lime: return .spendlystCategoryLime
        case .teal: return .spendlystCategoryTeal
        case .cyan: return .spendlystCategoryCyan
        case .purple: return .spendlystCategoryPurple
        case .green: return .spendlystCategoryGreen
        }
    }
}
