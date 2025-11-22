//
//  RootView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct RootView: View {
    @StateObject private var coordinator = AppCoordinator()
    @ObservedObject private var biometricService = BiometricService.shared
    @AppStorage("appTheme") private var appTheme: String = AppTheme.system.rawValue
    @Environment(\.scenePhase) private var scenePhase
    
    private var colorScheme: ColorScheme? {
        guard let theme = AppTheme(rawValue: appTheme) else { return nil }
        return theme.colorScheme
    }
    
    var body: some View {
        ZStack {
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
            
            if biometricService.isLocked {
                LockView()
                    .zIndex(999)
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(colorScheme)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .inactive || newPhase == .background {
                // Lock the app when leaving
                biometricService.lockApp()
            } else if newPhase == .active {
                // Try to unlock when returning if locked
                if biometricService.isLocked {
                    biometricService.authenticate()
                }
            }
        }
        .onAppear {
            // Initial check
            if biometricService.isLocked {
                biometricService.authenticate()
            }
        }
    }
}

#Preview {
    RootView()
}
