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
        (Text("By continuing, you agree to Spendlyst's ")
            .foregroundColor(.spendlystTextSecondary) +
         Text(LocalizedStringKey(AuthenticationStrings.terms.rawValue))
            .foregroundColor(.spendlystPrimary)
            .underline()
            .onTapGesture {
                onTermsTapped()
            } +
         Text(" & ")
            .foregroundColor(.spendlystTextSecondary) +
         Text(LocalizedStringKey(AuthenticationStrings.privacyPolicy.rawValue))
            .foregroundColor(.spendlystPrimary)
            .underline()
            .onTapGesture {
                onPrivacyTapped()
            } +
         Text(".")
            .foregroundColor(.spendlystTextSecondary))
        .font(.spendlystCaption)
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

