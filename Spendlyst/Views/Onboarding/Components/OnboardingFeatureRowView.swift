//
//  OnboardingFeatureRowView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct OnboardingFeatureRowView: View {
    var body: some View {
        HStack(spacing: .spacingL) {
            FeatureItem(
                icon: "tag.fill",
                title: "onboarding.feature.smartCategorization".localized
            )
            
            FeatureItem(
                icon: "chart.bar.fill",
                title: "onboarding.feature.insightfulAnalytics".localized
            )
            
            FeatureItem(
                icon: "bolt.fill",
                title: "onboarding.feature.fastTracking".localized
            )
        }
        .padding(.horizontal, .spacingM)
        .padding(.vertical, .spacingM)
    }
}

private struct FeatureItem: View {
    let icon: String
    let title: String
    
    var body: some View {
        VStack(spacing: .spacingS) {
            ZStack {
                Circle()
                    .fill(Color.spendlystPrimary.opacity(0.1))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.spendlystPrimary)
            }
            
            Text(title)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    OnboardingFeatureRowView()
}

