//
//  AuthenticationView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct AuthenticationView: View {
    @StateObject private var viewModel = AuthenticationViewModel()
    @ObservedObject var coordinator: AppCoordinator
    
    var body: some View {
        ZStack {
            Color.spendlystBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Constants.Spacing.xl) {
                    headerView
                    authenticationButtonsView
                    dividerView
                    logInButtonView
                    Spacer()
                    guestAccessButtonView
                    privacyFooterView
                }
                .padding(.horizontal, Constants.Padding.l)
                .padding(.vertical, Constants.Padding.xl)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        VStack(spacing: Constants.Spacing.s) {
            Text("authentication.appName".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            
            Text("authentication.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Constants.Padding.m)
        }
        .padding(.top, Constants.Padding.xxl)
    }
    
    private var authenticationButtonsView: some View {
        VStack(spacing: Constants.Spacing.m) {
            AuthenticationButtonView(provider: .apple) {
                viewModel.handleAppleSignIn()
                coordinator.handleAuthenticationComplete()
            }
            
            AuthenticationButtonView(provider: .google) {
                viewModel.handleGoogleSignIn()
                coordinator.handleAuthenticationComplete()
            }
            
            AuthenticationButtonView(provider: .email) {
                coordinator.handleEmailSignUp()
            }
        }
        .padding(.top, Constants.Padding.xl)
    }
    
    private var dividerView: some View {
        DividerWithText(text: "authentication.divider.or".localized)
    }
    
    private var logInButtonView: some View {
        Button(action: {
            coordinator.handleLogIn()
        }) {
            Text("authentication.button.logInInstead".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystPrimary)
        }
    }
    
    private var guestAccessButtonView: some View {
        Button(action: {
            coordinator.handleGuestAccess()
        }) {
            Text("authentication.button.guest".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .underline()
        }
    }
    
    private var privacyFooterView: some View {
        PrivacyFooter(
            onTermsTapped: {
                if let url = URL(string: Constants.WebsiteURLs.terms) {
                    UIApplication.shared.open(url)
                }
            },
            onPrivacyTapped: {
                if let url = URL(string: Constants.WebsiteURLs.privacy) {
                    UIApplication.shared.open(url)
                }
            }
        )
        .padding(.bottom, Constants.Padding.m)
    }
}

#Preview {
    AuthenticationView(coordinator: AppCoordinator())
}

