//
//  TutorialView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct TutorialView: View {
    @StateObject private var viewModel = TutorialViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                headerSection
                featureContent
                pageIndicator
                actionButtons
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: Constants.Spacing.s) {
            HStack {
                Spacer()
                Button(action: {
                    viewModel.skip()
                    dismiss()
                }) {
                    Text("tutorial.button.skip".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextSecondary)
                }
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.top, Constants.Padding.m)
            
            Text("tutorial.title".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            
            Text("tutorial.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Constants.Padding.l)
        }
        .padding(.bottom, Constants.Padding.xl)
    }
    
    private var featureContent: some View {
        TabView(selection: $viewModel.currentPage) {
            ForEach(Array(viewModel.features.enumerated()), id: \.offset) { index, feature in
                featureCard(feature: feature)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: 400)
    }
    
    private func featureCard(feature: TutorialFeature) -> some View {
        VStack(spacing: Constants.Spacing.l) {
            ZStack {
                Circle()
                    .fill(Color.spendlystPrimary.opacity(0.12))
                    .frame(width: 120, height: 120)
                Image(systemName: feature.iconName)
                    .font(.system(size: 60, weight: .medium))
                    .foregroundColor(.spendlystPrimary)
            }
            
            VStack(spacing: Constants.Spacing.m) {
                Text(feature.title)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
                    .multilineTextAlignment(.center)
                
                Text(feature.description)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Constants.Padding.xl)
            }
        }
    }
    
    private var pageIndicator: some View {
        HStack(spacing: Constants.Spacing.s) {
            ForEach(0..<viewModel.totalPages, id: \.self) { index in
                Circle()
                    .fill(index == viewModel.currentPage ? Color.spendlystPrimary : Color.spendlystIconGray.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, Constants.Padding.l)
    }
    
    private var actionButtons: some View {
        HStack(spacing: Constants.Spacing.m) {
            if viewModel.currentPage > 0 {
                Button(action: {
                    viewModel.previousPage()
                }) {
                    Text("tutorial.button.previous".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.spendlystCardBackground)
                        .cornerRadius(Constants.CornerRadius.m)
                }
            }
            
            Button(action: {
                if viewModel.isLastPage {
                    viewModel.complete()
                    dismiss()
                } else {
                    viewModel.nextPage()
                }
            }) {
                Text(viewModel.isLastPage ? "tutorial.button.getStarted".localized : "tutorial.button.next".localized)
                    .font(.spendlystSubheadline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.spendlystPrimary)
                    .cornerRadius(Constants.CornerRadius.m)
            }
        }
        .padding(.horizontal, Constants.Padding.l)
        .padding(.bottom, Constants.Padding.xl)
    }
}

#Preview {
    TutorialView()
}

