//
//  SpendlystApp.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI
import SwiftData
import UIKit

@main
struct SpendlystApp: App {
    init() {
        configureAppearance()
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Transaction.self,
            CategoryData.self,
            BudgetData.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }

    // MARK: - Global UI Appearance
    private func configureAppearance() {
        // Search bar
        let searchBarAppearance = UISearchBar.appearance()
        searchBarAppearance.barTintColor = .clear
        searchBarAppearance.searchTextField.backgroundColor = UIColor.systemGray5

        // Tab bar flicker prevention and color normalization
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor(Color.spendlystBackground)
        tabAppearance.stackedLayoutAppearance.normal.iconColor = UIColor.systemGray
        tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.systemGray]
        tabAppearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.spendlystPrimary)
        tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.spendlystPrimary)]
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
    }
}
