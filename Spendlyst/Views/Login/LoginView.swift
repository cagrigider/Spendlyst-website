//
//  LoginView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @ObservedObject var coordinator: AppCoordinator
    
    var body: some View {
        ZStack {
            Color.spendlystBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Constants.Spacing.xl) {
                    headerView
                    inputFieldsView
                    primaryButtonView
                    signUpLinkView
                    dividerView
                    socialLoginView
                }
                .padding(.horizontal, Constants.Padding.l)
                .padding(.vertical, Constants.Padding.xl)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        VStack(spacing: Constants.Spacing.s) {
            Text(LocalizedStringKey(LoginStrings.appName.rawValue))
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            
            Text(LocalizedStringKey(LoginStrings.welcomeBack.rawValue))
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
                title: LocalizedStringKey(LoginStrings.emailAddress.rawValue),
                placeholder: LocalizedStringKey(LoginStrings.emailPlaceholder.rawValue),
                icon: "envelope.fill",
                text: $viewModel.email,
                keyboardType: .emailAddress
            )
            
            TextFieldView(
                title: LocalizedStringKey(LoginStrings.password.rawValue),
                placeholder: LocalizedStringKey(LoginStrings.passwordPlaceholder.rawValue),
                icon: "lock.fill",
                text: $viewModel.password,
                isSecure: true,
                showToggle: true,
                showPassword: $viewModel.showPassword
            )
            
            HStack {
                Button(action: {
                    viewModel.handleForgotPassword()
                }) {
                    Text(LocalizedStringKey(LoginStrings.forgotPassword.rawValue))
                        .font(.spendlystBody)
                        .foregroundColor(.spendlystPrimary)
                }
                Spacer()
            }
        }
        .padding(.top, Constants.Padding.xl)
    }
    
    private var primaryButtonView: some View {
        Button(action: {
            viewModel.handleLogin()
            coordinator.handleLoginComplete()
        }) {
            Text(LocalizedStringKey(LoginStrings.logIn.rawValue))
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
    
    private var signUpLinkView: some View {
        HStack(spacing: 4) {
            Text(LocalizedStringKey(LoginStrings.dontHaveAccount.rawValue))
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
            
            Button(action: {
                coordinator.handleSignUp()
            }) {
                Text(LocalizedStringKey(LoginStrings.signUp.rawValue))
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystPrimary)
            }
        }
    }
    
    private var dividerView: some View {
        DividerWithText(text: LocalizedStringKey(LoginStrings.orContinueWith.rawValue))
    }
    
    private var socialLoginView: some View {
        SocialLoginButtons(
            onAppleTapped: {
                viewModel.handleAppleSignIn()
                coordinator.handleLoginComplete()
            },
            onGoogleTapped: {
                viewModel.handleGoogleSignIn()
                coordinator.handleLoginComplete()
            }
        )
    }
}

#Preview {
    LoginView(coordinator: AppCoordinator())
}

