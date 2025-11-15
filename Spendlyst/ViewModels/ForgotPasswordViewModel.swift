//
//  ForgotPasswordViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation
import Combine

@MainActor
class ForgotPasswordViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var isLoading: Bool = false
    
    var isFormValid: Bool {
        !email.isEmpty && email.contains("@")
    }
    
    func handleSendResetLink() {
        guard isFormValid else { return }
        isLoading = true
        // TODO: Implement actual password reset logic
        // For now, this will be handled by coordinator
        isLoading = false
    }
}

