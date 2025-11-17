//
//  SettingsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Combine
import SwiftUI

enum AppTheme: String, CaseIterable {
    case light = "light"
    case dark = "dark"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .light: return "settings.theme.light".localized
        case .dark: return "settings.theme.dark".localized
        case .system: return "settings.theme.system".localized
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
}

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var userName: String = "Alex Thompson"
    @Published var userEmail: String = "alex.thompson@example.com"
    @Published var notificationsEnabled: Bool = true
    @Published var selectedTheme: AppTheme = .system
    
    init() {
        // Load saved theme preference
        if let savedTheme = UserDefaults.standard.string(forKey: "appTheme"),
           let theme = AppTheme(rawValue: savedTheme) {
            selectedTheme = theme
        }
    }
    
    func setTheme(_ theme: AppTheme) {
        selectedTheme = theme
        UserDefaults.standard.set(theme.rawValue, forKey: "appTheme")
    }
    
    func logout() {
        // In a real app, clear session and navigate to login
    }
}

