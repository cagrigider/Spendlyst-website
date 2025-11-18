//
//  TutorialViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Combine

struct TutorialFeature {
    let title: String
    let description: String
    let iconName: String
}

@MainActor
class TutorialViewModel: ObservableObject {
    @Published var currentPage: Int = 0
    
    let features: [TutorialFeature] = [
        TutorialFeature(
            title: "tutorial.feature.dashboard.title".localized,
            description: "tutorial.feature.dashboard.description".localized,
            iconName: "chart.bar.fill"
        ),
        TutorialFeature(
            title: "tutorial.feature.transactions.title".localized,
            description: "tutorial.feature.transactions.description".localized,
            iconName: "list.bullet.rectangle"
        ),
        TutorialFeature(
            title: "tutorial.feature.analytics.title".localized,
            description: "tutorial.feature.analytics.description".localized,
            iconName: "chart.pie.fill"
        ),
        TutorialFeature(
            title: "tutorial.feature.budgets.title".localized,
            description: "tutorial.feature.budgets.description".localized,
            iconName: "dollarsign.circle.fill"
        ),
        TutorialFeature(
            title: "tutorial.feature.categories.title".localized,
            description: "tutorial.feature.categories.description".localized,
            iconName: "folder.fill"
        )
    ]
    
    var totalPages: Int {
        features.count
    }
    
    var isLastPage: Bool {
        currentPage >= totalPages - 1
    }
    
    func nextPage() {
        if currentPage < totalPages - 1 {
            currentPage += 1
        }
    }
    
    func previousPage() {
        if currentPage > 0 {
            currentPage -= 1
        }
    }
    
    func skip() {
        // Mark tutorial as completed
        UserDefaults.standard.set(true, forKey: "tutorialCompleted")
    }
    
    func complete() {
        // Mark tutorial as completed
        UserDefaults.standard.set(true, forKey: "tutorialCompleted")
    }
}

