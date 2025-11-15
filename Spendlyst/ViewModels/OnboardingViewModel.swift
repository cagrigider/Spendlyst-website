//
//  OnboardingViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation
import Combine

@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var currentPage: Int = 0
    
    func handleGetStarted() {
        // Navigation will be handled by coordinator
    }
    
    func handleLogIn() {
        // Navigation will be handled by coordinator
    }
}

