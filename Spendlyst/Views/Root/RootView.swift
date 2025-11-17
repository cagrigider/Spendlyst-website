//
//  RootView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct RootView: View {
    @StateObject private var coordinator = AppCoordinator()
    @AppStorage("appTheme") private var appTheme: String = AppTheme.system.rawValue
    
    private var colorScheme: ColorScheme? {
        guard let theme = AppTheme(rawValue: appTheme) else { return nil }
        return theme.colorScheme
    }
    
    var body: some View {
        Group {
            switch coordinator.currentRoute {
            case .onboarding:
                OnboardingView(coordinator: coordinator)
            case .authentication:
                AuthenticationView(coordinator: coordinator)
            case .login:
                LoginView(coordinator: coordinator)
            case .forgotPassword:
                ForgotPasswordView(coordinator: coordinator)
            case .emailSignup:
                EmailSignupView(coordinator: coordinator)
            case .home:
                MainTabView()
            case .budgets:
                BudgetsView()
            }
        }
        .preferredColorScheme(colorScheme)
    }
}

#Preview {
    RootView()
}

