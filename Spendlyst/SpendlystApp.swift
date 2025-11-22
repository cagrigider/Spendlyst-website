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
        
        // Always use persistent storage (NOT in-memory)
        // Try App Group first, then fall back to Application Support
        let appGroupIdentifier = "group.cagri.gider.business.Spendlyst"
        var databaseURL: URL?
        
        // Try App Group container
        if let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) {
            databaseURL = containerURL.appendingPathComponent("default.store")
            
            // MARK: - MIGRATION: Move old data to App Group if needed
            let oldURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?.appendingPathComponent("default.store")
            
            if let oldURL = oldURL, let newURL = databaseURL {
                let fileManager = FileManager.default
                
                // If new database doesn't exist (or is empty) but old one does
                if !fileManager.fileExists(atPath: newURL.path) && fileManager.fileExists(atPath: oldURL.path) {
                    print("📦 Migrating data from Application Support to App Group...")
                    
                    // Files to move (sqlite, wal, shm)
                    let filesToMove = [
                        oldURL.path: newURL.path,
                        oldURL.path + "-wal": newURL.path + "-wal",
                        oldURL.path + "-shm": newURL.path + "-shm"
                    ]
                    
                    for (src, dst) in filesToMove {
                        if fileManager.fileExists(atPath: src) {
                            do {
                                // Remove destination if exists (shouldn't happen given check above, but safe)
                                if fileManager.fileExists(atPath: dst) {
                                    try fileManager.removeItem(atPath: dst)
                                }
                                try fileManager.copyItem(atPath: src, toPath: dst)
                                print("✅ Moved \(src) -> \(dst)")
                            } catch {
                                print("❌ Failed to move \(src): \(error.localizedDescription)")
                            }
                        }
                    }
                }
            }
        } else {
            // Fallback to Application Support directory (always persistent)
            if let appSupportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                // Create directory if it doesn't exist
                try? FileManager.default.createDirectory(at: appSupportURL, withIntermediateDirectories: true)
                databaseURL = appSupportURL.appendingPathComponent("default.store")
            }
        }
        
        // Create configuration with explicit URL for persistence
        let modelConfiguration: ModelConfiguration
        if let databaseURL = databaseURL {
            modelConfiguration = ModelConfiguration(schema: schema, url: databaseURL)
        } else {
            // Last resort: use default location (still persistent)
            modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        }

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // Log database location for debugging
            if let databaseURL = databaseURL {
                print("✅ SwiftData database at: \(databaseURL.path)")
                
                // Check if database file exists
                let fileExists = FileManager.default.fileExists(atPath: databaseURL.path)
                print("📁 Database file exists: \(fileExists)")
            } else {
                print("⚠️ Using default SwiftData location")
            }
            
            // Initialize default categories on app launch
            // Ensure initialization runs on main thread since PersistenceService is @MainActor
            if Thread.isMainThread {
                SpendlystApp.initializeDefaultCategories(container: container, databaseURL: databaseURL)
            } else {
                DispatchQueue.main.sync {
                    SpendlystApp.initializeDefaultCategories(container: container, databaseURL: databaseURL)
                }
            }
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error.localizedDescription)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }

    // MARK: - Category Initialization
    
    @MainActor
    private static func initializeDefaultCategories(container: ModelContainer, databaseURL: URL?) {
        let context = ModelContext(container)
        let persistenceService = PersistenceService(modelContext: context)
        
        // Check if categories exist
        let existingCategories = persistenceService.fetchCategories()
        if existingCategories.isEmpty {
            print("📂 Initializing default categories...")
            // Default categories list
            let defaultCategories: [(name: String, icon: String, color: CategoryColorToken)] = [
                ("Salary", "dollarsign.circle.fill", .lime),
                ("Extra Payment", "plus.circle.fill", .green),
                ("Groceries", "cart.fill", .coral),
                ("Transport", "tram.fill", .orange),
                ("Bills", "doc.text.fill", .yellow),
                ("Food & Dining", "fork.knife", .teal),
                ("Shopping", "bag.fill", .purple),
                ("Entertainment", "popcorn.fill", .cyan),
                ("Health", "heart.fill", .coral),
                ("Education", "book.fill", .orange),
                ("Other", "square.grid.2x2.fill", .cyan)
            ]
            
            for category in defaultCategories {
                let categoryData = CategoryData(
                    name: category.name,
                    iconSystemName: category.icon,
                    colorToken: category.color,
                    isDefault: true
                )
                do {
                    try persistenceService.saveCategory(categoryData)
                } catch {
                    print("❌ Failed to save category \(category.name): \(error.localizedDescription)")
                }
            }
            
            // Force save all changes to ensure persistence
            do {
                try context.save()
                print("✅ Default categories initialized and saved to disk")
                
                // Verify categories were saved
                let savedCategories = persistenceService.fetchCategories()
                print("✅ Verified \(savedCategories.count) categories in database")
            } catch {
                print("❌ Failed to save categories context: \(error.localizedDescription)")
            }
        } else {
            print("✅ Found \(existingCategories.count) existing categories")
        }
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
