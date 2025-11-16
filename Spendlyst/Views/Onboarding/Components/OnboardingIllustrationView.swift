//
//  OnboardingIllustrationView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct OnboardingIllustrationView: View {
    var body: some View {
        Image("onboarding")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(height: 300)
            .cornerRadius(24)
            .padding(.horizontal, .spacingM)
            .clipped()
    }

}

#Preview {
    OnboardingIllustrationView()
}

