//
//  EmailSignupViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation
import Combine

@MainActor
class EmailSignupViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var showPassword: Bool = false
    @Published var showConfirmPassword: Bool = false
    @Published var isLoading: Bool = false
    
    var isFormValid: Bool {
        !email.isEmpty &&
        email.contains("@") &&
        !password.isEmpty &&
        password.count >= 8 &&
        password == confirmPassword
    }
    
    var passwordMatchError: String? {
        guard !password.isEmpty && !confirmPassword.isEmpty else { return nil }
        return password == confirmPassword ? nil : "Passwords do not match"
    }
    
    var passwordStrengthError: String? {
        guard !password.isEmpty else { return nil }
        if password.count < 8 {
            return "Password must be at least 8 characters"
        }
        return nil
    }
    
    func handleCreateAccount() {
        guard isFormValid else { return }
        isLoading = true
        // TODO: Implement actual signup logic
        // For now, this will be handled by coordinator
        isLoading = false
    }
    
    func togglePasswordVisibility() {
        showPassword.toggle()
    }
    
    func toggleConfirmPasswordVisibility() {
        showConfirmPassword.toggle()
    }
}

