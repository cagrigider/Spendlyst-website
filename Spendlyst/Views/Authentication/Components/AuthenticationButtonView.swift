//
//  AuthenticationButtonView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

enum AuthenticationProvider {
    case apple
    case google
    case email
    
    var icon: String {
        switch self {
        case .apple:
            return "apple.logo"
        case .google:
            return "globe"
        case .email:
            return "envelope.fill"
        }
    }
    
    var title: LocalizedStringKey {
        switch self {
        case .apple:
            return LocalizedStringKey(AuthenticationStrings.continueWithApple.rawValue)
        case .google:
            return LocalizedStringKey(AuthenticationStrings.continueWithGoogle.rawValue)
        case .email:
            return LocalizedStringKey(AuthenticationStrings.continueWithEmail.rawValue)
        }
    }
    
    var iconColor: Color {
        switch self {
        case .apple:
            return .spendlystTextPrimary
        case .google:
            return .spendlystTextPrimary
        case .email:
            return .spendlystIconGray
        }
    }
}

struct AuthenticationButtonView: View {
    let provider: AuthenticationProvider
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Constants.Spacing.m) {
                Image(systemName: provider.icon)
                    .font(.system(size: Constants.IconSize.m, weight: .medium))
                    .foregroundColor(provider.iconColor)
                    .frame(width: Constants.IconSize.m)
                
                Text(provider.title)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
                
                Spacer()
            }
            .padding(.horizontal, Constants.Padding.l)
            .frame(height: Constants.ButtonHeight.large)
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.m)
            .shadow(
                color: .black.opacity(Constants.Shadow.buttonOpacity),
                radius: Constants.Shadow.buttonRadius,
                x: 0,
                y: Constants.Shadow.buttonY
            )
        }
    }
}

#Preview {
    VStack(spacing: Constants.Spacing.m) {
        AuthenticationButtonView(provider: .apple) {}
        AuthenticationButtonView(provider: .google) {}
        AuthenticationButtonView(provider: .email) {}
    }
    .padding()
}

