//
//  AppCoordinator.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI
import Combine

enum AppRoute {
    case onboarding
    case authentication
    case login
    case forgotPassword
    case emailSignup
    case home
    case budgets
}

class AppCoordinator: ObservableObject {
    @Published var currentRoute: AppRoute = .onboarding
    
    func navigate(to route: AppRoute) {
        currentRoute = route
    }
    
    func handleGetStarted() {
        navigate(to: .authentication)
    }
    
    func handleLogIn() {
        navigate(to: .login)
    }
    
    func handleAuthenticationComplete() {
        navigate(to: .home)
    }
    
    func handleLoginComplete() {
        navigate(to: .home)
    }
    
    func handleSignUp() {
        navigate(to: .authentication)
    }
    
    func handleGuestAccess() {
        // Allow guest access for V1
        navigate(to: .home)
    }
    
    func handleForgotPassword() {
        navigate(to: .forgotPassword)
    }
    
    func handleBackToLogin() {
        navigate(to: .login)
    }
    
    func handleEmailSignUp() {
        navigate(to: .emailSignup)
    }
    
    func handleEmailSignupComplete() {
        navigate(to: .home)
    }
}

