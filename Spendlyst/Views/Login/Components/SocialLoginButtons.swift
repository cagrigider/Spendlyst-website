//
//  SocialLoginButtons.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct SocialLoginButtons: View {
    let onAppleTapped: () -> Void
    let onGoogleTapped: () -> Void
    
    var body: some View {
        VStack(spacing: Constants.Spacing.m) {
            Button(action: onGoogleTapped) {
                HStack(spacing: Constants.Spacing.m) {
                    Image(systemName: "globe")
                        .font(.system(size: Constants.IconSize.m, weight: .medium))
                        .foregroundColor(.spendlystTextPrimary)
                    
                    Text(LocalizedStringKey(LoginStrings.googleSignIn.rawValue))
                        .font(.spendlystBody)
                        .foregroundColor(.spendlystTextPrimary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: Constants.ButtonHeight.large)
                .background(Color.spendlystCardBackground)
                .cornerRadius(Constants.CornerRadius.s)
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.s)
                        .stroke(Color.spendlystDivider, lineWidth: 1)
                )
            }
            
            Button(action: onAppleTapped) {
                HStack(spacing: Constants.Spacing.m) {
                    Image(systemName: "apple.logo")
                        .font(.system(size: Constants.IconSize.m, weight: .medium))
                        .foregroundColor(.spendlystTextPrimary)
                    
                    Text(LocalizedStringKey(LoginStrings.appleSignIn.rawValue))
                        .font(.spendlystBody)
                        .foregroundColor(.spendlystTextPrimary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: Constants.ButtonHeight.large)
                .background(Color.spendlystCardBackground)
                .cornerRadius(Constants.CornerRadius.s)
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.s)
                        .stroke(Color.spendlystDivider, lineWidth: 1)
                )
            }
        }
    }
}

#Preview {
    SocialLoginButtons(
        onAppleTapped: {},
        onGoogleTapped: {}
    )
    .padding()
}

