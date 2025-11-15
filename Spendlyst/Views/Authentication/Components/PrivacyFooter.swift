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
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text("By continuing, you agree to Spendlyst's ")
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
                
                Button(action: onTermsTapped) {
                    Text("authentication.privacy.terms".localized)
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystPrimary)
                        .underline()
                }
                
                Text(" & ")
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
                
                Button(action: onPrivacyTapped) {
                    Text("authentication.privacy.policy".localized)
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystPrimary)
                        .underline()
                }
                
                Text(".")
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Constants.Padding.l)
    }
}

#Preview {
    PrivacyFooter(
        onTermsTapped: {},
        onPrivacyTapped: {}
    )
}

