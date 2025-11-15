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
            Text("login.appName".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            
            Text("login.welcomeBack".localized)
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
            
            HStack {
                Button(action: {
                    coordinator.handleForgotPassword()
                }) {
                    Text("login.button.forgotPassword".localized)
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
            Text("login.button.logIn".localized)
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
            Text("login.text.noAccount".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
            
            Button(action: {
                coordinator.handleSignUp()
            }) {
                Text("login.button.signUp".localized)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystPrimary)
            }
        }
    }
    
    private var dividerView: some View {
        DividerWithText(text: "login.divider.orContinueWith".localized)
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

