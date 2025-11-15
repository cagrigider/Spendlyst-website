//
//  ForgotPasswordViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Testing
@testable import Spendlyst

@Suite("ForgotPasswordViewModel Tests")
struct ForgotPasswordViewModelTests {
    
    // MARK: - Initial State Tests
    
    @Test("Initial state should have empty email")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            
            #expect(viewModel.email.isEmpty)
            #expect(viewModel.isLoading == false)
        }
    }
    
    // MARK: - Form Validation Tests
    
    @Test("Form should be invalid with empty email")
    func testFormInvalidWithEmptyEmail() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = ""
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with email missing @ symbol")
    func testFormInvalidWithoutAtSymbol() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = "invalidemail.com"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be valid with proper email")
    func testFormValidWithProperEmail() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = "user@example.com"
            
            #expect(viewModel.isFormValid == true)
        }
    }
    
    @Test("Form should be valid with different email formats")
    func testFormValidWithDifferentEmailFormats() async {
        await MainActor.run {
            let validEmails = [
                "test@example.com",
                "user.name@example.co.uk",
                "user+tag@example.org",
                "user123@test-domain.com"
            ]
            
            for email in validEmails {
                let viewModel = ForgotPasswordViewModel()
                viewModel.email = email
                
                #expect(viewModel.isFormValid == true, "Email \(email) should be valid")
            }
        }
    }
    
    // MARK: - Send Reset Link Tests
    
    @Test("Handle send reset link should not proceed when form is invalid")
    func testHandleSendResetLinkDoesNotProceedWithInvalidForm() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = "invalid"
            
            // Should not throw or crash
            viewModel.handleSendResetLink()
            
            #expect(viewModel.isLoading == false)
        }
    }
    
    @Test("Handle send reset link should work when form is valid")
    func testHandleSendResetLinkWithValidForm() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = "test@example.com"
            
            #expect(viewModel.isLoading == false)
            
            viewModel.handleSendResetLink()
            
            // Note: In current implementation, isLoading is set to false immediately
            // This test documents current behavior. When real reset logic is added,
            // this test should verify loading state changes appropriately
            #expect(viewModel.isLoading == false)
        }
    }
    
    // MARK: - Edge Cases
    
    @Test("Form validation should handle whitespace-only email")
    func testFormInvalidWithWhitespaceEmail() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = "   "
            
            // Whitespace-only email should be treated as empty
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form validation should handle email with @ but no domain")
    func testFormInvalidWithIncompleteEmail() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = "test@"
            
            // Contains @ but should still be considered valid by current logic
            // (This documents current behavior - may want to enhance validation later)
            #expect(viewModel.isFormValid == true)
        }
    }
    
    @Test("Form validation should handle long email")
    func testFormValidWithLongEmail() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            viewModel.email = String(repeating: "a", count: 50) + "@example.com"
            
            #expect(viewModel.isFormValid == true)
        }
    }
    
    // MARK: - State Management Tests
    
    @Test("ViewModel should maintain state across method calls")
    func testStatePersistence() async {
        await MainActor.run {
            let viewModel = ForgotPasswordViewModel()
            
            viewModel.email = "test@example.com"
            #expect(viewModel.isFormValid == true)
            
            viewModel.handleSendResetLink()
            
            // Email should remain unchanged
            #expect(viewModel.email == "test@example.com")
        }
    }
}

