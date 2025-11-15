//
//  AppCoordinator.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

enum AppRoute {
    case onboarding
    case authentication
    case home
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
        navigate(to: .authentication)
    }
    
    func handleAuthenticationComplete() {
        navigate(to: .home)
    }
    
    func handleGuestAccess() {
        // Allow guest access for V1
        navigate(to: .home)
    }
}

