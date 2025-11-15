//
//  LoginViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation
import Combine

@MainActor
class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var showPassword: Bool = false
    @Published var isLoading: Bool = false
    
    var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty && email.contains("@")
    }
    
    func handleLogin() {
        guard isFormValid else { return }
        isLoading = true
        // TODO: Implement actual login logic
        // For now, this will be handled by coordinator
        isLoading = false
    }
    
    func handleForgotPassword() {
        // TODO: Navigate to forgot password screen
    }
    
    func handleAppleSignIn() {
        // TODO: Implement Apple Sign In
    }
    
    func handleGoogleSignIn() {
        // TODO: Implement Google Sign In
    }
    
    func togglePasswordVisibility() {
        showPassword.toggle()
    }
}

