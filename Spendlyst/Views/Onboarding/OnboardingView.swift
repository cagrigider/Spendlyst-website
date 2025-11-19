//
//  OnboardingView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @ObservedObject var coordinator: AppCoordinator

    var body: some View {
        ZStack {
            Color.spendlystBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: .spacingL) {
                    illustrationView
                    textContentView
                    featureRowView
                    buttonsView
                }
                .padding(.vertical, .spacingL)
            }
        }
    }

    // MARK: - Subviews

    private var illustrationView: some View {
        OnboardingIllustrationView()
            .scaleEffect(0.92) // slightly smaller to fit everything on small screens
    }

    private var textContentView: some View {
        VStack(spacing: .spacingS) {
            Text("onboarding.title".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
                .multilineTextAlignment(.center)

            Text("onboarding.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, .spacingM)
        }
        .padding(.horizontal, .spacingS)
    }

    private var featureRowView: some View {
        OnboardingFeatureRowView()
            .scaleEffect(0.95) // icons a bit smaller
            .padding(.horizontal, .spacingS)
    }

    private var buttonsView: some View {
        VStack(spacing: .spacingM) {
            Button(action: {
                coordinator.handleGetStarted()
            }) {
                Text("onboarding.button.getStarted".localized)
                    .font(.spendlystHeadline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: Constants.ButtonHeight.medium)
                    .background(Color.spendlystPrimary)
                    .cornerRadius(.cornerRadiusM)
            }
            .shadow(
                color: .black.opacity(0.1),
                radius: 8,
                x: 0,
                y: 4
            )

            // V1: Login/Register flow disabled - hidden for now
            // Button(action: {
            //     coordinator.handleLogIn()
            // }) {
            //     Text("onboarding.button.logIn".localized)
            //         .font(.spendlystSubheadline)
            //         .foregroundColor(.spendlystPrimary)
            //         .frame(maxWidth: .infinity)
            //         .frame(height: Constants.ButtonHeight.small)
            //         .overlay(
            //             RoundedRectangle(cornerRadius: .cornerRadiusM)
            //                 .stroke(Color.spendlystPrimary, lineWidth: 1)
            //         )
            //         .cornerRadius(.cornerRadiusM)
            // }
        }
        .padding(.horizontal, .spacingM)
    }
}

#Preview {
    OnboardingView(coordinator: AppCoordinator())
}
