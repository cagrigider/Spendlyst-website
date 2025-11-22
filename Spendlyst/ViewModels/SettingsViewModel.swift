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
    @Published var isAppLockEnabled: Bool = false
    @Published var selectedCurrencyCode: String = LocaleManager.shared.preferredCurrencyCode
    
    private var biometricService = BiometricService.shared
    private let localeManager = LocaleManager.shared
    
    init() {
        // Load saved theme preference
        if let savedTheme = UserDefaults.standard.string(forKey: "appTheme"),
           let theme = AppTheme(rawValue: savedTheme) {
            selectedTheme = theme
        }
        
        // Load lock preference
        isAppLockEnabled = biometricService.isAppLockEnabled
        
        // Load currency preference
        selectedCurrencyCode = localeManager.preferredCurrencyCode
    }
    
    func setTheme(_ theme: AppTheme) {
        selectedTheme = theme
        UserDefaults.standard.set(theme.rawValue, forKey: "appTheme")
    }
    
    func setCurrency(_ currencyCode: String) {
        selectedCurrencyCode = currencyCode
        localeManager.setCurrencyCode(currencyCode)
        // Also set locale based on currency (simplified - you could make this smarter)
        let localeIdentifier = getLocaleIdentifier(for: currencyCode)
        localeManager.setLocaleIdentifier(localeIdentifier)
    }
    
    private func getLocaleIdentifier(for currencyCode: String) -> String {
        // Map currency codes to common locale identifiers
        switch currencyCode {
        case "USD": return "en_US"
        case "EUR": return "en_EU"
        case "GBP": return "en_GB"
        case "JPY": return "ja_JP"
        case "TRY": return "tr_TR"
        case "CNY": return "zh_CN"
        case "INR": return "en_IN"
        case "AUD": return "en_AU"
        case "CAD": return "en_CA"
        case "CHF": return "de_CH"
        case "BRL": return "pt_BR"
        case "MXN": return "es_MX"
        case "KRW": return "ko_KR"
        case "SGD": return "en_SG"
        case "HKD": return "zh_HK"
        default: return Locale.current.identifier
        }
    }
    
    func toggleAppLock(_ enabled: Bool) {
        isAppLockEnabled = enabled
        biometricService.isAppLockEnabled = enabled
        if enabled {
            // Optionally authenticate immediately to confirm ownership before enabling
            // For simplicity, we just enable it for next launch
        }
    }
    
    func logout() {
        // V1: No login required, so logout is disabled
        // In V2, this would clear session and navigate to login
        // For now, just clear any local preferences if needed
    }
}
