//
//  OnboardingProgressDotsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct OnboardingProgressDotsView: View {
    let currentPage: Int
    let totalPages: Int
    
    var body: some View {
        HStack(spacing: .spacingS) {
            ForEach(0..<totalPages, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color.spendlystPrimary : Color.spendlystDivider)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, .spacingS)
    }
}

#Preview {
    VStack {
        OnboardingProgressDotsView(currentPage: 0, totalPages: 3)
        OnboardingProgressDotsView(currentPage: 1, totalPages: 3)
        OnboardingProgressDotsView(currentPage: 2, totalPages: 3)
    }
}

