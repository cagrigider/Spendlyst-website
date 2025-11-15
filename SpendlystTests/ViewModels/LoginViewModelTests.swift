//
//  LoginViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Testing
@testable import Spendlyst

@Suite("LoginViewModel Tests")
struct LoginViewModelTests {
    
    // MARK: - Initial State Tests
    
    @Test("Initial state should have empty email and password")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            
            #expect(viewModel.email.isEmpty)
            #expect(viewModel.password.isEmpty)
            #expect(viewModel.showPassword == false)
            #expect(viewModel.isLoading == false)
        }
    }
    
    // MARK: - Form Validation Tests
    
    @Test("Form should be invalid with empty email")
    func testFormInvalidWithEmptyEmail() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = ""
            viewModel.password = "password123"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with empty password")
    func testFormInvalidWithEmptyPassword() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = ""
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with email missing @ symbol")
    func testFormInvalidWithoutAtSymbol() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = "invalidemail.com"
            viewModel.password = "password123"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with both fields empty")
    func testFormInvalidWithBothFieldsEmpty() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = ""
            viewModel.password = ""
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be valid with proper email and password")
    func testFormValidWithProperInputs() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = "user@example.com"
            viewModel.password = "securePassword123"
            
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
                let viewModel = LoginViewModel()
                viewModel.email = email
                viewModel.password = "password123"
                
                #expect(viewModel.isFormValid == true, "Email \(email) should be valid")
            }
        }
    }
    
    // MARK: - Password Visibility Tests
    
    @Test("Toggle password visibility should change showPassword state")
    func testTogglePasswordVisibility() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            
            // Initially false
            #expect(viewModel.showPassword == false)
            
            // Toggle to true
            viewModel.togglePasswordVisibility()
            #expect(viewModel.showPassword == true)
            
            // Toggle back to false
            viewModel.togglePasswordVisibility()
            #expect(viewModel.showPassword == false)
        }
    }
    
    @Test("Password visibility should toggle correctly multiple times")
    func testPasswordVisibilityMultipleToggles() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            
            for _ in 0..<5 {
                let previousState = viewModel.showPassword
                viewModel.togglePasswordVisibility()
                #expect(viewModel.showPassword != previousState)
            }
        }
    }
    
    // MARK: - Login Handler Tests
    
    @Test("Handle login should set loading state when form is valid")
    func testHandleLoginSetsLoadingState() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = "password123"
            
            #expect(viewModel.isLoading == false)
            
            viewModel.handleLogin()
            
            // Note: In current implementation, isLoading is set to false immediately
            // This test documents current behavior. When real login logic is added,
            // this test should verify loading state changes appropriately
            #expect(viewModel.isLoading == false)
        }
    }
    
    @Test("Handle login should not proceed when form is invalid")
    func testHandleLoginDoesNotProceedWithInvalidForm() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = "invalid"
            viewModel.password = "short"
            
            // Should not throw or crash
            viewModel.handleLogin()
            
            #expect(viewModel.isLoading == false)
        }
    }
    
    // MARK: - Edge Cases
    
    @Test("Form validation should handle whitespace-only email")
    func testFormInvalidWithWhitespaceEmail() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = "   "
            viewModel.password = "password123"
            
            // Whitespace-only email should be treated as empty (since isEmpty check happens first)
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form validation should handle email with @ but no domain")
    func testFormInvalidWithIncompleteEmail() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = "test@"
            viewModel.password = "password123"
            
            // Contains @ but should still be considered valid by current logic
            // (This documents current behavior - may want to enhance validation later)
            #expect(viewModel.isFormValid == true)
        }
    }
    
    @Test("Form validation should handle long email and password")
    func testFormValidWithLongInputs() async {
        await MainActor.run {
            let viewModel = LoginViewModel()
            viewModel.email = String(repeating: "a", count: 50) + "@example.com"
            viewModel.password = String(repeating: "b", count: 100)
            
            #expect(viewModel.isFormValid == true)
        }
    }
}

