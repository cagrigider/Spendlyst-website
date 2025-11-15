//
//  AuthenticationViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Testing
@testable import Spendlyst

@Suite("AuthenticationViewModel Tests")
struct AuthenticationViewModelTests {
    
    // MARK: - Initial State Tests
    
    @Test("Initial state should have showEmailForm set to false")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            #expect(viewModel.showEmailForm == false)
        }
    }
    
    // MARK: - Email Form Visibility Tests
    
    @Test("Handle email sign in should set showEmailForm to true")
    func testHandleEmailSignInShowsForm() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            #expect(viewModel.showEmailForm == false)
            
            viewModel.handleEmailSignIn()
            
            #expect(viewModel.showEmailForm == true)
        }
    }
    
    @Test("Show email form should be toggleable")
    func testShowEmailFormIsToggleable() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            // Start false
            #expect(viewModel.showEmailForm == false)
            
            // Set to true
            viewModel.showEmailForm = true
            #expect(viewModel.showEmailForm == true)
            
            // Set back to false
            viewModel.showEmailForm = false
            #expect(viewModel.showEmailForm == false)
        }
    }
    
    @Test("Multiple calls to handleEmailSignIn should keep form visible")
    func testMultipleEmailSignInCalls() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            viewModel.handleEmailSignIn()
            #expect(viewModel.showEmailForm == true)
            
            viewModel.handleEmailSignIn()
            #expect(viewModel.showEmailForm == true)
            
            viewModel.handleEmailSignIn()
            #expect(viewModel.showEmailForm == true)
        }
    }
    
    // MARK: - Handler Methods Tests
    
    @Test("Handle Apple sign in should not throw error")
    func testHandleAppleSignIn() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            // Should not throw or crash
            viewModel.handleAppleSignIn()
            
            // Verify email form state is unchanged
            #expect(viewModel.showEmailForm == false)
        }
    }
    
    @Test("Handle Google sign in should not throw error")
    func testHandleGoogleSignIn() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            // Should not throw or crash
            viewModel.handleGoogleSignIn()
            
            // Verify email form state is unchanged
            #expect(viewModel.showEmailForm == false)
        }
    }
    
    @Test("Handle guest access should not throw error")
    func testHandleGuestAccess() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            // Should not throw or crash
            viewModel.handleGuestAccess()
            
            // Verify email form state is unchanged
            #expect(viewModel.showEmailForm == false)
        }
    }
    
    // MARK: - State Management Tests
    
    @Test("Email form should remain independent of other handlers")
    func testEmailFormIndependentState() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            // Show email form
            viewModel.handleEmailSignIn()
            #expect(viewModel.showEmailForm == true)
            
            // Other handlers should not affect email form state
            viewModel.handleAppleSignIn()
            #expect(viewModel.showEmailForm == true)
            
            viewModel.handleGoogleSignIn()
            #expect(viewModel.showEmailForm == true)
            
            viewModel.handleGuestAccess()
            #expect(viewModel.showEmailForm == true)
        }
    }
    
    @Test("ViewModel should handle rapid state changes")
    func testRapidStateChanges() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            // Rapidly toggle showEmailForm
            for i in 0..<10 {
                viewModel.showEmailForm = i % 2 == 0
                #expect(viewModel.showEmailForm == (i % 2 == 0))
            }
        }
    }
    
    // MARK: - Edge Cases
    
    @Test("Handle email sign in should work from any state")
    func testHandleEmailSignInFromAnyState() async {
        await MainActor.run {
            let viewModel = AuthenticationViewModel()
            
            // Test from false state
            viewModel.showEmailForm = false
            viewModel.handleEmailSignIn()
            #expect(viewModel.showEmailForm == true)
            
            // Test from true state
            viewModel.showEmailForm = true
            viewModel.handleEmailSignIn()
            #expect(viewModel.showEmailForm == true)
        }
    }
}

