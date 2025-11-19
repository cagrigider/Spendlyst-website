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
    // For V1: Skip authentication, go directly to home after onboarding
    @Published var currentRoute: AppRoute = {
        // Check if onboarding has been completed
        if UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
            return .home
        }
        return .onboarding
    }()
    
    func navigate(to route: AppRoute) {
        currentRoute = route
    }
    
    func handleGetStarted() {
        // V1: Skip authentication, go directly to home
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        navigate(to: .home)
    }
    
    // V1: Authentication flow disabled - all these methods redirect to home
    func handleLogIn() {
        // V1: Skip login, go to home
        navigate(to: .home)
    }
    
    func handleAuthenticationComplete() {
        navigate(to: .home)
    }
    
    func handleLoginComplete() {
        navigate(to: .home)
    }
    
    func handleSignUp() {
        // V1: Skip signup, go to home
        navigate(to: .home)
    }
    
    func handleGuestAccess() {
        // V1: Guest access is the default - go to home
        navigate(to: .home)
    }
    
    func handleForgotPassword() {
        // V1: Skip forgot password, go to home
        navigate(to: .home)
    }
    
    func handleBackToLogin() {
        // V1: Skip login, go to home
        navigate(to: .home)
    }
    
    func handleEmailSignUp() {
        // V1: Skip email signup, go to home
        navigate(to: .home)
    }
    
    func handleEmailSignupComplete() {
        navigate(to: .home)
    }
}

