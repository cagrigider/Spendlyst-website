//
//  EmailSignupViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Testing
@testable import Spendlyst

@Suite("EmailSignupViewModel Tests")
struct EmailSignupViewModelTests {
    
    // MARK: - Initial State Tests
    
    @Test("Initial state should have empty fields")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            
            #expect(viewModel.email.isEmpty)
            #expect(viewModel.password.isEmpty)
            #expect(viewModel.confirmPassword.isEmpty)
            #expect(viewModel.showPassword == false)
            #expect(viewModel.showConfirmPassword == false)
            #expect(viewModel.isLoading == false)
        }
    }
    
    // MARK: - Form Validation Tests
    
    @Test("Form should be invalid with empty email")
    func testFormInvalidWithEmptyEmail() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.password = "password123"
            viewModel.confirmPassword = "password123"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with invalid email format")
    func testFormInvalidWithInvalidEmail() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "invalidemail"
            viewModel.password = "password123"
            viewModel.confirmPassword = "password123"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with empty password")
    func testFormInvalidWithEmptyPassword() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "test@example.com"
            viewModel.confirmPassword = "password123"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid with password less than 8 characters")
    func testFormInvalidWithShortPassword() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = "short"
            viewModel.confirmPassword = "short"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be invalid when passwords do not match")
    func testFormInvalidWithMismatchedPasswords() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = "password123"
            viewModel.confirmPassword = "different123"
            
            #expect(viewModel.isFormValid == false)
        }
    }
    
    @Test("Form should be valid with all valid inputs")
    func testFormValidWithValidInputs() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = "password123"
            viewModel.confirmPassword = "password123"
            
            #expect(viewModel.isFormValid == true)
        }
    }
    
    // MARK: - Password Validation Tests
    
    @Test("Password strength error should be nil when password is empty")
    func testPasswordStrengthErrorNilWhenEmpty() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            
            #expect(viewModel.passwordStrengthError == nil)
        }
    }
    
    @Test("Password strength error should show when password is too short")
    func testPasswordStrengthErrorWithShortPassword() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.password = "short"
            
            #expect(viewModel.passwordStrengthError != nil)
            #expect(viewModel.passwordStrengthError?.contains("8 characters") == true)
        }
    }
    
    @Test("Password strength error should be nil with valid password")
    func testPasswordStrengthErrorNilWithValidPassword() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.password = "password123"
            
            #expect(viewModel.passwordStrengthError == nil)
        }
    }
    
    // MARK: - Password Match Tests
    
    @Test("Password match error should be nil when both fields are empty")
    func testPasswordMatchErrorNilWhenEmpty() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            
            #expect(viewModel.passwordMatchError == nil)
        }
    }
    
    @Test("Password match error should be nil when only password is entered")
    func testPasswordMatchErrorNilWhenOnlyPasswordEntered() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.password = "password123"
            
            #expect(viewModel.passwordMatchError == nil)
        }
    }
    
    @Test("Password match error should show when passwords do not match")
    func testPasswordMatchErrorWithMismatchedPasswords() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.password = "password123"
            viewModel.confirmPassword = "different123"
            
            #expect(viewModel.passwordMatchError != nil)
            #expect(viewModel.passwordMatchError?.contains("do not match") == true)
        }
    }
    
    @Test("Password match error should be nil when passwords match")
    func testPasswordMatchErrorNilWhenPasswordsMatch() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.password = "password123"
            viewModel.confirmPassword = "password123"
            
            #expect(viewModel.passwordMatchError == nil)
        }
    }
    
    // MARK: - Password Visibility Tests
    
    @Test("Toggle password visibility should work")
    func testTogglePasswordVisibility() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            
            #expect(viewModel.showPassword == false)
            
            viewModel.togglePasswordVisibility()
            
            #expect(viewModel.showPassword == true)
            
            viewModel.togglePasswordVisibility()
            
            #expect(viewModel.showPassword == false)
        }
    }
    
    @Test("Toggle confirm password visibility should work")
    func testToggleConfirmPasswordVisibility() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            
            #expect(viewModel.showConfirmPassword == false)
            
            viewModel.toggleConfirmPasswordVisibility()
            
            #expect(viewModel.showConfirmPassword == true)
            
            viewModel.toggleConfirmPasswordVisibility()
            
            #expect(viewModel.showConfirmPassword == false)
        }
    }
    
    // MARK: - Create Account Tests
    
    @Test("Handle create account should not proceed when form is invalid")
    func testHandleCreateAccountDoesNotProceedWithInvalidForm() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "invalid"
            
            // Should not throw or crash
            viewModel.handleCreateAccount()
            
            #expect(viewModel.isLoading == false)
        }
    }
    
    @Test("Handle create account should work when form is valid")
    func testHandleCreateAccountWithValidForm() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = "password123"
            viewModel.confirmPassword = "password123"
            
            #expect(viewModel.isLoading == false)
            
            viewModel.handleCreateAccount()
            
            // Note: In current implementation, isLoading is set to false immediately
            // This test documents current behavior. When real signup logic is added,
            // this test should verify loading state changes appropriately
            #expect(viewModel.isLoading == false)
        }
    }
    
    // MARK: - Edge Cases
    
    @Test("Form validation should handle various email formats")
    func testFormValidationWithVariousEmailFormats() async {
        await MainActor.run {
            let validEmails = [
                "test@example.com",
                "user.name@example.co.uk",
                "user+tag@example.org",
                "user123@test-domain.com"
            ]
            
            for email in validEmails {
                let viewModel = EmailSignupViewModel()
                viewModel.email = email
                viewModel.password = "password123"
                viewModel.confirmPassword = "password123"
                
                #expect(viewModel.isFormValid == true, "Email \(email) should be valid")
            }
        }
    }
    
    @Test("Password validation should handle exact 8 character password")
    func testPasswordValidationWithExact8Characters() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = "12345678"
            viewModel.confirmPassword = "12345678"
            
            #expect(viewModel.isFormValid == true)
            #expect(viewModel.passwordStrengthError == nil)
        }
    }
    
    @Test("Password validation should reject 7 character password")
    func testPasswordValidationWith7Characters() async {
        await MainActor.run {
            let viewModel = EmailSignupViewModel()
            viewModel.email = "test@example.com"
            viewModel.password = "1234567"
            viewModel.confirmPassword = "1234567"
            
            #expect(viewModel.isFormValid == false)
            #expect(viewModel.passwordStrengthError != nil)
        }
    }
}

