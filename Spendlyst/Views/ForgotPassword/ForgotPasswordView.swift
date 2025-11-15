//
//  ForgotPasswordView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct ForgotPasswordView: View {
    @StateObject private var viewModel = ForgotPasswordViewModel()
    @ObservedObject var coordinator: AppCoordinator
    
    var body: some View {
        ZStack {
            Color.spendlystBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Constants.Spacing.xl) {
                    headerView
                    emailFieldView
                    sendButtonView
                    backToLoginButtonView
                }
                .padding(.horizontal, Constants.Padding.l)
                .padding(.vertical, Constants.Padding.xl)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        VStack(spacing: Constants.Spacing.m) {
            Text("forgotPassword.title".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
                .multilineTextAlignment(.center)
            
            Text("forgotPassword.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Constants.Padding.m)
        }
        .padding(.top, Constants.Padding.xxl)
    }
    
    private var emailFieldView: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            TextFieldView(
                title: "login.field.email".localized,
                placeholder: "login.field.emailPlaceholder".localized,
                icon: "envelope.fill",
                text: $viewModel.email,
                keyboardType: .emailAddress
            )
        }
        .padding(.top, Constants.Padding.xl)
    }
    
    private var sendButtonView: some View {
        Button(action: {
            viewModel.handleSendResetLink()
        }) {
            Text("forgotPassword.button.sendResetLink".localized)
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
    
    private var backToLoginButtonView: some View {
        Button(action: {
            coordinator.handleBackToLogin()
        }) {
            HStack(spacing: Constants.Spacing.s) {
                Image(systemName: "arrow.left")
                    .font(.system(size: Constants.IconSize.s, weight: .medium))
                    .foregroundColor(.spendlystPrimary)
                
                Text("forgotPassword.button.backToLogin".localized)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystPrimary)
            }
        }
        .padding(.top, Constants.Padding.m)
    }
}

#Preview {
    ForgotPasswordView(coordinator: AppCoordinator())
}

