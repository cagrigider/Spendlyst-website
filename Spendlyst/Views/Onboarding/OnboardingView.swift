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
                VStack(spacing: .spacingXL) {
                    illustrationView
                    textContentView
                    featureRowView
                    buttonsView
                    progressDotsView
                }
                .padding(.vertical, .spacingXL)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var illustrationView: some View {
        OnboardingIllustrationView()
    }
    
    private var textContentView: some View {
        VStack(spacing: .spacingM) {
            Text("Take Control of Your Spending.")
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
                .multilineTextAlignment(.center)
            
            Text("Spendlyst helps you track expenses, understand habits, and plan smarter — effortlessly.")
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, .spacingL)
        }
    }
    
    private var featureRowView: some View {
        OnboardingFeatureRowView()
    }
    
    private var buttonsView: some View {
        VStack(spacing: .spacingM) {
            Button(action: {
                coordinator.handleGetStarted()
            }) {
                Text("Get Started")
                    .font(.spendlystHeadline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.spendlystPrimary)
                    .cornerRadius(.cornerRadiusM)
            }
            .shadow(
                color: .black.opacity(0.1),
                radius: 8,
                x: 0,
                y: 4
            )
            
            Button(action: {
                coordinator.handleLogIn()
            }) {
                Text("Log In")
                    .font(.spendlystSubheadline)
                    .foregroundColor(.spendlystPrimary)
            }
        }
        .padding(.horizontal, .spacingL)
    }
    
    private var progressDotsView: some View {
        OnboardingProgressDotsView(currentPage: viewModel.currentPage, totalPages: 3)
    }
}

#Preview {
    OnboardingView(coordinator: AppCoordinator())
}

