//
//  PrivacyFooter.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct PrivacyFooter: View {
    let onTermsTapped: () -> Void
    let onPrivacyTapped: () -> Void
    
    var body: some View {
        VStack(spacing: Constants.Spacing.xs) {
            Text("authentication.privacy.note".localized)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
            
            VStack(spacing: Constants.Spacing.xs) {
                Button(action: onTermsTapped) {
                    Text("authentication.privacy.terms".localized)
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystPrimary)
                        .underline()
                }
                
                Button(action: onPrivacyTapped) {
                    Text("authentication.privacy.policy".localized)
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystPrimary)
                        .underline()
                }
            }
        }
        .multilineTextAlignment(.center)
    }
}

#Preview {
    PrivacyFooter(
        onTermsTapped: {},
        onPrivacyTapped: {}
    )
}

