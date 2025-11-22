//
//  EmailSignupView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct EmailSignupView: View {
    @StateObject private var viewModel = EmailSignupViewModel()
    @ObservedObject var coordinator: AppCoordinator
    
    var body: some View {
        ZStack {
            Color.spendlystBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Constants.Spacing.xl) {
                    headerView
                    inputFieldsView
                    createAccountButtonView
                    loginLinkView
                    privacyFooterView
                }
                .padding(.horizontal, Constants.Padding.l)
                .padding(.vertical, Constants.Padding.xl)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        VStack(spacing: Constants.Spacing.s) {
            Text("emailSignup.appName".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            
            Text("emailSignup.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Constants.Padding.m)
        }
        .padding(.top, Constants.Padding.xxl)
    }
    
    private var inputFieldsView: some View {
        VStack(spacing: Constants.Spacing.l) {
            TextFieldView(
                title: "login.field.email".localized,
                placeholder: "login.field.emailPlaceholder".localized,
                icon: "envelope.fill",
                text: $viewModel.email,
                keyboardType: .emailAddress
            )
            
            TextFieldView(
                title: "login.field.password".localized,
                placeholder: "login.field.passwordPlaceholder".localized,
                icon: "lock.fill",
                text: $viewModel.password,
                isSecure: true,
                showToggle: true,
                showPassword: $viewModel.showPassword
            )
            
            if let error = viewModel.passwordStrengthError {
                HStack {
                    Text(error)
                        .font(.spendlystCaption)
                        .foregroundColor(.red)
                    Spacer()
                }
                .padding(.horizontal, Constants.Padding.s)
            }
            
            TextFieldView(
                title: "emailSignup.field.confirmPassword".localized,
                placeholder: "emailSignup.field.confirmPasswordPlaceholder".localized,
                icon: "lock.fill",
                text: $viewModel.confirmPassword,
                isSecure: true,
                showToggle: true,
                showPassword: $viewModel.showConfirmPassword
            )
            
            if let error = viewModel.passwordMatchError {
                HStack {
                    Text(error)
                        .font(.spendlystCaption)
                        .foregroundColor(.red)
                    Spacer()
                }
                .padding(.horizontal, Constants.Padding.s)
            }
        }
        .padding(.top, Constants.Padding.xl)
    }
    
    private var createAccountButtonView: some View {
        Button(action: {
            viewModel.handleCreateAccount()
            coordinator.handleEmailSignupComplete()
        }) {
            Text("emailSignup.button.createAccount".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: Constants.ButtonHeight.large)
                .background(viewModel.isFormValid ? Color.spendlystPrimary : Color.spendlystIconGray)
                .cornerRadius(Constants.CornerRadius.m)
        }
        .disabled(!viewModel.isFormValid || viewModel.isLoading)
        .shadow(
            color: .black.opacity(Constants.Shadow.buttonOpacity),
            radius: Constants.Shadow.buttonRadius,
            x: 0,
            y: Constants.Shadow.buttonY
        )
    }
    
    private var loginLinkView: some View {
        HStack(spacing: 4) {
            Text("emailSignup.text.haveAccount".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
            
            Button(action: {
                coordinator.handleBackToLogin()
            }) {
                Text("login.button.logIn".localized)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystPrimary)
            }
        }
        .padding(.top, Constants.Padding.s)
    }
    
    private var privacyFooterView: some View {
        VStack(spacing: Constants.Spacing.xs) {
            Text("emailSignup.text.agreeToTerms".localized)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
            
            VStack(spacing: Constants.Spacing.xs) {
                Button(action: {
                    if let url = URL(string: Constants.WebsiteURLs.terms) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Text("authentication.privacy.terms".localized)
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystPrimary)
                        .underline()
                }
                
                Button(action: {
                    if let url = URL(string: Constants.WebsiteURLs.privacy) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Text("authentication.privacy.policy".localized)
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystPrimary)
                        .underline()
                }
            }
        }
        .padding(.top, Constants.Padding.m)
    }
}

#Preview {
    EmailSignupView(coordinator: AppCoordinator())
}

