//
//  AuthenticationViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation
import Combine

@MainActor
class AuthenticationViewModel: ObservableObject {
    @Published var showEmailForm = false
    
    func handleAppleSignIn() {
        // TODO: Implement Apple Sign In
        // For now, navigate to home
    }
    
    func handleGoogleSignIn() {
        // TODO: Implement Google Sign In
        // For now, navigate to home
    }
    
    func handleEmailSignIn() {
        showEmailForm = true
        // TODO: Show email form
    }
    
    func handleGuestAccess() {
        // For V1, allow guest access
        // Navigate to home without authentication
    }
}

