//
//  SettingsViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Testing
@testable import Spendlyst

@Suite("SettingsViewModel Tests")
struct SettingsViewModelTests {
    
    @Test("Initial state should have default user data")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = SettingsViewModel()
            
            #expect(!viewModel.userName.isEmpty)
            #expect(!viewModel.userEmail.isEmpty)
            #expect(viewModel.notificationsEnabled == true)
        }
    }
    
    @Test("Notifications can be toggled")
    func testToggleNotifications() async {
        await MainActor.run {
            let viewModel = SettingsViewModel()
            let initialValue = viewModel.notificationsEnabled
            
            viewModel.notificationsEnabled.toggle()
            
            #expect(viewModel.notificationsEnabled != initialValue)
        }
    }
    
    @Test("Logout method exists and can be called")
    func testLogout() async {
        await MainActor.run {
            let viewModel = SettingsViewModel()
            
            // Should not crash
            viewModel.logout()
            
            #expect(true) // If we get here, logout didn't crash
        }
    }
}

